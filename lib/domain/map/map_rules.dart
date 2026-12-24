import '../content/catalogue.dart';
import '../content/game_node.dart';
import '../family/grade.dart';
import 'node_progress.dart';

enum NodeStatus {
  /// Notion de la classe suivante, pas encore dévoilée.
  misty,

  /// Attend que le nœud précédent soit validé.
  locked,
  open,
  done,

  /// Validé, à revoir aujourd'hui.
  review;

  bool get playable => index >= open.index;
}

/// Règles de déblocage de la carte (section 6 de la spécification).
class MapRules {
  const MapRules({
    required this.catalogue,
    required this.grade,
    required this.progress,
    required this.today,
    this.disabledGames = const {},
    this.everythingOpen = false,
  });

  final Catalogue catalogue;
  final Grade grade;
  final Map<String, NodeProgress> progress;
  final String today;
  final Set<String> disabledGames;

  /// Mode relecture : tous les nœuds sont ouverts (EF-31).
  final bool everythingOpen;

  NodeProgress of(String code) => progress[code] ?? const NodeProgress();
  bool _done(GameNode node) => of(node.code).validated;

  /// Nœuds affichés : ceux d'un jeu désactivé disparaissent et ne bloquent
  /// rien.
  List<GameNode> visibleIn(Branch branch) => [
    for (final node in branch.nodes)
      if (!disabledGames.contains(node.game)) node,
  ];

  NodeStatus statusOf(GameNode node) {
    final state = of(node.code);
    if (state.validated) {
      return state.isDue(today) ? NodeStatus.review : NodeStatus.done;
    }
    if (everythingOpen || state.opened || node.grade.index < grade.index) {
      return NodeStatus.open;
    }
    final nodes = visibleIn(catalogue.branchOf(node));
    if (node.grade.index > grade.index) {
      // La brume se lève quand la classe précédente est finie sur la branche.
      final before = nodes.where((n) => n.grade.index < node.grade.index);
      final own = before.where((n) => n.grade.index >= grade.index);
      final needed = own.isEmpty ? before : own;
      if (needed.isEmpty || !needed.every(_done)) return NodeStatus.misty;
    }
    return switch (previousOf(node)) {
      final previous? when !_done(previous) => NodeStatus.locked,
      _ => NodeStatus.open,
    };
  }

  /// Nœud à valider avant [node], dans la même classe.
  GameNode? previousOf(GameNode node) {
    final nodes = visibleIn(catalogue.branchOf(node));
    final index = nodes.indexOf(node);
    if (index <= 0 || nodes[index - 1].grade != node.grade) return null;
    return nodes[index - 1];
  }

  /// Nœud suivant de la branche, s'il existe.
  GameNode? nextOf(GameNode node) {
    final nodes = visibleIn(catalogue.branchOf(node));
    final index = nodes.indexOf(node);
    return index < 0 || index + 1 >= nodes.length ? null : nodes[index + 1];
  }

  /// Un nœud plus facile, après plusieurs séries ratées (EF-16).
  GameNode? easierThan(GameNode node) {
    final nodes = visibleIn(catalogue.branchOf(node));
    final index = nodes.indexOf(node);
    return index <= 0 ? null : nodes[index - 1];
  }

  bool questOpen(Quest quest) =>
      everythingOpen || quest.requires.every((code) => of(code).validated);
  bool questDone(Quest quest) => of(quest.code).stars > 0;

  /// Quêtes montrées : celles de la classe, et les plus anciennes une fois
  /// ouvertes.
  Iterable<Quest> get quests => catalogue.quests.where(
    (quest) =>
        quest.grade == grade ||
        (quest.grade.index < grade.index && questOpen(quest)),
  );
}
