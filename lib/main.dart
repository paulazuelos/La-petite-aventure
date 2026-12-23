import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/family/family_repository.dart';
import 'data/session/play_repository.dart';
import 'services/family/pin_service.dart';
import 'services/session/speech_service.dart';
import 'state/family/family_state.dart';
import 'state/session/sound_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);

  final path = p.join(await getDatabasesPath(), 'petite_aventure.db');
  final database = await openAppDatabase(databaseFactory, path);
  final repository = FamilyRepository(database);
  final family = FamilyState(
    repository: repository,
    pin: PinService(repository),
  );
  await family.load();
  // Le ménage peut attendre : il ne doit pas retarder le premier écran.
  unawaited(PlayRepository(database).deleteExpiredAnswers(DateTime.now()));

  final sound = SoundState(DeviceSpeechService())..start();
  runApp(PetiteAventureApp(family: family, sound: sound));
}

/// Licences des polices, à côté de celles des paquets.
Stream<LicenseEntry> _fontLicenses() async* {
  for (final font in ['Andika', 'Fredoka']) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString('assets/fonts/LICENCE-$font.txt'));
  }
}
