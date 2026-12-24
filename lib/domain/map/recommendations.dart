import 'dart:math';

import '../content/game_node.dart';
import '../session/play.dart';
import 'map_rules.dart';

enum Reason { review, neglected, fresh }

class Recommendation {
  const Recommendation(this.node, this.reason);
  final GameNode node;
  final Reason reason;
}

/// Les trois exercices proposés au début de la séance (EF-10) : un nœud à
/// revoir ou peu réussi, un nœud ouvert délaissé, un nouveau nœud. Ils viennent
/// si possible d'archipels différents.
///
/// [plays] va du plus ancien au plus récent.
List<Recommendation> recommend(MapRules rules, List<Play> plays) {
  final last = <String, Play>{};
  final played = <String, int>{};
  for (final play in plays.where((play) => play.finished)) {
    last[play.node] = play;
    played[play.node] = (played[play.node] ?? 0) + 1;
  }
  final random = Random(rules.today.hashCode);
  final nodes = [
    for (final branch in rules.catalogue.branches)
      for (final node in rules.visibleIn(branch))
        if (rules.statusOf(node).playable) node,
  ]..shuffle(random);
  // Les nœuds de la classe passent avant ceux des classes précédentes.
  final own = [
    ...nodes.where((n) => n.grade == rules.grade),
    ...nodes.where((n) => n.grade != rules.grade).toList()
      ..sort((a, b) => b.grade.index - a.grade.index),
  ];
  final review = [
    ...own.where((n) => rules.statusOf(n) == NodeStatus.review),
    // Commencé sans être validé : le moins bien réussi d'abord.
    ...own
        .where((n) => last.containsKey(n.code) && !rules.of(n.code).validated)
        .toList()
      ..sort((a, b) => last[a.code]!.score - last[b.code]!.score),
  ];
  final neglected = own.where((n) => last.containsKey(n.code)).toList()
    ..sort(
      (a, b) => last[a.code]!.startedAt.compareTo(last[b.code]!.startedAt),
    );
  final fresh = own.where((n) => !last.containsKey(n.code)).toList();

  final chosen = <Recommendation>[];
  void add(List<GameNode> candidates, Reason reason) {
    if (chosen.length == 3) return;
    final free = candidates.where(
      (n) => chosen.every((c) => c.node.code != n.code),
    );
    final elsewhere = free.where(
      (n) => chosen.every((c) => c.node.archipelago != n.archipelago),
    );
    if ((elsewhere.firstOrNull ?? free.firstOrNull) case final node?) {
      chosen.add(Recommendation(node, reason));
    }
  }

  // Le dernier nœud joué n'est pas proposé une quatrième fois (EF-22).
  final streak = _streak(plays);
  bool allowed(GameNode node) => streak == null || node.code != streak;
  add(review.where(allowed).toList(), Reason.review);
  add(neglected.where(allowed).toList(), Reason.neglected);
  while (chosen.length < 3) {
    final before = chosen.length;
    add(fresh, Reason.fresh);
    if (chosen.length == before) add(neglected, Reason.neglected);
    if (chosen.length == before) break;
  }
  return chosen;
}

/// Code du nœud joué trois fois de suite, s'il y en a un.
String? _streak(List<Play> plays) {
  final finished = plays.where((play) => play.finished).toList();
  if (finished.length < 3) return null;
  final [a, b, c] = finished.sublist(finished.length - 3);
  return a.node == b.node && b.node == c.node ? c.node : null;
}
