import 'package:sqflite/sqflite.dart';

import '../../domain/session/play.dart';
import '../../domain/shared/dates.dart';

/// Exercices joués et réponses.
///
/// Chaque réponse est écrite aussitôt : fermer l'application en pleine série ne
/// fait rien perdre (ENF-08).
class PlayRepository {
  PlayRepository(this._db);

  /// Les réponses détaillées sont effacées après ce délai, les scores restent.
  static const answerRetention = Duration(days: 90);

  final Database _db;

  Future<void> start(Play play) => _db.transaction((txn) async {
    final day = dayKey(play.startedAt);
    await txn.insert('days', {
      'child_id': play.childId,
      'day': day,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    await txn.insert('plays', {
      'id': play.id,
      'child_id': play.childId,
      'day': day,
      'node': play.node,
      'level': play.level,
      'started_at': play.startedAt.toIso8601String(),
    });
  });

  Future<void> recordAnswer(String playId, Answer answer) =>
      _db.insert('answers', {
        'play_id': playId,
        'position': answer.position,
        'question': answer.question,
        'given': answer.given,
        'correct': answer.correct ? 1 : 0,
        'attempts': answer.attempts,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> finish(
    String playId, {
    required Duration duration,
    required int score,
    required bool helpOpened,
  }) => _db.update(
    'plays',
    {
      'duration_ms': duration.inMilliseconds,
      'score': score,
      'help_opened': helpOpened ? 1 : 0,
      'finished': 1,
    },
    where: 'id = ?',
    whereArgs: [playId],
  );

  Future<List<Play>> fetchPlays(int childId) async {
    final rows = await _db.query(
      'plays',
      where: 'child_id = ?',
      whereArgs: [childId],
      orderBy: 'started_at',
    );
    return [
      for (final row in rows)
        Play(
          id: row['id'] as String,
          childId: row['child_id'] as int,
          node: row['node'] as String,
          level: row['level'] as int,
          startedAt: DateTime.parse(row['started_at'] as String),
          duration: Duration(milliseconds: row['duration_ms'] as int),
          score: row['score'] as int,
          helpOpened: row['help_opened'] == 1,
          finished: row['finished'] == 1,
        ),
    ];
  }

  Future<List<Answer>> fetchAnswers(String playId) async {
    final rows = await _db.query(
      'answers',
      where: 'play_id = ?',
      whereArgs: [playId],
      orderBy: 'position',
    );
    return [
      for (final row in rows)
        Answer(
          position: row['position'] as int,
          question: row['question'] as String,
          given: row['given'] as String,
          correct: row['correct'] == 1,
          attempts: row['attempts'] as int,
        ),
    ];
  }

  /// Efface les réponses trop anciennes à la date [now].
  Future<void> deleteExpiredAnswers(DateTime now) => _db.delete(
    'answers',
    where: 'play_id IN (SELECT id FROM plays WHERE started_at < ?)',
    whereArgs: [now.subtract(answerRetention).toIso8601String()],
  );
}
