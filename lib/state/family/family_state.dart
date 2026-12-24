import 'package:flutter/foundation.dart';

import '../../data/family/family_repository.dart';
import '../../domain/family/child.dart';
import '../../services/family/pin_service.dart';

/// Enfants de la famille et accès à l'espace parents.
class FamilyState extends ChangeNotifier {
  FamilyState({
    required this._repository,
    required this._pin,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Après ce nombre d'erreurs, le code est bloqué un moment.
  static const _maxFailures = 5;
  static const blockDuration = Duration(seconds: 30);

  final FamilyRepository _repository;
  final PinService _pin;
  final DateTime Function() _clock;
  int _failures = 0;
  bool _systemScreen = false;
  DateTime? _blockedUntil;

  List<Child> children = const [];
  bool pinDefined = false;

  /// Vrai après la saisie du code, jusqu'à la sortie de l'espace parents ou de
  /// l'application.
  bool parentUnlocked = false;

  Future<void> load() async {
    pinDefined = await _pin.isDefined();
    children = await _repository.fetchChildren();
    notifyListeners();
  }

  /// Enregistre le code. L'espace parents reste verrouillé : l'écran suivant
  /// est celui des enfants.
  Future<void> definePin(String pin) async {
    await _pin.define(pin);
    pinDefined = true;
    notifyListeners();
  }

  /// Vrai pendant l'attente qui suit plusieurs codes faux.
  bool get pinBlocked =>
      _blockedUntil != null && _clock().isBefore(_blockedUntil!);

  /// Vérifie le code sans ouvrir l'espace parents.
  Future<bool> checkPin(String pin) async {
    if (pinBlocked) return false;
    if (await _pin.verify(pin)) {
      _failures = 0;
      return true;
    }
    if (++_failures >= _maxFailures) {
      _failures = 0;
      _blockedUntil = _clock().add(blockDuration);
    }
    return false;
  }

  /// Déverrouille l'espace parents si [pin] est le bon code.
  Future<bool> unlock(String pin) async {
    if (!await checkPin(pin)) return false;
    parentUnlocked = true;
    notifyListeners();
    return true;
  }

  /// Le propriétaire du téléphone est reconnu : il peut choisir un nouveau
  /// code.
  Future<void> resetPin(String pin) async {
    await _pin.define(pin);
    _failures = 0;
    _blockedUntil = null;
    parentUnlocked = true;
    notifyListeners();
  }

  /// Un écran du système, comme le choix d'un fichier, passe devant
  /// l'application : l'espace parents ne se referme pas pendant ce temps.
  Future<T> withoutLock<T>(Future<T> Function() action) async {
    _systemScreen = true;
    try {
      return await action();
    } finally {
      _systemScreen = false;
    }
  }

  void lock() {
    if (!parentUnlocked || _systemScreen) return;
    parentUnlocked = false;
    notifyListeners();
  }

  Future<Child> saveChild(Child child) async {
    final saved = await _repository.saveChild(child);
    children = await _repository.fetchChildren();
    notifyListeners();
    return saved;
  }

  Future<void> deleteChild(int id) async {
    await _repository.deleteChild(id);
    children = await _repository.fetchChildren();
    notifyListeners();
  }

  Child? childById(int? id) =>
      children.where((child) => child.id == id).firstOrNull;
}
