import 'package:sqflite/sqflite.dart';

/// Version du schéma SQLite.
///
/// Pour le faire évoluer : ajouter une étape à [_migrations]. Ne jamais modifier
/// les étapes existantes, les téléphones déjà équipés ne les rejouent pas.
final schemaVersion = _migrations.length;

/// Ouvre la base locale, en la créant ou en la mettant à jour si besoin.
/// [version] et [shared] servent aux tests : base ancienne, bases séparées.
Future<Database> openAppDatabase(
  DatabaseFactory factory,
  String path, {
  int? version,
  bool shared = true,
}) => factory.openDatabase(
  path,
  options: OpenDatabaseOptions(
    version: version ?? schemaVersion,
    singleInstance: shared,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) => _migrate(db, 0, version),
    onUpgrade: _migrate,
  ),
);

/// Exécutée par sqflite dans une transaction : en cas d'échec, la base reste
/// dans son état précédent.
Future<void> _migrate(Database db, int from, int to) async {
  final batch = db.batch();
  _migrations.sublist(from, to).expand((step) => step).forEach(batch.execute);
  await batch.commit(noResult: true);
}

const _migrations = [_version1, _version2];

/// Modèle de la section 8 de la spécification. Le contenu (nœuds, jeux, quêtes)
/// n'est pas dans la base : il est livré avec l'application, et `node` ou
/// `game` y renvoient par leur code.
const _version1 = [
  // Famille : empreinte du code parent et réglages généraux.
  '''
  CREATE TABLE settings (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
  )''',
  '''
  CREATE TABLE children (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    grade TEXT NOT NULL,
    companion TEXT,
    daily_minutes INTEGER NOT NULL
  )''',
  '''
  CREATE TABLE disabled_games (
    child_id INTEGER NOT NULL REFERENCES children(id) ON DELETE CASCADE,
    game TEXT NOT NULL,
    PRIMARY KEY (child_id, game)
  )''',
  '''
  CREATE TABLE progress (
    child_id INTEGER NOT NULL REFERENCES children(id) ON DELETE CASCADE,
    node TEXT NOT NULL,
    state TEXT NOT NULL,
    level INTEGER NOT NULL DEFAULT 1,
    stars INTEGER NOT NULL DEFAULT 0,
    successes INTEGER NOT NULL DEFAULT 0,
    next_review_day TEXT,
    explained_at TEXT,
    PRIMARY KEY (child_id, node)
  )''',
  '''
  CREATE TABLE days (
    child_id INTEGER NOT NULL REFERENCES children(id) ON DELETE CASCADE,
    day TEXT NOT NULL,
    seconds_played INTEGER NOT NULL DEFAULT 0,
    extensions INTEGER NOT NULL DEFAULT 0,
    end_announced INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (child_id, day)
  )''',
  '''
  CREATE TABLE plays (
    id TEXT PRIMARY KEY,
    child_id INTEGER NOT NULL,
    day TEXT NOT NULL,
    node TEXT NOT NULL,
    level INTEGER NOT NULL,
    started_at TEXT NOT NULL,
    duration_ms INTEGER NOT NULL DEFAULT 0,
    score INTEGER NOT NULL DEFAULT 0,
    help_opened INTEGER NOT NULL DEFAULT 0,
    finished INTEGER NOT NULL DEFAULT 0,
    FOREIGN KEY (child_id, day) REFERENCES days(child_id, day) ON DELETE CASCADE
  )''',
  // La clé évite d'enregistrer deux fois la même question d'une série.
  '''
  CREATE TABLE answers (
    play_id TEXT NOT NULL REFERENCES plays(id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    question TEXT NOT NULL,
    given TEXT NOT NULL,
    correct INTEGER NOT NULL,
    attempts INTEGER NOT NULL,
    PRIMARY KEY (play_id, position)
  )''',
  // place_x et place_y sont nuls tant que le décor n'est pas posé sur l'île.
  '''
  CREATE TABLE rewards (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    child_id INTEGER NOT NULL REFERENCES children(id) ON DELETE CASCADE,
    kind TEXT NOT NULL,
    code TEXT NOT NULL,
    day TEXT NOT NULL,
    place_x REAL,
    place_y REAL
  )''',
  'CREATE INDEX idx_plays_child_day ON plays(child_id, day)',
  'CREATE INDEX idx_plays_child_node ON plays(child_id, node)',
  'CREATE INDEX idx_plays_started_at ON plays(started_at)',
  'CREATE INDEX idx_rewards_child ON rewards(child_id)',
];

/// Remarques de la relecture (EF-31) : la question exacte se retrouve avec le
/// nœud, le palier, la graine et le rang.
const _version2 = [
  '''
  CREATE TABLE reports (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at TEXT NOT NULL,
    node TEXT NOT NULL,
    level INTEGER NOT NULL,
    seed INTEGER NOT NULL,
    position INTEGER NOT NULL,
    question TEXT NOT NULL,
    kind TEXT NOT NULL,
    comment TEXT NOT NULL DEFAULT ''
  )''',
];
