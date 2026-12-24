import 'package:sqflite/sqflite.dart';

import '../../domain/review/report.dart';

/// Remarques faites pendant la relecture.
class ReportRepository {
  ReportRepository(this._db);

  final Database _db;

  Future<void> add(Report report) => _db.insert('reports', {
    'created_at': report.createdAt.toIso8601String(),
    'node': report.node,
    'level': report.level,
    'seed': report.seed,
    'position': report.position,
    'question': report.question,
    'kind': report.kind.name,
    'comment': report.comment,
  });

  Future<List<Report>> fetchAll() async {
    final rows = await _db.query('reports', orderBy: 'id');
    return [
      for (final row in rows)
        Report(
          createdAt: DateTime.parse(row['created_at'] as String),
          node: row['node'] as String,
          level: row['level'] as int,
          seed: row['seed'] as int,
          position: row['position'] as int,
          question: row['question'] as String,
          kind: ReportKind.values.byName(row['kind'] as String),
          comment: row['comment'] as String,
        ),
    ];
  }

  Future<void> clear() => _db.delete('reports');
}
