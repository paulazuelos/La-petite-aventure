import 'package:flutter/foundation.dart';

import '../../data/family/family_repository.dart';
import '../../domain/family/child.dart';
import '../../services/family/pin_service.dart';

/// Enfants de la famille et accès à l'espace parents.
class FamilyState extends ChangeNotifier {
  FamilyState({required this._repository, required this._pin});

  final FamilyRepository _repository;
  final PinService _pin;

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

  /// Déverrouille l'espace parents si [pin] est le bon code.
  Future<bool> unlock(String pin) async {
    if (!await _pin.verify(pin)) return false;
    parentUnlocked = true;
    notifyListeners();
    return true;
  }

  void lock() {
    if (!parentUnlocked) return;
    parentUnlocked = false;
    notifyListeners();
  }

  Future<Child> saveChild(Child child) async {
    final saved = await _repository.saveChild(child);
    children = await _repository.fetchChildren();
    notifyListeners();
    return saved;
  }

  Child? childById(int? id) =>
      children.where((child) => child.id == id).firstOrNull;
}
