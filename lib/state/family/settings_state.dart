import 'package:flutter/foundation.dart';

import '../../data/family/family_repository.dart';

/// Réglages communs à toute la famille (EF-25). [key] ne change jamais : il est
/// enregistré dans la base.
enum FamilySetting {
  readAloud('voix', true),
  effects('bruitages', true),
  animations('animations', true),
  contrast('contraste', false),
  spacing('lettres_espacees', false),

  /// Relecture : tous les nœuds sont ouverts, et chaque exercice a un bouton
  /// « Signaler » (EF-31).
  review('relecture', false);

  const FamilySetting(this.key, this.byDefault);
  final String key;
  final bool byDefault;
}

class SettingsState extends ChangeNotifier {
  SettingsState(this._repository);

  final FamilyRepository _repository;
  final _values = <FamilySetting, bool>{};

  bool operator [](FamilySetting setting) =>
      _values[setting] ?? setting.byDefault;

  Future<void> load() async {
    _values.clear();
    for (final setting in FamilySetting.values) {
      final value = await _repository.readSetting('reglage_${setting.key}');
      if (value != null) _values[setting] = value == '1';
    }
    notifyListeners();
  }

  Future<void> set(FamilySetting setting, {required bool value}) async {
    _values[setting] = value;
    notifyListeners();
    await _repository.writeSetting('reglage_${setting.key}', value ? '1' : '0');
  }
}
