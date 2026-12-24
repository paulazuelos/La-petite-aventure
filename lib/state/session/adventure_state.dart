import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/map/progress_repository.dart';
import '../../data/session/play_repository.dart';
import '../../domain/content/catalogue.dart';
import '../../domain/content/game_node.dart';
import '../../domain/family/child.dart';
import '../../domain/games/exercise_controller.dart';
import '../../domain/games/question.dart';
import '../../domain/games/series.dart';
import '../../domain/map/map_rules.dart';
import '../../domain/map/node_progress.dart';
import '../../domain/map/recommendations.dart';
import '../../domain/map/reward.dart';
import '../../domain/session/day_log.dart';
import '../../domain/session/play.dart';
import '../../domain/shared/dates.dart';
import '../../domain/shared/unique_id.dart';

/// Un exercice en cours.
class ActivePlay {
  ActivePlay({
    required this.id,
    required this.node,
    required this.level,
    required this.seed,
    required List<Question> questions,
    required this.startedAt,
    int? requiredScore,
  }) : controller = ExerciseController(questions, requiredScore: requiredScore);

  final String id;
  final GameNode node;
  final int level;
  final int seed;
  final DateTime startedAt;
  final ExerciseController controller;
  bool helpOpened = false;
}

/// Bilan d'un exercice, pour l'écran de fin (ECR-08).
class PlayResult {
  const PlayResult({
    required this.node,
    required this.level,
    required this.score,
    required this.total,
    required this.passed,
    required this.stars,
    required this.newlyValidated,
    required this.unlocked,
    required this.rewards,
    required this.easier,
    required this.isQuest,
  });

  final GameNode node;
  final int level;
  final int score;
  final int total;
  final bool passed;
  final int stars;
  final bool newlyValidated;

  /// Nœud qui vient de s'ouvrir.
  final GameNode? unlocked;
  final List<Reward> rewards;

  /// Nœud plus facile, proposé après trois séries ratées (EF-16).
  final GameNode? easier;
  final bool isQuest;
}

