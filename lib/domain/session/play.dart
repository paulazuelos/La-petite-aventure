/// Un exercice joué : une série de questions sur un nœud, à un palier.
class Play {
  const Play({
    required this.id,
    required this.childId,
    required this.node,
    required this.level,
    required this.startedAt,
    this.duration = Duration.zero,
    this.score = 0,
    this.helpOpened = false,
    this.finished = false,
  });

  /// Identifiant unique, même entre deux téléphones : il laisse possible une
  /// synchronisation future.
  final String id;
  final int childId;

  /// Code du nœud dans le catalogue, par exemple `NUM-CP-2`.
  final String node;

  /// Palier, de 1 à 3.
  final int level;
  final DateTime startedAt;
  final Duration duration;

  /// Nombre de bonnes réponses du premier coup.
  final int score;
  final bool helpOpened;
  final bool finished;
}

/// La réponse à une question d'un exercice joué.
class Answer {
  const Answer({
    required this.position,
    required this.question,
    required this.given,
    required this.correct,
    this.attempts = 1,
  });

  /// Rang de la question dans la série, à partir de 0.
  final int position;
  final String question;
  final String given;
  final bool correct;
  final int attempts;
}
