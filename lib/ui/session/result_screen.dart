import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/game_node.dart';
import '../../domain/family/companion.dart';
import '../../domain/map/map_rules.dart';
import '../../domain/map/reward.dart';
import '../../state/family/settings_state.dart';
import '../../state/session/adventure_state.dart';
import '../../state/session/sound_state.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';

/// Fin d'exercice (ECR-08) : étoiles, récompense et suite proposée.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.result,
    required this.onMap,
    required this.onPlay,
  });

  final PlayResult result;
  final VoidCallback onMap;

  /// Joue un nœud, ce palier s'il est donné.
  final void Function(GameNode node, {int? level}) onPlay;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final AdventureState _adventure = context.read<AdventureState>();

  /// Annonce de fin, faite une seule fois entre deux exercices (EF-11).
  int? _left;

  PlayResult get _result => widget.result;

  @override
  void initState() {
    super.initState();
    _left = _adventure.exercisesToAnnounce;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sound = context.read<SoundState>();
      final texts = context.texts;
      if (_result.passed) sound.play(.win);
      if (_left != null) unawaited(_adventure.markEndAnnounced());
      if (!context.read<SettingsState>()[.readAloud]) return;
      unawaited(
        sound.speak(
          [
            '<pause:900>',
            _title(context),
            _message(context),
            if (_result.rewards.isNotEmpty) _rewardName(_result.rewards.first),
            if (_left case final left?) texts.endSoon(left),
          ].join(' '),
        ),
      );
    });
  }

  String _title(BuildContext context) => _result.passed
      ? context.texts.resultTitle(_result.score, _result.total)
      : context.texts.resultAlmost(_result.score, _result.total);

  String _message(BuildContext context) {
    final texts = context.texts;
    final r = _result;
    if (r.easier case final node? when !r.passed) {
      return texts.resultEasier(node.game);
    }
    if (!r.passed) {
      final spec = r.node.levels[r.level - 1];
      return texts.resultRetry(spec.required ?? (r.total * .8).ceil());
    }
    if (r.isQuest) return texts.resultQuest;
    if (r.newlyValidated) {
      return [
        texts.resultValidated(r.node.game),
        if (r.unlocked case final node?) texts.resultUnlocked(node.game),
      ].join('\n');
    }
    if (r.level == 1 && r.stars < 2) return texts.resultNextLevel;
    if (r.level == 3) return texts.resultChallenge;
    return texts.resultValidated(r.node.game);
  }

  String _rewardName(Reward reward) => reward.kind == RewardKind.sticker
      ? context.texts.newSticker
      : context.texts.newDecor;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final r = _result;
    final companion = _adventure.child?.companion ?? Companion.hulotte;
    final next = _next();
    return PageFrame(
      child: FillingColumn(
        spacing: 14,
        children: [
          const Spacer(),
          Center(
            child: CompanionView(
              companion: companion,
              mood: r.passed ? CompanionMood.joy : CompanionMood.encouragement,
              width: 170,
            ),
          ),
          Text(
            frenchSpaces(_title(context)),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (!r.isQuest) StarsRow(stars: r.stars, size: 58),
          Text(
            frenchSpaces(_message(context)),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          for (final reward in r.rewards)
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 14,
                  children: [
                    SvgPicture.asset(reward.asset, width: 58, height: 58),
                    Flexible(
                      child: Text(
                        _rewardName(reward),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_left case final left?)
            Text(
              frenchSpaces('« ${texts.endSoon(left)} »'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          const Spacer(),
          if (_adventure.timeIsUp)
            GameButton(label: texts.next, onPressed: widget.onMap)
          else ...[
            if (next case (final label, final node, final level))
              GameButton(
                label: label,
                onPressed: () => widget.onPlay(node, level: level),
              ),
            Row(
              spacing: 12,
              children: [
                if (r.passed && r.stars == 2 && !r.isQuest)
                  Expanded(
                    child: _ChallengeButton(
                      onPressed: () => widget.onPlay(r.node, level: 3),
                    ),
                  ),
                Expanded(
                  child: GameButton.white(
                    label: texts.theMap,
                    onPressed: widget.onMap,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// La suite logique : palier suivant, nœud qui vient de s'ouvrir, nœud plus
  /// facile, ou nouvelle série.
  (String, GameNode, int?)? _next() {
    final texts = context.texts;
    final r = _result;
    final rules = _adventure.rules;
    if (!r.passed) {
      return r.easier == null
          ? (texts.playAgain, r.node, r.level)
          : (texts.nextExercise, r.easier!, null);
    }
    if (!r.isQuest && r.stars < 2) return (texts.nextLevel, r.node, null);
    if (r.unlocked case final node?) return (texts.nextExercise, node, null);
    final following = r.isQuest ? null : rules.nextOf(r.node);
    if (following != null && rules.statusOf(following) == NodeStatus.open) {
      return (texts.nextExercise, following, null);
    }
    final other = _adventure.recommendations
        .where((rec) => rec.node.code != r.node.code)
        .firstOrNull;
    return other == null ? null : (texts.nextExercise, other.node, null);
  }
}

class _ChallengeButton extends StatelessWidget {
  const _ChallengeButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => GameButton(
    label: context.texts.tryChallenge,
    color: AppColors.star,
    labelStyle: Theme.of(context).textTheme.titleMedium,
    onPressed: onPressed,
  );
}

/// Trois étoiles, pleines ou vides.
class StarsRow extends StatelessWidget {
  const StarsRow({super.key, required this.stars, this.size = 24});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.texts.resultStars(stars),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == 1 ? size * .16 : 0),
            child: Icon(
              i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i < stars ? AppColors.star : Colors.white,
              shadows: i < stars
                  ? const [Shadow(color: Color(0x55A9500F), blurRadius: 2)]
                  : null,
            ),
          ),
      ],
    ),
  );
}
