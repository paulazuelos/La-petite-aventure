import 'package:sqflite/sqflite.dart';

import '../../domain/family/child.dart';
import '../../domain/family/companion.dart';
import '../../domain/family/grade.dart';

/// Réglages généraux et enfants de la famille.
class FamilyRepository {
  FamilyRepository(this._db);

  final Database _db;

  Future<String?> readSetting(String key) async {
    final rows = await _db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> writeSetting(String key, String value) => _db.insert(
    'settings',
    {'key': key, 'value': value},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<List<Child>> fetchChildren() async {
    final rows = await _db.query('children', orderBy: 'id');
    return [
      for (final row in rows)
        Child(
          id: row['id'] as int,
          name: row['name'] as String,
          grade: Grade.fromCode(row['grade'] as String),
          dailyMinutes: row['daily_minutes'] as int,
          companion: switch (row['companion']) {
            final String code => Companion.values.byName(code),
            _ => null,
          },
        ),
    ];
  }

  /// Ajoute ou met à jour [child], et le renvoie avec son identifiant.
  Future<Child> saveChild(Child child) async {
    final values = {
      'name': child.name,
      'grade': child.grade.code,
      'daily_minutes': child.dailyMinutes,
      'companion': child.companion?.name,
    };
    if (child.id case final id?) {
      await _db.update('children', values, where: 'id = ?', whereArgs: [id]);
      return child;
    }
    return child.copyWith(id: await _db.insert('children', values));
  }

  /// Supprime l'enfant et, par les clés étrangères, toutes ses données.
  Future<void> deleteChild(int id) =>
      _db.delete('children', where: 'id = ?', whereArgs: [id]);
}
