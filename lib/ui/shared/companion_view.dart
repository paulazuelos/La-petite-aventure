import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/family/companion.dart';
import 'texts.dart';

/// Dessin d'un compagnon dans une attitude donnée.
class CompanionView extends StatelessWidget {
  const CompanionView({
    super.key,
    required this.companion,
    this.mood = CompanionMood.welcome,
    this.width = 120,
  });

  /// Proportions communes à tous les dessins de `assets/companions/`.
  static const _aspectRatio = 160 / 130;

  final Companion companion;
  final CompanionMood mood;
  final double width;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/companions/${companion.name}-${mood.fileCode}.svg',
    width: width,
    height: width / _aspectRatio,
    semanticsLabel: context.texts.companionLabel(companion.name),
  );
}
