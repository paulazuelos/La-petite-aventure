import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/archipelago.dart';
import '../../domain/content/catalogue.dart';
import '../../domain/content/game_node.dart';
import '../../domain/map/map_rules.dart';
import '../../state/session/adventure_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';
import 'node_badge.dart';

/// Un archipel (ECR-06) : ses branches, leurs nœuds et les ponts qui en
/// partent.
class ArchipelagoScreen extends StatelessWidget {
  const ArchipelagoScreen({
    super.key,
    required this.archipelago,
    required this.onBack,
    required this.onNode,
    required this.onQuest,
  });

  final Archipelago archipelago;
  final VoidCallback onBack;
  final ValueChanged<GameNode> onNode;
  final ValueChanged<Quest> onQuest;

  @override
  Widget build(BuildContext context) {
    final rules = context.watch<AdventureState>().rules;
    final branches = [
      for (final branch in rules.catalogue.of(archipelago))
        if (rules.visibleIn(branch).isNotEmpty) branch,
    ];
    // Les branches jouables d'abord, celles des grandes classes ensuite.
    bool playable(Branch branch) =>
        rules.visibleIn(branch).any((n) => rules.statusOf(n).playable);
    final ordered = [
      ...branches.where(playable),
      ...branches.where((branch) => !playable(branch)),
    ];
    final quests = rules.quests.where(
      (quest) => quest.requires.any(
        (code) => rules.catalogue[code]?.archipelago == archipelago,
      ),
    );
    return PageFrame(
      title: archipelago.code,
      onBack: onBack,
      child: ListView(
        children: [
          for (final branch in ordered)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BranchCard(branch: branch, rules: rules, onNode: onNode),
            ),
          for (final quest in quests)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _QuestCard(
                quest: quest,
                rules: rules,
                onTap: () => onQuest(quest),
              ),
            ),
        ],
      ),
    );
  }
}

class _BranchCard extends StatefulWidget {
  const _BranchCard({
    required this.branch,
    required this.rules,
    required this.onNode,
  });

  final Branch branch;
  final MapRules rules;
  final ValueChanged<GameNode> onNode;

  @override
  State<_BranchCard> createState() => _BranchCardState();
}

class _BranchCardState extends State<_BranchCard> {
  static const _slot = 104.0;

  /// Le chemin s'ouvre sur le premier nœud à jouer de la classe.
  late final _controller = ScrollController(
    initialScrollOffset: _firstOffset(),
  );

  List<GameNode> get _nodes => widget.rules.visibleIn(widget.branch);

  double _firstOffset() {
    final rules = widget.rules;
    var index = _nodes.indexWhere(
      (n) =>
          n.grade == rules.grade &&
          const {
            NodeStatus.open,
            NodeStatus.review,
          }.contains(rules.statusOf(n)),
    );
    if (index < 0) index = _nodes.indexWhere((n) => n.grade == rules.grade);
    // Un bout du nœud d'avant reste visible : le chemin continue à gauche.
    return index <= 0 ? 0 : index * _slot - _slot * .35;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.archipelago(widget.branch.archipelago);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              widget.branch.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, node) in _nodes.indexed)
                    _node(
                      context,
                      node,
                      color,
                      last: index == _nodes.length - 1,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _node(
    BuildContext context,
    GameNode node,
    Color color, {
    required bool last,
  }) {
    final rules = widget.rules;
    final status = rules.statusOf(node);
    final stars = rules.of(node.code).stars;
    return Semantics(
      button: true,
      label: '${node.game}, ${context.texts.nodeState(status.name)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onNode(node),
        child: SizedBox(
          width: _slot,
          child: Stack(
            children: [
              if (!last)
                Positioned(
                  left: _slot / 2,
                  top: 28,
                  child: Container(
                    width: _slot,
                    height: 6,
                    color: rules.of(node.code).validated
                        ? color
                        : const Color(0xFFB9A877),
                  ),
                ),
              // La ligne vers le nœud d'avant passe sous le rond.
              if (_nodes.first != node)
                Positioned(
                  left: 0,
                  top: 28,
                  child: Container(
                    width: _slot / 2,
                    height: 6,
                    color:
                        rules
                            .of(_nodes[_nodes.indexOf(node) - 1].code)
                            .validated
                        ? color
                        : const Color(0xFFB9A877),
                  ),
                ),
              ExcludeSemantics(
                child: Column(
                  children: [
                    Center(
                      child: NodeBadge(status: status, color: color),
                    ),
                    SizedBox(
                      height: 20,
                      child: stars == 0
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < stars; i++)
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 18,
                                    color: Color(0xFFE09B00),
                                  ),
                              ],
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        frenchSpaces(node.game),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.15,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      node.grade.code,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.softGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({
    required this.quest,
    required this.rules,
    required this.onTap,
  });

  final Quest quest;
  final MapRules rules;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = rules.questDone(quest);
    return Material(
      color: const Color(0xFFFFF8E8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: Color(0xFF8A5A2B), width: 3),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                context.texts.quest(quest.name),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final code in quest.requires)
                if (rules.catalogue[code] case final node?)
                  Row(
                    spacing: 10,
                    children: [
                      NodeBadge(
                        status: rules.of(code).validated
                            ? NodeStatus.done
                            : NodeStatus.locked,
                        color: AppColors.archipelago(node.archipelago),
                        size: 34,
                      ),
                      Expanded(child: Text(node.game)),
                    ],
                  ),
              if (done)
                Text(
                  context.texts.questDone,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
