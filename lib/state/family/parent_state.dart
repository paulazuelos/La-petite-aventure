import 'package:flutter/foundation.dart';

import '../../data/backup/backup_repository.dart';
import '../../data/map/progress_repository.dart';
import '../../data/review/report_repository.dart';
import '../../data/session/play_repository.dart';
import '../../domain/content/catalogue.dart';
import '../../domain/content/game_node.dart';
import '../../domain/family/child.dart';
import '../../domain/map/map_rules.dart';
import '../../domain/map/node_progress.dart';
import '../../domain/review/report.dart';
import '../../domain/session/day_log.dart';
import '../../domain/session/play.dart';
import '../../domain/shared/dates.dart';
import '../../domain/tracking/tracking.dart';
import '../../services/family/device_service.dart';

/// Ce que consulte le parent : l'enfant choisi, ses journées et ses notions.
class ParentState extends ChangeNotifier {
  ParentState({
    required this.catalogue,
    required this._progress,
    required this._plays,
    required this._reports,
    required this._backup,
    required this._device,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Catalogue catalogue;
  final ProgressRepository _progress;
  final PlayRepository _plays;
  final ReportRepository _reports;
  final BackupRepository _backup;
  final DeviceService _device;
  final DateTime Function() _clock;

  Child? child;
  Map<String, DayLog> days = {};
  List<Play> plays = [];
  Map<String, NodeProgress> progress = {};
  Set<String> disabledGames = {};
  List<Report> reports = [];

  DateTime get now => _clock();

  /// Relit tout pour [value]. Appelé à chaque ouverture de l'espace parents :
  /// l'enfant a pu jouer entre-temps.
  Future<void> load(Child? value) async {
    child = value;
    reports = await _reports.fetchAll();
    if (value == null) {
      days = {};
      plays = [];
      progress = {};
      disabledGames = {};
    } else {
      final id = value.id!;
      days = {for (final log in await _progress.fetchDays(id)) log.day: log};
      plays = await _plays.fetchPlays(id);
      progress = await _progress.fetchProgress(id);
      disabledGames = await _progress.fetchDisabledGames(id);
    }
    notifyListeners();
  }

  MapRules get rules => MapRules(
    catalogue: catalogue,
    grade: child!.grade,
    progress: progress,
    today: dayKey(now),
    disabledGames: disabledGames,
  );

  int minutesOn(DateTime date) =>
      ((days[dayKey(date)]?.seconds ?? 0) / 60).ceil();

  List<Play> playsOn(DateTime date) =>
      plays.where((play) => dayKey(play.startedAt) == dayKey(date)).toList();

  List<Play> playsOf(GameNode node) =>
      plays.where((play) => play.finished && play.node == node.code).toList();

  List<Struggle> get struggles => strugglesIn(catalogue, plays);

  /// Notions dont l'explication a été vue depuis 7 jours.
  List<GameNode> get explainedThisWeek => [
    for (final node in catalogue.nodes)
      if (progress[node.code]?.explainedAt case final date?
          when now.difference(date) < const Duration(days: 7))
        node,
  ];

  /// Dernières erreurs sur un nœud, la plus récente d'abord.
  Future<List<Answer>> mistakesOn(GameNode node, {int limit = 8}) async {
    final mistakes = <Answer>[];
    for (final play in plays.reversed.where((p) => p.node == node.code)) {
      final answers = await _plays.fetchAnswers(play.id);
      mistakes.addAll(answers.where((answer) => !answer.correct));
      if (mistakes.length >= limit) break;
    }
    return mistakes.take(limit).toList();
  }

  /// Ouvre un nœud à la main, même verrouillé (EF-19).
  Future<void> openNode(GameNode node) async {
    final value = (progress[node.code] ?? const NodeProgress()).copyWith(
      opened: true,
    );
    progress = {...progress, node.code: value};
    notifyListeners();
    await _progress.saveProgress(child!.id!, node.code, value);
  }

  /// Jeux de la classe de l'enfant, dans l'ordre alphabétique.
  List<String> get games => {
    for (final node in catalogue.nodes)
      if (node.grade == child!.grade) node.game,
  }.toList()..sort();

  Future<void> setGame(String game, {required bool active}) async {
    disabledGames = active
        ? ({...disabledGames}..remove(game))
        : {...disabledGames, game};
    notifyListeners();
    await _progress.setGameDisabled(child!.id!, game, disabled: !active);
  }

  Future<bool> exportBackup() async => _device.saveFile(
    'petite-aventure-${dayKey(now)}.json',
    await _backup.export(now),
  );

  /// Vrai si une sauvegarde a remplacé les données.
  Future<bool> restoreBackup() async {
    final content = await _device.openFile();
    if (content == null) return false;
    await _backup.restore(content);
    child = null;
    return true;
  }

  Future<bool> exportReports(String Function(ReportKind) name) =>
      // Le BOM indique l'UTF-8 aux tableurs.
      _device.saveFile(
        'remarques-${dayKey(now)}.csv',
        '\uFEFF${reportsToCsv(reports, name)}',
      );

  Future<bool?> confirmOwner(String title) => _device.confirmOwner(title);
}
