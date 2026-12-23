import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

extension TextsOfContext on BuildContext {
  /// Textes affichés, écrits dans `lib/l10n/app_fr.arb`.
  AppLocalizations get texts => AppLocalizations.of(this);
}