/// L'aventure de l'enfant qui joue : progression, séance et récompenses.
class AdventureState extends ChangeNotifier {
  AdventureState({
    required this.catalogue,
    required this._progressRepository,
    required this._plays,
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random();

  final Catalogue catalogue;
  final ProgressRepository _progressRepository;
  final PlayRepository _plays;
  final DateTime Function() _clock;
  final Random _random;

  Child? child;
  Map<String, NodeProgress> progress = {};
  List<Play> plays = [];
  List<Reward> rewards = [];
  Set<String> disabledGames = {};
  DayLog? _day;

  /// Mode relecture (EF-31).
  bool reviewMode = false;

  ActivePlay? active;
  PlayResult? lastResult;

  /// Vrai quand un enfant est sur la carte ou dans un jeu : le temps compte.
  bool playing = false;
  Timer? _ticker;
  int _unsaved = 0;

  String get today => _day?.day ?? dayKey(_clock());
  DateTime get _now => _clock();

  /// Le jour en cours, jamais avant le dernier jour joué.
  DateTime get _todayDate => DateTime.parse(today);

  Future<void> select(Child value) async {
    final id = value.id!;
    await _flush();
    final (newProgress, newPlays, newRewards, newDisabled, day) = await (
      _progressRepository.fetchProgress(id),
      _plays.fetchPlays(id),
      _progressRepository.fetchRewards(id),
      _progressRepository.fetchDisabledGames(id),
      _dayOf(value),
    ).wait;
    // Tout change d'un coup : aucun écran ne voit un enfant à moitié chargé.
    active = null;
    lastResult = null;
    child = value;
    progress = newProgress;
    plays = newPlays;
    rewards = newRewards;
    disabledGames = newDisabled;
    _day = day;
    notifyListeners();
  }

  /// Journée en cours d'un enfant, jamais avant son dernier jour joué.
  Future<DayLog> _dayOf(Child value) async {
    final days = await _progressRepository.fetchDays(value.id!);
    final day = effectiveDay(dayKey(_now), days.lastOrNull?.day);
    return days.where((log) => log.day == day).firstOrNull ?? DayLog(day: day);
  }

  MapRules get rules => MapRules(
    catalogue: catalogue,
    grade: child!.grade,
    progress: progress,
    today: today,
    disabledGames: disabledGames,
    everythingOpen: reviewMode,
  );

  NodeProgress progressOf(GameNode node) =>
      progress[node.code] ?? const NodeProgress();

  int get stars => progress.values.fold(0, (sum, p) => sum + p.stars);
  int get validatedCount =>
      catalogue.nodes.where((node) => progressOf(node).validated).length;

  List<Recommendation> get recommendations => recommend(rules, plays);

  // --- Temps de jeu -------------------------------------------------------

  int get remainingSeconds => _day!.remaining(child!.dailyMinutes);

  /// La relecture n'est pas une séance d'enfant : elle n'a pas de limite.
  bool get timeIsUp => !reviewMode && remainingSeconds <= 0;

  Duration get _average => averageDuration(plays.map((play) => play.duration));

  /// Nombre d'exercices à annoncer, une seule fois, entre deux exercices.
  int? get exercisesToAnnounce => reviewMode || _day!.endAnnounced
      ? null
      : _day!.exercisesLeft(child!.dailyMinutes, _average);

  Future<void> markEndAnnounced() async {
    _day = _day!.copyWith(endAnnounced: true);
    await _saveDay();
  }

  Future<void> extendSession() async {
    _day = _day!.extended(child!.dailyMinutes);
    await _saveDay();
    notifyListeners();
  }

  int get playedToday => plays
      .where((play) => play.finished && dayKey(play.startedAt) == today)
      .length;

  /// Le temps compte sur la carte et dans les jeux, application ouverte.
  void setPlaying({required bool value}) {
    if (playing == value) return;
    playing = value;
    _ticker?.cancel();
    _ticker = value
        ? Timer.periodic(const Duration(seconds: 1), (_) => tick())
        : null;
    if (!value) unawaited(_flush());
  }

  @visibleForTesting
  void tick() {
    if (_day == null || child == null || reviewMode || checkDay()) return;
    final day = _day!;
    final before = timeIsUp;
    _day = day.copyWith(seconds: day.seconds + 1);
    if (++_unsaved >= 5) unawaited(_flush());
    if (before != timeIsUp) notifyListeners();
  }

  /// À minuit, une nouvelle journée commence. Vrai si le jour a changé.
  bool checkDay() {
    final day = _day;
    if (day == null) return false;
    final now = effectiveDay(dayKey(_now), day.day);
    if (now == day.day) return false;
    unawaited(_flush());
    _day = DayLog(day: now);
    notifyListeners();
    return true;
  }

  Future<void> _flush() async {
    if (_unsaved == 0 || _day == null || child == null) return;
    _unsaved = 0;
    await _saveDay();
  }

  Future<void> _saveDay() => _progressRepository.saveDay(child!.id!, _day!);

  /// Temps restant d'un enfant qui n'est pas forcément celui qui joue.
  Future<int> remainingFor(Child value) async =>
      (await _dayOf(value)).remaining(value.dailyMinutes);

  // --- Exercices ----------------------------------------------------------

  int levelFor(GameNode node) =>
      min(progressOf(node).level, node.levels.length);

  /// L'explication s'ouvre la première fois, après une série ratée ou un mois
  /// sans jouer.
  bool shouldExplain(GameNode node) {
    if (progressOf(node).explainedAt == null) return true;
    final last = plays
        .where((play) => play.finished && play.node == node.code)
        .lastOrNull;
    if (last == null) return false;
    return !_passed(last) ||
        _now.difference(last.startedAt) > const Duration(days: 30);
  }

  bool _passed(Play play) {
    final node = catalogue[play.node];
    if (node == null) return true;
    final spec = node.levels[min(play.level, node.levels.length) - 1];
    return play.score >= (spec.required ?? (spec.length * .8).ceil());
  }

  List<Question> _draw(GameNode node, int level, int seed) => drawSeries(
    node,
    level,
    seed: seed,
    lexicon: catalogue.lexicon,
    childName: child!.name,
  );

  /// Commence une série, enregistrée aussitôt. [seed] rejoue une série connue.
  Future<ActivePlay> start(GameNode node, {int? level, int? seed}) async {
    final chosen = level ?? levelFor(node);
    final drawn = seed ?? _random.nextInt(1 << 31);
    final play = ActivePlay(
      id: newUniqueId(_random),
      node: node,
      level: chosen,
      seed: drawn,
      questions: _draw(node, chosen, drawn),
      startedAt: _now,
      requiredScore: node.levels[chosen - 1].required,
    );
    active = play;
    lastResult = null;
    await _plays.start(_record(play));
    return play;
  }

  Play _record(ActivePlay play, {Duration? duration}) => Play(
    id: play.id,
    childId: child!.id!,
    node: play.node.code,
    level: play.level,
    startedAt: play.startedAt,
    duration: duration ?? Duration.zero,
    score: play.controller.score,
    helpOpened: play.helpOpened,
    finished: duration != null,
  );

  /// Enregistre la dernière question réussie.
  Future<void> recordAnswer(ActivePlay play) {
    final result = play.controller.results.last;
    return _plays.recordAnswer(
      play.id,
      Answer(
        position: play.controller.results.length - 1,
        question: questionLabel(play.node, result.question),
        given: result.given,
        correct: result.firstTry,
        attempts: result.attempts,
      ),
    );
  }

  /// Ce que lit le parent dans le suivi.
  static String questionLabel(GameNode node, Question question) {
    final text = question.text.replaceAll('*', '');
    final prompt = text.isEmpty
        ? (question.visual?.label ?? question.instruction ?? node.instruction)
        : text;
    return '$prompt → ${question.solution}';
  }

  Future<PlayResult> finish(ActivePlay play) async {
    final controller = play.controller;
    final duration = _now.difference(play.startedAt);
    final before = rules;
    final node = play.node;
    final quest = catalogue.questOf(node.code);
    final passed = controller.passed;
    final old = progressOf(node);
    final updated = quest != null
        // Une quête n'a qu'un palier, sans révision.
        ? old.copyWith(stars: passed ? 3 : old.stars)
        : old.afterSeries(level: play.level, passed: passed, today: _todayDate);
    final wasLocked = quest == null ? before.nextOf(node) : null;
    final lockedBefore =
        wasLocked != null && !before.statusOf(wasLocked).playable;
    final newlyValidated = !old.validated && updated.validated;

    await _plays.finish(
      play.id,
      duration: duration,
      score: controller.score,
      helpOpened: play.helpOpened,
    );
    await _saveProgress(node.code, updated);
    plays = [...plays, _record(play, duration: duration)];

    final won = newlyValidated ? await _reward(quest) : <Reward>[];
    final failures = plays.reversed
        .takeWhile((p) => p.node == node.code && !_passed(p))
        .length;
    active = null;
    lastResult = PlayResult(
      node: node,
      level: play.level,
      score: controller.score,
      total: controller.questions.length,
      passed: passed,
      stars: updated.stars,
      newlyValidated: newlyValidated,
      unlocked: lockedBefore && rules.statusOf(wasLocked).playable
          ? wasLocked
          : null,
      rewards: won,
      easier: failures >= 3 ? rules.easierThan(node) : null,
      isQuest: quest != null,
    );
    await _flush();
    notifyListeners();
    return lastResult!;
  }

  Future<List<Reward>> _reward(Quest? quest) async {
    final owned = {for (final reward in rewards) reward.code};
    final codes = quest != null
        ? [(RewardKind.decor, quest.decor)]
        : rewardsFor(validatedCount, owned);
    for (final (kind, code) in codes) {
      await _progressRepository.addReward(
        child!.id!,
        Reward(kind: kind, code: code, day: today),
      );
    }
    rewards = await _progressRepository.fetchRewards(child!.id!);
    return rewards.sublist(rewards.length - codes.length);
  }

  Future<void> _saveProgress(String node, NodeProgress value) async {
    progress = {...progress, node: value};
    await _progressRepository.saveProgress(child!.id!, node, value);
  }

  Future<void> markExplained(GameNode node) async {
    await _saveProgress(
      node.code,
      progressOf(node).copyWith(explainedAt: _now),
    );
    notifyListeners();
  }

  /// Décors et autocollants posés sur l'île.
  Future<void> placeDecor(Reward reward, (double, double)? place) async {
    rewards = [
      for (final r in rewards)
        r.id == reward.id
            ? Reward(
                id: r.id,
                kind: r.kind,
                code: r.code,
                day: r.day,
                place: place,
              )
            : r,
    ];
    notifyListeners();
    await _progressRepository.placeReward(reward.id!, place);
  }

  /// Le profil a changé : la classe ou la limite s'applique aussitôt.
  void refreshChild(Child value) {
    if (child?.id != value.id) return;
    child = value;
    notifyListeners();
  }

  void forget() {
    setPlaying(value: false);
    child = null;
    active = null;
    lastResult = null;
    _day = null;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
