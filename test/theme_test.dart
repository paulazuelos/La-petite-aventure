import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/content/archipelago.dart';
import 'package:la_petite_aventure/ui/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + .05) / (dark + .05);
}

void main() {
  test('le texte blanc reste lisible sur chaque archipel', () {
    for (final archipelago in Archipelago.values) {
      expect(
        _contrast(Colors.white, AppColors.archipelago(archipelago)),
        greaterThanOrEqualTo(4.5),
        reason: archipelago.code,
      );
    }
  });

  test('les textes restent lisibles sur les fonds de la charte', () {
    for (final background in [
      AppColors.sea,
      AppColors.paleSea,
      AppColors.sand,
      Colors.white,
    ]) {
      for (final text in [AppColors.ink, AppColors.softGrey]) {
        expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
      }
    }
    expect(
      _contrast(AppColors.nightText, AppColors.night),
      greaterThanOrEqualTo(4.5),
    );
  });
}
