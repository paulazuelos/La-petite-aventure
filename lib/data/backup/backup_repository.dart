import 'dart:convert';

import 'package:sqflite/sqflite.dart';

/// Le fichier choisi n'est pas une sauvegarde lisible.
class BackupException implements Exception {
  const BackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Sauvegarde complète de la famille dans un fichier texte (EF-24).
class BackupRepository {
  BackupRepository(this._db);

  static const _format = 'la-petite-aventure';
  static const version = 1;

  /// Tables, dans l'ordre où les clés étrangères permettent de les remplir.
  static const _tables = [
    'settings', 'children', 'disabled_games', 'progress', 'days', 'plays', //
    'answers', 'rewards',
  ];

  final Database _db;

  Future<String> export(DateTime now) async => jsonEncode({
    'format': _format,
    'version': version,
    'date': now.toIso8601String(),
    'tables': {for (final table in _tables) table: await _db.query(table)},
  });

  /// Remplace tout par la sauvegarde. En cas d'erreur, rien ne change.
  Future<void> restore(String content) async {
    final Map<String, Object?> tables;
    try {
      final data = jsonDecode(content) as Map<String, Object?>;
      if (data['format'] != _format) {
        throw const BackupException('Ce fichier n’est pas une sauvegarde.');
      }
      if (data['version'] != version) {
        throw const BackupException(
          'Cette sauvegarde vient d’une version plus récente.',
        );
      }
      tables = data['tables']! as Map<String, Object?>;
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException('Ce fichier n’est pas une sauvegarde.');
    }
    try {
      await _db.transaction((txn) async {
        for (final table in _tables.reversed) {
          await txn.delete(table);
        }
        for (final table in _tables) {
          for (final row in tables[table]! as List) {
            await txn.insert(table, (row as Map).cast<String, Object?>());
          }
        }
      });
    } catch (_) {
      throw const BackupException('Cette sauvegarde est abîmée.');
    }
  }
}
