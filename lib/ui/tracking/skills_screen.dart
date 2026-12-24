import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/archipelago.dart';
import '../../domain/content/game_node.dart';
import '../../domain/session/play.dart';
import '../../domain/tracking/tracking.dart';
import '../../state/family/parent_state.dart';
import '../family/parent_parts.dart';
import '../map/node_badge.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';

/// Suivi des notions (ECR-13) : progression par archipel, détail d'une notion,
/// ouverture d'un nœud à la main.
class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  Archipelago? _open;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final parent = context.watch<ParentState>();
    final child = parent.child;
    if (child == null) {
      return PageFrame(
        title: texts.screenSkills,
        onBack: widget.onBack,
        background: AppColors.paleSea,
        child: Center(child: Text(texts.trackingNoChild)),
      );
    }
    final explained = parent.explainedThisWeek;
    return PageFrame(
      title: texts.skillsTitle(child.name),
      onBack: widget.onBack,
      background: AppColors.paleSea,
      child: ListView(
        children: [
          ParentCard(
            children: [
              Text(
                texts.skillsHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              for (final archipelago in Archipelago.values)
                _archipelago(context, parent, archipelago),
            ],
          ),
          if (explained.isNotEmpty)
            ParentCard(
              title: texts.skillsExplained,
              children: [
                for (final node in explained)
                  ParentRow(
                    label: node.notion,
                    value: node.grade.code,
                    onTap: () => _detail(context, node),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _archipelago(
    BuildContext context,
    ParentState parent,
    Archipelago archipelago,
  ) {
    final texts = context.texts;
    final rules = parent.rules;
    final color = AppColors.archipelago(archipelago);
    final nodes = [
      for (final branch in parent.catalogue.of(archipelago))
        for (final node in rules.visibleIn(branch))
          if (node.grade == parent.child!.grade) node,
    ];
    final done = nodes.where((n) => rules.of(n.code).validated).length;
    final open = _open == archipelago;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _open = open ? null : archipelago),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        archipelago.code,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(texts.skillsProgress(done, nodes.length)),
                    Icon(
                      open
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: nodes.isEmpty ? 0 : done / nodes.length,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                  color: color,
                  backgroundColor: const Color(0xFFE3ECF5),
                ),
              ],
            ),
          ),
        ),
        if (open)
          // Toutes les classes : le parent peut ouvrir une notion en avance ou
          // en retrouver une ancienne.
          for (final branch in parent.catalogue.of(archipelago)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                branch.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final node in rules.visibleIn(branch))
              InkWell(
                onTap: () => _detail(context, node),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    spacing: 12,
                    children: [
                      NodeBadge(
                        status: rules.statusOf(node),
                        color: color,
                        size: 38,
                      ),
                      Expanded(child: Text(frenchSpaces(node.notion))),
                      Text(
                        node.grade.code,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
      ],
    );
  }

  Future<void> _detail(BuildContext context, GameNode node) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height * .88,
        ),
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<ParentState>(),
          child: _SkillDetail(node: node),
        ),
      );
}

class _SkillDetail extends StatefulWidget {
  const _SkillDetail({required this.node});

  final GameNode node;

  @override
  State<_SkillDetail> createState() => _SkillDetailState();
}

class _SkillDetailState extends State<_SkillDetail> {
  late final Future<List<Answer>> _mistakes = context
      .read<ParentState>()
      .mistakesOn(widget.node);

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final text = Theme.of(context).textTheme;
    final parent = context.watch<ParentState>();
    final node = widget.node;
    final plays = parent.playsOf(node);
    final last = plays.lastOrNull;
    final status = parent.rules.statusOf(node);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(frenchSpaces(node.notion), style: text.titleLarge),
            Text(
              '${node.game} · ${node.grade.code} · '
              '${texts.nodeState(status.name)}',
              style: text.bodySmall,
            ),
            Text(
              last == null
                  ? texts.skillNever
                  : texts.skillTries(
                      last.level,
                      plays.length,
                      last.score,
                      seriesOf(node, last.level).total,
                    ),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${texts.rule}\u00A0: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: frenchSpaces(node.rule)),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${texts.tip}\u00A0: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: frenchSpaces(node.tip)),
                ],
              ),
            ),
            if (last != null) ...[
              Text(texts.skillMistakes, style: text.titleMedium),
              FutureBuilder(
                future: _mistakes,
                builder: (context, snapshot) {
                  final mistakes = snapshot.data ?? const <Answer>[];
                  if (mistakes.isEmpty) return Text(texts.skillNoMistake);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      for (final mistake in mistakes)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(frenchSpaces(mistake.question)),
                            Text(
                              texts.skillMistake(mistake.given),
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ],
            if (!status.playable)
              GameButton(
                label: texts.skillOpen,
                onPressed: () async {
                  await parent.openNode(node);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  showNotice(context, texts.skillOpened(node.game));
                },
              ),
            GameButton.white(
              label: texts.close,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
