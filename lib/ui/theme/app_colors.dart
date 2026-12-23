import 'package:material_ui/material_ui.dart';

import '../../domain/content/archipelago.dart';

/// Couleurs de la charte graphique (planche « Main »).
abstract final class AppColors {
  static const sea = Color(0xFFBFE6FF);

  /// Fond des écrans réservés aux parents.
  static const paleSea = Color(0xFFEAF6FF);
  static const sand = Color(0xFFFFE7B0);
  static const ink = Color(0xFF1B2A41);
  static const star = Color(0xFFFFC53D);

  /// Textes secondaires.
  static const softGrey = Color(0xFF4A5B75);
  static const night = Color(0xFF12213A);
  static const nightText = Color(0xFFF1F6FF);

  /// Tranche des boutons blancs.
  static const whiteEdge = Color(0xFF93C6E6);

  /// Action principale en dehors d'un archipel.
  static const action = Color(0xFF14785A);

  static Color archipelago(Archipelago archipelago) => switch (archipelago) {
    Archipelago.reading => const Color(0xFF7A3FC4),
    Archipelago.writing => const Color(0xFFC2337F),
    Archipelago.language => const Color(0xFFA9500F),
    Archipelago.numbers => const Color(0xFF1F6FD1),
    Archipelago.calculation => const Color(0xFFC23B22),
    Archipelago.shapes => const Color(0xFF14785A),
  };

  /// Tranche d'un bouton de couleur : la même teinte, plus sombre.
  static Color edgeOf(Color color) =>
      color == Colors.white ? whiteEdge : Color.lerp(color, Colors.black, .28)!;
}
