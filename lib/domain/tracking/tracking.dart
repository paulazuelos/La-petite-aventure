import '../content/catalogue.dart';
import '../content/game_node.dart';
import '../session/play.dart';

/// Les sept jours de la semaine de [date], du lundi au dimanche.
List<DateTime> weekOf(DateTime date) => [
  for (var i = 0; i < 7; i++)
    DateTime(date.year, date.month, date.day - date.weekday + 1 + i),
];

/// Longueur de la série jouée et score demandé.
({int total, int required}) seriesOf(GameNode node, int level) {
  final spec = node
      .levels[(level > node.levels.length ? node.levels.length : level) - 1];
  return (
    total: spec.length,
    required: spec.required ?? (spec.length * .8).ceil(),
  );
}

/// Une notion qui résiste : plusieurs séries ratées de suite.
class Struggle {
  const Struggle(this.node, this.failures);
  final GameNode node;
  final int failures;
}

/// Notions à accompagner : au moins [threshold] séries ratées depuis la
/// dernière réussite, de la plus difficile à la moins difficile.
List<Struggle> strugglesIn(
  Catalogue catalogue,
  List<Play> plays, {
  int threshold = 3,
}) {
  final failures = <String, int>{};
  for (final play in plays.where((play) => play.finished)) {
    final node = catalogue[play.node];
    if (node == null) continue;
    failures[play.node] = play.score >= seriesOf(node, play.level).required
        ? 0
        : (failures[play.node] ?? 0) + 1;
  }
  return [
    for (final MapEntry(:key, :value) in failures.entries)
      if (value >= threshold) Struggle(catalogue[key]!, value),
  ]..sort((a, b) => b.failures.compareTo(a.failures));
}
