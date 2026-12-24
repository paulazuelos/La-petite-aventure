import '../shared/dates.dart';

/// Ce qu'un enfant a fait sur un nœud.
class NodeProgress {
  const NodeProgress({
    this.level = 1,
    this.stars = 0,
    this.successes = 0,
    this.nextReview,
    this.explainedAt,
    this.opened = false,
  });

  /// Palier proposé, de 1 à 3.
  final int level;

  /// Une étoile par palier réussi : la deuxième valide le nœud (DEC-15).
  final int stars;

  /// Révisions réussies, la validation comprise.
  final int successes;

  /// Jour de la prochaine révision, ou `null`.
  final String? nextReview;

  /// Dernière lecture de l'explication.
  final DateTime? explainedAt;

  /// Ouvert à la main par le parent (EF-19).
  final bool opened;

  bool get validated => stars >= 2;
  bool isDue(String today) =>
      validated && nextReview != null && nextReview!.compareTo(today) <= 0;

  /// Délais de révision, en jours (EF-15).
  static const reviewDelays = [2, 7, 21];

  NodeProgress copyWith({
    int? level,
    int? stars,
    int? successes,
    String? Function()? nextReview,
    DateTime? explainedAt,
    bool? opened,
  }) => NodeProgress(
    level: level ?? this.level,
    stars: stars ?? this.stars,
    successes: successes ?? this.successes,
    nextReview: nextReview == null ? this.nextReview : nextReview(),
    explainedAt: explainedAt ?? this.explainedAt,
    opened: opened ?? this.opened,
  );

  /// Progression après une série au palier [level].
  NodeProgress afterSeries({
    required int level,
    required bool passed,
    required DateTime today,
  }) {
    final day = dayKey(today);
    String review(int days) =>
        dayKey(DateTime(today.year, today.month, today.day + days));
    if (!passed) {
      // Une révision ratée revient vite ; la suite du chemin reste ouverte.
      return isDue(day)
          ? copyWith(successes: 1, nextReview: () => review(reviewDelays.first))
          : this;
    }
    final newStars = level > stars ? level : stars;
    final next = copyWith(stars: newStars, level: level < 3 ? level + 1 : 3);
    if (level < 2) return next;
    if (!validated) {
      return next.copyWith(
        successes: 1,
        nextReview: () => review(reviewDelays.first),
      );
    }
    if (!isDue(day)) return next;
    return next.copyWith(
      successes: successes + 1,
      nextReview: () => successes < reviewDelays.length
          ? review(reviewDelays[successes])
          : null,
    );
  }
}
