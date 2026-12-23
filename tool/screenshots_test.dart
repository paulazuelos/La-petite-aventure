import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/family/companion.dart';
import 'package:la_petite_aventure/ui/router.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart';

/// Génère les captures de `docs/images`, sans téléphone ni émulateur :
///
///     flutter test --update-goldens tool/screenshots_test.dart
///
/// Même taille que les planches de la charte (390 × 844), pour les comparer.
void main() {
  setUpAll(() async {
    // Par défaut, les tests dessinent des rectangles à la place du texte.
    Future<void> load(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }

    await load('Fredoka', ['assets/fonts/Fredoka-variable.ttf']);
    await load('Andika', [
      'assets/fonts/Andika-Regular.ttf',
      'assets/fonts/Andika-Bold.ttf',
    ]);
    await load('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
          'material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  /// Les dessins se décodent hors du temps simulé des tests.
  Future<void> loadCompanions(WidgetTester tester) => tester.runAsync(() async {
    for (final companion in Companion.values) {
      for (final mood in CompanionMood.values) {
        final loader = SvgAssetLoader(
          'assets/companions/${companion.name}-${mood.fileCode}.svg',
        );
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      }
    }
  });

  for (final (name, pin, location, digits, muted) in [
    ('01_bienvenue', null, Routes.welcome, '', false),
    ('02_creer_code', null, Routes.createPin, '12', false),
    ('03_profils', '1234', Routes.profiles, '', false),
    ('04_son_coupe', '1234', Routes.profiles, '', true),
    ('05_code_parent', '1234', Routes.parents, '12', false),
    ('06_espace_parents', '1234', Routes.parents, '1234', false),
    ('07_ecran_a_venir', '1234', Routes.map(1), '', false),
  ]) {
    testWidgets(name, (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      // Les tests remplacent les ombres par des contours noirs.
      debugDisableShadows = false;
      await loadCompanions(tester);

      final test = await buildTestApp(
        pin: pin,
        children: [lina, tom],
        initialLocation: location,
        speech: FakeSpeech(muted: muted),
      );
      await tester.pumpWidget(test.app);
      await tester.pumpAndSettle();
      for (final digit in digits.split('').where((d) => d.isNotEmpty)) {
        await tester.tap(find.text(digit));
        await tester.pumpAndSettle();
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../docs/images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }
}
