import 'package:material_ui/material_ui.dart';

import '../../state/session/sound_state.dart';
import '../theme/app_theme.dart';

/// Ce que l'écran d'exercice donne à une interaction.
///
/// Un jeu ne connaît ni le score ni la série : il affiche une question, la
/// contrôle et prévient par [submit].
class GameHost {
  const GameHost({
    required this.submit,
    required this.speak,
    required this.effect,
    this.errors = 0,
    this.solved = false,
    this.kindergarten = false,
    this.readAloud = false,
    this.color = const Color(0xFF1F6FD1),
    this.animate = true,
    this.capitals = false,
  });

  /// Réponse de l'enfant. [given] est ce que lira le parent dans le suivi.
  final void Function({required bool correct, required String given}) submit;
  final Future<void> Function(String line) speak;
  final void Function(SoundEffect effect) effect;

  /// 0 au départ, 1 après une erreur, 2 quand la bonne réponse est montrée.
  final int errors;

  /// La question est réussie : plus rien ne réagit.
  final bool solved;
  final bool kindergarten;

  /// Les choix écrits se lisent à voix haute : l'enfant ne lit pas encore.
  final bool readAloud;

  /// Couleur de l'archipel.
  final Color color;
  final bool animate;
  final bool capitals;

  bool get reveal => errors >= 2;
  double get touch =>
      kindergarten ? TouchSize.kindergarten : TouchSize.standard;
  Duration get motion =>
      animate ? const Duration(milliseconds: 250) : Duration.zero;
}

/// Couleurs communes aux interactions : juste, choisi, à compléter.
abstract final class GameColors {
  static const right = Color(0xFF14785A);
  static const rightFill = Color(0xFFD6EFE4);
  static const chosen = Color(0xFF1F6FD1);
  static const chosenFill = Color(0xFFD3E4F8);
  static const tile = Color(0xFFEDF3FA);
  static const slot = Color(0xFF8193AD);
}
