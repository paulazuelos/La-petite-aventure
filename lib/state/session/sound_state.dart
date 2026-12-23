import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../services/session/speech_service.dart';

/// Voix et volume du téléphone.
class SoundState extends ChangeNotifier {
  SoundState(this._speech);

  final SpeechService _speech;

  /// Optimiste au départ : l'initialisation de la voix peut prendre quelques
  /// secondes et ne doit pas retarder l'affichage.
  bool speechAvailable = true;

  /// Le volume de la voix est à zéro : l'enfant n'entendrait rien.
  bool muted = false;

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

  Future<void> speak(String text) async {
    await _speech.speak(text);
    await checkVolume();
  }

  Future<void> stop() => _speech.stop();
}
