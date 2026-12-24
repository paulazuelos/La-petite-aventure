import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/session/recorded_voices.dart';
import '../../domain/session/speech_line.dart';
import '../../services/session/speech_service.dart';

/// Bruitages livrés avec l'application.
enum SoundEffect {
  right,
  retry,
  win,
  drum,
  tap;

  String get asset => 'assets/sounds/effects/$name.wav';
}

/// Voix, bruitages et volume du téléphone.
class SoundState extends ChangeNotifier {
  SoundState(this._speech, {this.recordedVoices = RecordedVoices.none});

  final SpeechService _speech;

  /// Une phrase absente est dite par la voix du téléphone.
  final RecordedVoices recordedVoices;

  /// Optimiste au départ : l'initialisation de la voix peut prendre quelques
  /// secondes et ne doit pas retarder l'affichage.
  bool speechAvailable = true;

  /// Le volume de la voix est à zéro : l'enfant n'entendrait rien.
  bool muted = false;

  /// Réglages de la famille (EF-25).
  bool effectsEnabled = true;

  int _line = 0;
  Timer? _pause;

  void start() {
    _speech.onVolumeChanged(checkVolume);
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    speechAvailable = await _speech.initialize();
    notifyListeners();
    await checkVolume();
  }

  /// Relit le volume, que l'utilisateur peut changer à tout moment.
  Future<void> checkVolume() async {
    final value = await _speech.isMuted();
    if (value == muted) return;
    muted = value;
    notifyListeners();
  }

  Future<void> raiseVolume() async {
    await _speech.raiseVolume();
    await checkVolume();
  }

  /// Dit [line], qui peut contenir des sons isolés et des silences. Une
  /// nouvelle phrase coupe la précédente. Se termine quand tout est dit.
  Future<void> speak(String line) async {
    final current = ++_line;
    _pause?.cancel();
    await _speech.stop();
    unawaited(checkVolume());
    for (final part in parseSpeech(line)) {
      if (current != _line) return;
      switch (part) {
        case SpokenText(:final text):
          final recorded = recordedVoices.find(text);
          await (recorded == null
              ? _speech.speak(text)
              : _speech.playAssets(recorded));
        case SoundPart(:final asset):
          await _speech.playAssets([asset]);
        case PausePart(:final duration):
          final done = Completer<void>();
          _pause = Timer(duration, done.complete);
          await done.future;
      }
    }
  }

  Future<void> stop() {
    _line++;
    _pause?.cancel();
    return _speech.stop();
  }

  void play(SoundEffect effect) {
    if (effectsEnabled) unawaited(_speech.playEffect(effect.asset));
  }
}
