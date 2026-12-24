import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tailles des zones à toucher (ENF-05).
abstract final class TouchSize {
  static const standard = 56.0;
  static const kindergarten = 72.0;
}

/// Lettres, mots et textes que l'enfant doit lire : Andika distingue bien
/// a, b, d, p et q. Jamais en dessous de 24.
const readingStyle = TextStyle(
  fontFamily: 'Andika',
  fontSize: 24,
  height: 1.3,
  color: AppColors.ink,
);

/// Thème de la charte : Fredoka, titres en 32, boutons en 22, textes en 18.
/// [contrast] et [spacing] sont des réglages de la famille (EF-25).
ThemeData buildTheme({bool contrast = false, bool spacing = false}) {
  final text = TextStyle(
    fontFamily: 'Fredoka',
    color: AppColors.ink,
    fontWeight: FontWeight.w500,
    height: 1.35,
    // Les autres styles en héritent, y compris les textes à lire.
    letterSpacing: spacing ? 1.4 : null,
  );
  final title = text.copyWith(fontWeight: FontWeight.w600, height: 1.15);
  final textTheme = TextTheme(
    headlineLarge: title.copyWith(fontSize: 38),
    headlineMedium: title.copyWith(fontSize: 32),
    headlineSmall: title.copyWith(fontSize: 28),
    titleLarge: title.copyWith(fontSize: 22),
    titleMedium: title.copyWith(fontSize: 20),
    bodyLarge: text.copyWith(fontSize: 18),
    bodyMedium: text.copyWith(fontSize: 18),
    bodySmall: text.copyWith(
      fontSize: 17,
      color: contrast ? AppColors.ink : AppColors.softGrey,
    ),
    labelLarge: title.copyWith(fontSize: 22),
  );
  return ThemeData(
    fontFamily: 'Fredoka',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.action,
      primary: AppColors.action,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.ink,
    ),
    scaffoldBackgroundColor: AppColors.sea,
    textTheme: textTheme,
  );
}
