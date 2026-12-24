import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/catalogue.dart';
import '../../domain/content/game_node.dart';
import '../../domain/family/companion.dart';
import '../../domain/map/map_rules.dart';
import '../../state/session/adventure_state.dart';
import '../../state/session/sound_state.dart';
import '../session/result_screen.dart' show StarsRow;
import '../session/speech_bubble.dart';
import '../shared/game_button.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';
import 'node_badge.dart';

/// Ce que l'enfant a choisi dans la fiche d'un nœud.
sealed class NodeChoice {
  const NodeChoice();
}

class PlayLevel extends NodeChoice {
  const PlayLevel(this.level);
  final int level;
}

class ExplainNode extends NodeChoice {
  const ExplainNode();
}

/// Fiche d'un nœud : étoiles, palier et boutons. Un nœud fermé dit, à l'oral,
/// ce qu'il attend (EF-06).
Future<NodeChoice?> showNodeSheet(BuildContext context, GameNode node) {
  final adventure = context.read<AdventureState>();
  final sound = context.read<SoundState>();
  final rules = adventure.rules;
  final status = rules.statusOf(node);
  final texts = context.texts;
  final companion = adventure.child?.companion ?? Companion.hulotte;
  if (!status.playable) {
    final previous = rules.previousOf(node);
    return _showMessage(
      context,
      companion,
      status == NodeStatus.locked && previous != null
          ? texts.lockedNode(previous.game)
          : texts.mistyNode,
    ).then((_) => null);
  }
  unawaited(sound.speak(node.game));
  return showModalBottomSheet<NodeChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _NodeSheet(
      node: node,
      status: status,
      stars: adventure.progressOf(node).stars,
      level: adventure.levelFor(node),
      allLevels: adventure.reviewMode,
    ),
  );
}

/// Un message du compagnon, lu à voix haute.
Future<void> _showMessage(
  BuildContext context,
  Companion companion,
  String message, {
  List<Widget> extra = const [],
}) {
  final sound = context.read<SoundState>();
  unawaited(sound.speak(message));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            SpeechBubble(companion: companion, text: message, line: message),
            ...extra,
            GameButton.white(
              label: context.texts.close,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Pont vers deux archipels. Renvoie vrai si l'enfant le traverse.
Future<bool> showQuestSheet(BuildContext context, Quest quest) async {
  final adventure = context.read<AdventureState>();
  final rules = adventure.rules;
  final open = rules.questOpen(quest);
  final texts = context.texts;
  final companion = adventure.child?.companion ?? Companion.hulotte;
  var cross = false;
  await _showMessage(
    context,
    companion,
    open
        ? texts.quest(quest.name)
        : '${texts.quest(quest.name)}. ${texts.questLocked}',
    extra: [
      for (final code in quest.requires)
        if (rules.catalogue[code] case final node?)
          Row(
            spacing: 12,
            children: [
              NodeBadge(
                status: rules.of(code).validated
                    ? NodeStatus.done
                    : NodeStatus.locked,
                color: AppColors.archipelago(node.archipelago),
                size: 40,
              ),
              Expanded(child: Text(node.game)),
            ],
          ),
      if (open)
        Builder(
          builder: (context) => GameButton(
            label: rules.questDone(quest) ? texts.questReplay : texts.questPlay,
            onPressed: () {
              cross = true;
              Navigator.pop(context);
            },
          ),
        ),
    ],
  );
  return cross;
}

class _NodeSheet extends StatefulWidget {
  const _NodeSheet({
    required this.node,
    required this.status,
    required this.stars,
    required this.level,
    required this.allLevels,
  });

  final GameNode node;
  final NodeStatus status;
  final int stars;
  final int level;
  final bool allLevels;

  @override
  State<_NodeSheet> createState() => _NodeSheetState();
}

class _NodeSheetState extends State<_NodeSheet> {
  late int _level = widget.level;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final node = widget.node;
    final text = Theme.of(context).textTheme;
    final color = AppColors.archipelago(node.archipelago);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 14,
              children: [
                NodeBadge(status: widget.status, color: color, size: 56),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(frenchSpaces(node.game), style: text.titleLarge),
                      Text(
                        '${node.notion} · ${node.grade.code}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                SpeakButton(line: '${node.game}. ${node.notion}.'),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                for (var level = 1; level <= node.levels.length; level++)
                  Expanded(child: _levelButton(level, color)),
              ],
            ),
            Text(
              texts.nodeLevel(_level, node.levels[_level - 1].description),
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            GameButton(
              label: texts.nodePlay,
              onPressed: () => Navigator.pop(context, PlayLevel(_level)),
            ),
            GameButton.white(
              label: texts.nodeExplain,
              onPressed: () => Navigator.pop(context, const ExplainNode()),
            ),
          ],
        ),
      ),
    );
  }

  /// Un palier : une, deux ou trois étoiles. Les paliers suivants s'ouvrent un
  /// par un.
  Widget _levelButton(int level, Color color) {
    final enabled = widget.allLevels || level <= widget.level;
    final chosen = level == _level;
    return Semantics(
      button: true,
      selected: chosen,
      enabled: enabled,
      label: context.texts.nodeLevelButton(level),
      child: Material(
        color: chosen ? color.withValues(alpha: .14) : const Color(0xFFEDF3FA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: chosen ? color : Colors.transparent,
            width: 3,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? () => setState(() => _level = level) : null,
          child: SizedBox(
            height: 58,
            child: enabled
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < level; i++)
                        Icon(
                          widget.stars >= level
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 26,
                          color: const Color(0xFFE09B00),
                        ),
                    ],
                  )
                : const Icon(Icons.lock_rounded, color: Color(0xFF8193AD)),
          ),
        ),
      ),
    );
  }
}

/// Étoiles d'un nœud, en petit, sous son rond.
class NodeStars extends StatelessWidget {
  const NodeStars(this.stars, {super.key});
  final int stars;
  @override
  Widget build(BuildContext context) => StarsRow(stars: stars, size: 18);
}
