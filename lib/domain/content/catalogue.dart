import '../family/grade.dart';
import 'archipelago.dart';
import 'game_node.dart';
import 'lexicon.dart';

/// Une branche d'un archipel : ses nœuds, de la petite section au CM2.
class Branch {
  const Branch(this.archipelago, this.name, this.nodes);
  final Archipelago archipelago;
  final String name;
  final List<GameNode> nodes;
}

/// Un pont entre deux archipels (EF-07). La quête se joue comme un nœud d'un
/// seul palier, et donne un décor.
class Quest {
  const Quest({
    required this.code,
    required this.name,
    required this.grade,
    required this.requires,
    required this.decor,
    required this.node,
  });

  factory Quest.fromJson(Map<String, Object?> json) => Quest(
    code: json['code']! as String,
    name: json['nom']! as String,
    grade: Grade.fromCode(json['classe']! as String),
    requires: (json['noeuds']! as List).cast<String>(),
    decor: json['decor']! as String,
    node: GameNode.fromJson({
      ...json,
      'branche': 'Quêtes',
      'rang': 0,
      'notion': json['nom'],
      'jeu': json['nom'],
      'paliers': [json['palier']],
    }),
  );

  final String code;
  final String name;
  final Grade grade;

  /// Codes des nœuds à valider.
  final List<String> requires;
  final String decor;
  final GameNode node;
}

/// Tout le contenu livré avec l'application.
class Catalogue {
  Catalogue({
    required Iterable<GameNode> nodes,
    required this.lexicon,
    this.quests = const [],
  }) : branches = _branches(nodes) {
    for (final branch in branches) {
      for (final node in branch.nodes) {
        _byCode[node.code] = node;
      }
    }
    for (final quest in quests) {
      _byCode[quest.code] = quest.node;
    }
  }

  final Lexicon lexicon;
  final List<Quest> quests;
  final List<Branch> branches;
  final _byCode = <String, GameNode>{};

  /// Nœud ou quête de ce code.
  GameNode? operator [](String code) => _byCode[code];

  Iterable<GameNode> get nodes => branches.expand((branch) => branch.nodes);

  Iterable<Branch> of(Archipelago archipelago) =>
      branches.where((branch) => branch.archipelago == archipelago);

  Branch branchOf(GameNode node) => branches.firstWhere(
    (branch) =>
        branch.archipelago == node.archipelago && branch.name == node.branch,
  );

  Quest? questOf(String code) =>
      quests.where((quest) => quest.code == code).firstOrNull;

  static List<Branch> _branches(Iterable<GameNode> nodes) {
    final groups = <(Archipelago, String), List<GameNode>>{};
    for (final node in nodes) {
      (groups[(node.archipelago, node.branch)] ??= []).add(node);
    }
    final branches = [
      for (final MapEntry(:key, :value) in groups.entries)
        Branch(key.$1, key.$2, value..sort((a, b) => a.rank.compareTo(b.rank))),
    ];
    // Archipels dans l'ordre de la carte ; dans un archipel, les branches qui
    // commencent le plus tôt d'abord.
    int order(Branch a, Branch b) {
      final byArchipelago = a.archipelago.index - b.archipelago.index;
      if (byArchipelago != 0) return byArchipelago;
      final byGrade = a.nodes.first.grade.index - b.nodes.first.grade.index;
      return byGrade != 0 ? byGrade : a.name.compareTo(b.name);
    }

    return branches..sort(order);
  }
}
