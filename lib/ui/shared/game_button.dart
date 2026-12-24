import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Bouton de la charte : coins ronds et tranche plus sombre dessous.
class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.action,
    this.height = 64,
    this.radius = 20,
    this.labelStyle,
  });

  /// Variante blanche, pour les actions secondaires.
  const GameButton.white({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 64,
    this.radius = 20,
    this.labelStyle,
  }) : color = Colors.white;

  static const _edge = 5.0;
  static const _disabled = Color(0xFFDDE6F0);
  static const _disabledEdge = Color(0xFFB9C8D8);

  final String label;

  /// Remplace le texte à l'écran ; [label] reste lu par le lecteur d'écran.
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;

  /// Hauteur minimale : le bouton grandit si le texte est agrandi.
  final double height;
  final double radius;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final enabled = onPressed != null;
    return Padding(
      // La tranche dépasse sous le bouton : elle ne doit rien recouvrir.
      padding: const EdgeInsets.only(bottom: _edge),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: [
            BoxShadow(
              color: enabled ? AppColors.edgeOf(color) : _disabledEdge,
              offset: const Offset(0, _edge),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            // Texte foncé sur le blanc et le jaune, pour rester lisible.
            foregroundColor: color.computeLuminance() > .5
                ? AppColors.ink
                : Colors.white,
            disabledBackgroundColor: _disabled,
            disabledForegroundColor: AppColors.softGrey,
            minimumSize: Size(64, height),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(borderRadius: shape),
            textStyle: labelStyle ?? Theme.of(context).textTheme.labelLarge,
          ),
          child: icon == null
              ? Text(label, textAlign: TextAlign.center)
              : Icon(icon, size: 28, semanticLabel: label),
        ),
      ),
    );
  }
}
