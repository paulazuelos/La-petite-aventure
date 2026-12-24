import 'dart:async';
import 'dart:math';

import 'package:sqflite/sqflite.dart';

import 'data/backup/backup_repository.dart';
import 'data/family/family_repository.dart';
import 'data/map/progress_repository.dart';
import 'data/review/report_repository.dart';
import 'data/session/play_repository.dart';
import 'domain/content/catalogue.dart';
import 'domain/session/recorded_voices.dart';
import 'services/family/device_service.dart';
import 'services/family/pin_service.dart';
import 'services/session/speech_service.dart';
import 'state/family/family_state.dart';
import 'state/family/parent_state.dart';
import 'state/family/settings_state.dart';
import 'state/session/adventure_state.dart';
import 'state/session/sound_state.dart';

/// Assemble la base, les services et les états. Partagé par l'application et
/// par ses tests.
class AppStates {
  AppStates({
    required Database database,
    required this.catalogue,
    required SpeechService speech,
    required DeviceService device,
    RecordedVoices recordedVoices = RecordedVoices.none,
    DateTime Function()? clock,
    Random? random,
  }) : _plays = PlayRepository(database),
       _clock = clock ?? DateTime.now,
       reports = ReportRepository(database),
       sound = SoundState(speech, recordedVoices: recordedVoices) {
    final repository = FamilyRepository(database);
    final progress = ProgressRepository(database);
    family = FamilyState(
      repository: repository,
      pin: PinService(repository),
      clock: clock,
    );
    settings = SettingsState(repository)..addListener(_applySettings);
    adventure = AdventureState(
      catalogue: catalogue,
      progressRepository: progress,
      plays: _plays,
      clock: clock,
      random: random,
    );
    parent = ParentState(
      catalogue: catalogue,
      progress: progress,
      plays: _plays,
      reports: reports,
      backup: BackupRepository(database),
      device: device,
      clock: clock,
    );
  }

  final Catalogue catalogue;
  final PlayRepository _plays;
  final DateTime Function() _clock;
  final ReportRepository reports;
  final SoundState sound;
  late final FamilyState family;
  late final SettingsState settings;
  late final AdventureState adventure;
  late final ParentState parent;

  /// Lit la famille et ses réglages. Sert aussi après une restauration.
  Future<void> load() async {
    adventure.forget();
    await settings.load();
    await family.load();
    // Le ménage peut attendre : il ne doit pas retarder le premier écran.
    unawaited(_plays.deleteExpiredAnswers(_clock()));
  }

  void _applySettings() {
    sound.effectsEnabled = settings[.effects];
    adventure.reviewMode = settings[.review];
  }

  void dispose() {
    adventure.dispose();
    parent.dispose();
    settings.dispose();
    family.dispose();
    sound.dispose();
  }
}
