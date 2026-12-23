import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../data/family/family_repository.dart';

/// Code parent à 4 chiffres, stocké sous forme d'empreinte salée.
///
/// C'est une barrière pour un enfant, pas une protection de données
/// sensibles : 4 chiffres restent devinables par essais successifs.
class PinService {
  PinService(this._repository);

  static const length = 4;
  static const _key = 'parent_pin';

  final FamilyRepository _repository;

  Future<bool> isDefined() async => await _repository.readSetting(_key) != null;

  Future<void> define(String pin) {
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    return _repository.writeSetting(_key, '$salt:${_hash(salt, pin)}');
  }

  Future<bool> verify(String pin) async {
    final stored = await _repository.readSetting(_key);
    if (stored == null) return false;
    final [salt, hash] = stored.split(':');
    return _hash(salt, pin) == hash;
  }

  static String _hash(String salt, String pin) =>
      sha256.convert(utf8.encode('$salt$pin')).toString();
}
