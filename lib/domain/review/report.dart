/// Une remarque sur une question, faite pendant la relecture (EF-31).
class Report {
  const Report({
    required this.createdAt,
    required this.node,
    required this.level,
    required this.seed,
    required this.position,
    required this.question,
    required this.kind,
    this.comment = '',
  });

  final DateTime createdAt;
  final String node;
  final int level;
  final int seed;
  final int position;
  final String question;
  final ReportKind kind;
  final String comment;
}

enum ReportKind { tooEasy, tooHard, mistake, unclear }

/// Liste des remarques au format CSV, lisible par un tableur.
String reportsToCsv(List<Report> reports, String Function(ReportKind) name) {
  String cell(Object value) => '"${'$value'.replaceAll('"', '""')}"';
  return [
    'date;noeud;palier;graine;question;enonce;remarque;commentaire',
    for (final r in reports)
      [
        r.createdAt.toIso8601String(),
        r.node,
        r.level,
        r.seed,
        r.position + 1,
        r.question,
        name(r.kind),
        r.comment,
      ].map(cell).join(';'),
  ].join('\r\n');
}
