import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Fichiers choisis par le parent, et verrouillage du téléphone. Abstrait pour
/// être remplacé par un double en test.
abstract class DeviceService {
  /// Enregistre [content] dans un fichier choisi par le parent. Faux s'il
  /// annule.
  Future<bool> saveFile(String name, String content);

  /// Contenu d'un fichier choisi par le parent, ou `null` s'il annule.
  Future<String?> openFile();

  /// Demande le verrouillage du téléphone : `null` s'il n'en a pas.
  Future<bool?> confirmOwner(String title);
}

/// Implémenté dans `MainActivity.kt` avec les écrans du système : aucune
/// permission n'est demandée. Sur iPhone, ces fonctions ne sont pas écrites.
class PlatformDeviceService implements DeviceService {
  static const _channel = MethodChannel('petite_aventure/device');

  @override
  Future<bool> saveFile(String name, String content) async =>
      await _channel.invokeMethod<bool>('saveFile', {
        'name': name,
        'content': content,
      }) ??
      false;

  @override
  Future<String?> openFile() => _channel.invokeMethod<String>('openFile');

  @override
  Future<bool?> confirmOwner(String title) async {
    try {
      return await _channel.invokeMethod<bool>('confirmOwner', {
        'title': title,
      });
    } on MissingPluginException {
      debugPrint('Verrouillage du téléphone indisponible.');
      return null;
    }
  }
}
