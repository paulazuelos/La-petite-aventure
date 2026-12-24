import 'package:sqflite/sqflite.dart';

import '../../domain/map/node_progress.dart';
import '../../domain/map/reward.dart';
import '../../domain/session/day_log.dart';

/// Progression, journées, récompenses et jeux désactivés d'un enfant.
class ProgressRepository {
  ProgressRepository(this._db);

  final Database _db;

  static const _opened = 'opened';

  Future<Map<String, NodeProgress>> fetchProgress(int childId) async {
    final rows = await _db.query(
      'progress',
      where: 'child_id = ?',
      whereArgs: [childId],
    );
    return {
      for (final row in rows)
        row['node'] as String: NodeProgress(
          level: row['level'] as int,
          stars: row['stars'] as int,
          successes: row['successes'] as int,
          nextReview: row['next_review_day'] as String?,
          explainedAt: switch (row['explained_at']) {
            final String date => DateTime.parse(date),
            _ => null,
          },
          opened: row['state'] == _opened,
        ),
    };
  }

  Future<void> saveProgress(int childId, String node, NodeProgress progress) =>
      _db.insert('progress', {
        'child_id': childId,
        'node': node,
        'state': progress.opened ? _opened : 'open',
        'level': progress.level,
        'stars': progress.stars,
        'successes': progress.successes,
        'next_review_day': progress.nextReview,
        'explained_at': progress.explainedAt?.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Journées de l'enfant, de la plus ancienne à la plus récente.
  Future<List<DayLog>> fetchDays(int childId) async {
    final rows = await _db.query(
      'days',
      where: 'child_id = ?',
      whereArgs: [childId],
      orderBy: 'day',
    );
    return [
      for (final row in rows)
        DayLog(
          day: row['day'] as String,
          seconds: row['seconds_played'] as int,
          extensions: row['extensions'] as int,
          endAnnounced: row['end_announced'] == 1,
        ),
    ];
  }

  /// Écrit la journée. Une mise à jour, et non un remplacement : remplacer la
  /// ligne effacerait les exercices qui en dépendent.
  Future<void> saveDay(int childId, DayLog log) => _db.transaction((txn) async {
    final values = {
      'seconds_played': log.seconds,
      'extensions': log.extensions,
      'end_announced': log.endAnnounced ? 1 : 0,
    };
    final updated = await txn.update(
      'days',
      values,
      where: 'child_id = ? AND day = ?',
      whereArgs: [childId, log.day],
    );
    if (updated == 0) {
      await txn.insert('days', {
        'child_id': childId,
        'day': log.day,
        ...values,
      });
    }
  });

  Future<List<Reward>> fetchRewards(int childId) async {
    final rows = await _db.query(
      'rewards',
      where: 'child_id = ?',
      whereArgs: [childId],
      orderBy: 'id',
    );
    return [
      for (final row in rows)
        Reward(
          id: row['id'] as int,
          kind: RewardKind.values.byName(row['kind'] as String),
          code: row['code'] as String,
          day: row['day'] as String,
          place: switch ((row['place_x'], row['place_y'])) {
            (final num x, final num y) => (x.toDouble(), y.toDouble()),
            _ => null,
          },
        ),
    ];
  }

  Future<void> addReward(int childId, Reward reward) => _db.insert('rewards', {
    'child_id': childId,
    'kind': reward.kind.name,
    'code': reward.code,
    'day': reward.day,
    'place_x': reward.place?.$1,
    'place_y': reward.place?.$2,
  });

  Future<void> placeReward(int id, (double, double)? place) => _db.update(
    'rewards',
    {'place_x': place?.$1, 'place_y': place?.$2},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<Set<String>> fetchDisabledGames(int childId) async {
    final rows = await _db.query(
      'disabled_games',
      where: 'child_id = ?',
      whereArgs: [childId],
    );
    return {for (final row in rows) row['game'] as String};
  }

  Future<void> setGameDisabled(
    int childId,
    String game, {
    required bool disabled,
  }) => disabled
      ? _db.insert('disabled_games', {
          'child_id': childId,
          'game': game,
        }, conflictAlgorithm: ConflictAlgorithm.ignore)
      : _db.delete(
          'disabled_games',
          where: 'child_id = ? AND game = ?',
          whereArgs: [childId, game],
        );
}
