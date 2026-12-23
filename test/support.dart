import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/app.dart';
import 'package:la_petite_aventure/data/app_database.dart';
import 'package:la_petite_aventure/data/family/family_repository.dart';
import 'package:la_petite_aventure/domain/family/child.dart';
import 'package:la_petite_aventure/domain/family/companion.dart';
import 'package:la_petite_aventure/domain/family/grade.dart';
import 'package:la_petite_aventure/services/family/pin_service.dart';
import 'package:la_petite_aventure/services/session/speech_service.dart';
import 'package:la_petite_aventure/state/family/family_state.dart';
import 'package:la_petite_aventure/state/session/sound_state.dart';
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
/// du test (sinon elle serait partagée avec le suivant).
Future<Database> openTestDatabase() async {
  sqfliteFfiInit();
  final database = await openAppDatabase(
    databaseFactoryFfiNoIsolate,
    inMemoryDatabasePath,
  );
  addTearDown(database.close);
  return database;
}

/// Retient les textes prononcés au lieu de les lire.
class FakeSpeech implements SpeechService {
  FakeSpeech({this.available = true, this.muted = false});

  bool available;
  bool muted;
  final List<String> spoken = [];

  @override
  Future<bool> initialize() async => available;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}

  @override
  Future<bool> isMuted() async => muted;

  @override
  Future<void> raiseVolume() async => muted = false;

  /// À appeler pour simuler les touches de volume du téléphone.
  late VoidCallback volumeChanged;

  @override
  void onVolumeChanged(VoidCallback listener) => volumeChanged = listener;
}

/// Application complète sur une base de test. Sans [pin], c'est la première
/// ouverture.
Future<({PetiteAventureApp app, FamilyState family, FakeSpeech speech})>
buildTestApp({
  String? pin,
  List<Child> children = const [],
  String? initialLocation,
  FakeSpeech? speech,
}) async {
  final repository = FamilyRepository(await openTestDatabase());
  final pins = PinService(repository);
  if (pin != null) await pins.define(pin);
  for (final child in children) {
    await repository.saveChild(child);
  }
  final family = FamilyState(repository: repository, pin: pins);
  await family.load();
  final voice = speech ?? FakeSpeech();
  return (
    app: PetiteAventureApp(
      family: family,
      sound: SoundState(voice)..start(),
      initialLocation: initialLocation,
    ),
    family: family,
    speech: voice,
  );
}
