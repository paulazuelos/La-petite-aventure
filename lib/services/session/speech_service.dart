import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

/// Voix et sons. Abstraits pour être remplacés par un double en test.
abstract class SpeechService {
  /// Prépare la voix ; renvoie `false` si le français est indisponible.
  Future<bool> initialize();

  /// Dit [text] et attend la fin.
  Future<void> speak(String text);

  /// Enchaîne des enregistrements livrés avec l'application et attend la fin.
  Future<void> playAssets(List<String> assets);

  /// Joue un bruitage par-dessus la voix, sans attendre.
  Future<void> playEffect(String asset);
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

  /// Implémenté dans `MainActivity.kt`. Sur iPhone, le canal n'est pas écrit :
  /// le son y est toujours considéré comme actif.
  static const _volume = MethodChannel('petite_aventure/volume');

  final FlutterTts _tts = FlutterTts();
  late final AudioPlayer _voice = AudioPlayer();
  late final AudioPlayer _effects = AudioPlayer();

  @override
  Future<bool> initialize() async {
    try {
      if (await _tts.isLanguageAvailable(_language) != true) return false;
      await _tts.setLanguage(_language);
      await _tts.setSpeechRate(_rate);
      await _tts.awaitSpeakCompletion(true);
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
  Future<void> playAssets(List<String> assets) => _play(_voice, assets);

  @override
  Future<void> playEffect(String asset) => _play(_effects, [asset]);

  Future<void> _play(AudioPlayer player, List<String> assets) async {
    try {
      await player.stop();
      await player.setAudioSources([
        for (final asset in assets) AudioSource.asset(asset),
      ]);
      await player.play();
    } catch (error) {
      debugPrint('Son illisible, $assets : $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
      await _voice.stop();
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
