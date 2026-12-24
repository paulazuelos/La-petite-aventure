import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/app.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:la_petite_aventure/app_states.dart';
import 'package:la_petite_aventure/data/app_database.dart';
import 'package:la_petite_aventure/data/family/family_repository.dart';
import 'package:la_petite_aventure/domain/content/catalogue.dart';
import 'package:la_petite_aventure/domain/content/game_node.dart';
import 'package:la_petite_aventure/domain/content/lexicon.dart';
import 'package:la_petite_aventure/domain/family/child.dart';
import 'package:la_petite_aventure/domain/family/companion.dart';
import 'package:la_petite_aventure/domain/family/grade.dart';
import 'package:la_petite_aventure/services/family/device_service.dart';
import 'package:la_petite_aventure/services/family/pin_service.dart';
import 'package:la_petite_aventure/services/session/speech_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Date « du jour » dans tous les tests : jeudi 24 décembre 2026.
final testNow = DateTime(2026, 12, 24, 17, 30);

/// Enfants inventés, ceux de la charte.
const lina = Child(
  name: 'Lina',
  grade: Grade.ce1,
  dailyMinutes: 15,
  companion: Companion.hulotte,
);
const tom = Child(
  name: 'Tom',
  grade: Grade.gs,
  dailyMinutes: 10,
  companion: Companion.filou,
);

/// Base SQLite en mémoire, exécutée sur le PC sans téléphone et fermée à la fin
/// du test. Chaque appel en ouvre une nouvelle.
Future<Database> openTestDatabase() async {
  sqfliteFfiInit();
  final database = await openAppDatabase(
    databaseFactoryFfiNoIsolate,
    inMemoryDatabasePath,
    shared: false,
  );
  addTearDown(database.close);
  return database;
}

/// Tout le contenu de l'application, lu une seule fois sur le disque.
final Catalogue testCatalogue = _readCatalogue();

Catalogue _readCatalogue() {
  Object? json(String path) => jsonDecode(File(path).readAsStringSync());
  final files = Directory('assets/content/nodes').listSync()
    ..sort((a, b) => a.path.compareTo(b.path));
  return Catalogue(
    nodes: [
      for (final file in files)
        GameNode.fromJson((json(file.path)! as Map).cast<String, Object?>()),
    ],
    lexicon: Lexicon.fromJson(
      (json('assets/content/lexique.json')! as Map).cast<String, Object?>(),
    ),
    quests: [
      for (final quest in json('assets/content/quests.json')! as List)
        Quest.fromJson((quest as Map).cast<String, Object?>()),
    ],
  );
}

/// Par défaut, les tests dessinent des carrés à la place des lettres. Les vraies
/// polices sont nécessaires pour contrôler les débordements.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  await load('Fredoka', ['assets/fonts/Fredoka-variable.ttf']);
  await load('Andika', [
    'assets/fonts/Andika-Regular.ttf',
    'assets/fonts/Andika-Bold.ttf',
  ]);
  await load('MaterialIcons', [
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
        'material_fonts/MaterialIcons-Regular.otf',
  ]);
}

/// Retient les textes prononcés et les sons joués au lieu de les lire.
class FakeSpeech implements SpeechService {
  FakeSpeech({this.available = true, this.muted = false});

  bool available;
  bool muted;
  final List<String> spoken = [];
  final List<String> played = [];

  /// Dernière phrase commencée et pas encore coupée.
  String? voice;

  @override
  Future<bool> initialize() async => available;

  @override
  Future<void> speak(String text) async {
    voice = text;
    spoken.add(text);
  }

  @override
  Future<void> playAssets(List<String> assets) async => played.addAll(assets);

  @override
  Future<void> playEffect(String asset) async => played.add(asset);

  @override
  Future<void> stop() async => voice = null;

  @override
  Future<bool> isMuted() async => muted;

  @override
  Future<void> raiseVolume() async => muted = false;

  /// À appeler pour simuler les touches de volume du téléphone.
  late VoidCallback volumeChanged;

  @override
  void onVolumeChanged(VoidCallback listener) => volumeChanged = listener;
}

/// Retient le fichier enregistré et le rend quand on en demande un.
class FakeDevice implements DeviceService {
  String? fileName;
  String? content;

  /// Le téléphone reconnaît son propriétaire ; `null` : pas de verrouillage.
  bool? owner = true;

  @override
  Future<bool> saveFile(String name, String content) async {
    fileName = name;
    this.content = content;
    return true;
  }

  @override
  Future<String?> openFile() async => content;

  @override
  Future<bool?> confirmOwner(String title) async => owner;
}

/// Horloge que le test avance à la main.
class TestClock {
  DateTime now = testNow;
  DateTime call() => now;
}

typedef TestApp = ({
  PetiteAventureApp app,
  AppStates states,
  FakeSpeech speech,
  FakeDevice device,
  TestClock clock,
});

/// Application complète sur une base de test. Sans [pin], c'est la première
/// ouverture. [prepare] remplit la base avant l'ouverture.
Future<TestApp> buildTestApp({
  String? pin,
  List<Child> children = const [],
  String? initialLocation,
  FakeSpeech? speech,
  Future<void> Function(Database database)? prepare,
}) async {
  await initializeDateFormatting('fr');
  final database = await openTestDatabase();
  final repository = FamilyRepository(database);
  if (pin != null) await PinService(repository).define(pin);
  for (final child in children) {
    await repository.saveChild(child);
  }
  await prepare?.call(database);
  final voice = speech ?? FakeSpeech();
  final device = FakeDevice();
  final clock = TestClock();
  final states = AppStates(
    database: database,
    catalogue: testCatalogue,
    speech: voice,
    device: device,
    clock: clock.call,
    // Toujours les mêmes questions : un échec se rejoue.
    random: Random(1),
  );
  await states.load();
  states.sound.start();
  return (
    app: PetiteAventureApp(states: states, initialLocation: initialLocation),
    states: states,
    speech: voice,
    device: device,
    clock: clock,
  );
}
