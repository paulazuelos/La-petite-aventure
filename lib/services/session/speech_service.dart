import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Synthèse vocale. Abstraite pour être remplacée par un double en test.
abstract class SpeechService {
  /// Prépare la voix ; renvoie `false` si le français est indisponible.
  Future<bool> initialize();
  Future<void> speak(String text);
  Future<void> stop();

  /// Vrai si le volume multimédia, utilisé par la voix, est à zéro.
  Future<bool> isMuted();

  /// Remet le volume multimédia à la moitié de son maximum.
  Future<void> raiseVolume();

  /// Appelle [listener] quand un volume du téléphone a pu changer.
  void onVolumeChanged(VoidCallback listener);
}

/// Voix du téléphone : elle prend le relais quand un enregistrement manque.
class DeviceSpeechService implements SpeechService {
  static const _language = 'fr-FR';

  /// Un peu plus lent que la normale (0.5) pour bien détacher les sons.
  static const _rate = 0.4;

  /// Implémenté dans `MainActivity.kt`. Sur iPhone, le canal reste à écrire
  /// (LOT-03) : le son y est toujours considéré comme actif.
  static const _volume = MethodChannel('petite_aventure/volume');

  final FlutterTts _tts = FlutterTts();

  @override
  Future<bool> initialize() async {
    try {
      if (await _tts.isLanguageAvailable(_language) != true) return false;
      await _tts.setLanguage(_language);
      await _tts.setSpeechRate(_rate);
      return true;
    } catch (error) {
      debugPrint('Synthèse vocale indisponible : $error');
      return false;
    }
  }

  @override
  Future<void> speak(String text) async {
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (error) {
      debugPrint('Lecture impossible : $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('Arrêt de la lecture impossible : $error');
    }
  }

  @override
  Future<bool> isMuted() async {
    try {
      return await _volume.invokeMethod<bool>('isMuted') ?? false;
    } catch (error) {
      debugPrint('Volume illisible : $error');
      return false;
    }
  }

  @override
  Future<void> raiseVolume() async {
    try {
      await _volume.invokeMethod<void>('raise');
    } catch (error) {
      debugPrint('Réglage du volume impossible : $error');
    }
  }

  @override
  void onVolumeChanged(VoidCallback listener) =>
      _volume.setMethodCallHandler((_) async => listener());
}
