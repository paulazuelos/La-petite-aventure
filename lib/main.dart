import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'app.dart';
import 'app_states.dart';
import 'data/app_database.dart';
import 'data/content/content_repository.dart';
import 'services/family/device_service.dart';
import 'services/session/speech_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_assetLicenses);

  final content = ContentRepository(rootBundle);
  final path = p.join(await getDatabasesPath(), 'petite_aventure.db');
  final (database, catalogue, voices, _) = await (
    openAppDatabase(databaseFactory, path),
    content.load(),
    content.loadVoices(),
    initializeDateFormatting('fr'),
  ).wait;
  final states = AppStates(
    database: database,
    catalogue: catalogue,
    speech: DeviceSpeechService(),
    device: PlatformDeviceService(),
    recordedVoices: voices,
  );
  await states.load();
  states.sound.start();
  runApp(PetiteAventureApp(states: states));
}

/// Licences des polices et des dessins, à côté de celles des paquets.
Stream<LicenseEntry> _assetLicenses() async* {
  for (final (name, file) in [
    ('Andika', 'assets/fonts/LICENCE-Andika.txt'),
    ('Fredoka', 'assets/fonts/LICENCE-Fredoka.txt'),
    ('Fluent Emoji', 'assets/images/LICENCE-fluent-emoji.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(file));
  }
}
