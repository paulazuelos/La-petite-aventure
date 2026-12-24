import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/data/map/progress_repository.dart';
import 'package:la_petite_aventure/data/session/play_repository.dart';
import 'package:la_petite_aventure/domain/content/game_node.dart';
import 'package:la_petite_aventure/domain/map/node_progress.dart';
import 'package:la_petite_aventure/domain/map/reward.dart';
import 'package:la_petite_aventure/domain/session/day_log.dart';
import 'package:la_petite_aventure/domain/session/play.dart';
import 'package:la_petite_aventure/ui/router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../test/robot.dart';
import '../test/support.dart';

/// Génère les captures de `docs/images`, sans téléphone ni émulateur :
///
///     flutter test --update-goldens tool/screenshots_test.dart
///
/// Même taille que les planches de la charte (390 × 844), pour les comparer.
void main() {
  setUpAll(loadFonts);

  /// Les dessins se décodent hors du temps simulé des tests.
  Future<void> loadDrawings(WidgetTester tester) => tester.runAsync(() async {
    for (final folder in [
      'companions', 'images', 'stickers', 'decors', 'solids', //
    ]) {
      for (final file in Directory('assets/$folder').listSync()) {
        if (!file.path.endsWith('.svg')) continue;
        final loader = SvgAssetLoader(
          'assets/$folder/${file.uri.pathSegments.last}',
        );
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      }
    }
  });

  Future<void> capture(
    String name, {
    required String location,
    String? pin = '1234',
    bool muted = false,
    Future<void> Function(Database database)? prepare,
    Future<void> Function(WidgetTester tester, TestApp test)? act,
  }) async => testWidgets(name, (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    // Les tests remplacent les ombres par des contours noirs.
    debugDisableShadows = false;
    await loadDrawings(tester);

    final test = await buildTestApp(
      pin: pin,
      children: [lina, tom],
      initialLocation: location,
      speech: FakeSpeech(muted: muted),
      prepare: prepare,
    );
    await tester.pumpWidget(test.app);
    await tester.pumpAndSettle();
    if (location.startsWith(Routes.parents)) {
      for (final digit in ['1', '2', '3', '4']) {
        await tester.tap(find.text(digit));
        await tester.pumpAndSettle();
      }
    }
    await act?.call(tester, test);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/images/$name.png'),
    );
    debugDisableShadows = true;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  });

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  capture('01_bienvenue', location: Routes.welcome, pin: null);
  capture(
    '02_creer_code',
    location: Routes.createPin,
    pin: null,
    act: (tester, _) async {
      await tap(tester, '1');
      await tap(tester, '2');
    },
  );
  capture('03_profils', location: Routes.profiles, prepare: _weeks);
  capture('04_son_coupe', location: Routes.profiles, muted: true);
  capture(
    '05_compagnon',
    location: Routes.companion(1),
    act: (tester, _) => tap(tester, 'Filou'),
  );
  capture('06_carte', location: Routes.map(1), prepare: _weeks);
  capture('06b_carte_maternelle', location: Routes.map(2));
  capture(
    '07_archipel',
    location: Routes.archipelago(1, 'Nombres'),
    prepare: _weeks,
  );
  capture(
    '08_noeud',
    location: Routes.archipelago(1, 'Nombres'),
    prepare: _weeks,
    act: (tester, _) async {
      final node = _own.firstWhere((n) => n.archipelago.code == 'Nombres');
      final badge = find
          .bySemanticsLabel(RegExp(RegExp.escape(node.game)))
          .first;
      await tester.ensureVisible(badge);
      await tester.pumpAndSettle();
      await tester.tap(badge);
      await tester.pumpAndSettle();
    },
  );
  capture('09_explication', location: Routes.explanation(1, 'NUM-CP-2'));
  capture(
    '09b_ensemble',
    location: Routes.explanation(1, 'NUM-CP-2'),
    act: (tester, _) async {
      await tester.tap(find.textContaining('ensemble').first);
      await tester.pumpAndSettle();
    },
  );
  capture(
    '10_aide',
    location: Routes.exercise(1, 'NUM-CP-2', level: 1),
    act: (tester, _) async {
      await tester.tap(find.byTooltip('Aide').first);
      await tester.pumpAndSettle();
    },
  );
  capture(
    '11_bravo',
    location: Routes.exercise(1, 'NUM-CP-2', level: 2),
    prepare: _weeks,
    act: (tester, test) async {
      final controller = test.states.adventure.active!.controller;
      while (!controller.finished) {
        await Robot(tester).solve(controller.current);
        await tester.pump(const Duration(seconds: 3));
      }
      await tester.pumpAndSettle();
    },
  );
  capture(
    '12_coucher',
    location: Routes.map(1),
    prepare: (db) =>
        ProgressRepository(db)
            .saveDay(1, const DayLog(day: '2026-12-24', seconds: 15 * 60)),
  );
  capture('13_album', location: Routes.album(1), prepare: _weeks);
  capture('14_carnet', location: Routes.notebook(1), prepare: _weeks);
  capture(
    '15_code_parent',
    location: Routes.profiles,
    act: (tester, _) async {
      await tap(tester, 'Espace parents');
      await tap(tester, '1');
    },
  );
  capture('16_suivi', location: Routes.parents, prepare: _weeks);
  capture(
    '17_notions',
    location: Routes.skills,
    prepare: _weeks,
    act: (tester, _) => tap(tester, 'Nombres'),
  );
  capture('18_reglages', location: Routes.settings);
  capture('19_enfant', location: Routes.newChild);

  // Une question de chaque interaction, puis la même après deux erreurs.
  for (final (code, level) in const [
    ('ACC-CE1-1', 1), ('ACC-CP-1', 1), ('SON-GS-1', 1), ('VOC-PS-1', 1), //
    ('CAL-CE1-1', 1), ('PRB-CE1-1', 1), ('NUM-CE1-2', 1), ('VOC-CP-1', 1),
    ('COM-CE2-1', 1), ('GRA-CP-1', 1), ('COM-MS-1', 1), ('DON-CP-1', 1),
    ('PRB-GS-2', 2), ('GEO-GS-2', 1), ('GEO-PS-1', 1), ('EUR-CP-1', 1),
    ('NUM-CP-3', 1), ('GEO-CE1-2', 1), ('GEO-CE2-2', 1), ('GEO-CP-2', 1),
    ('GES-PS-1', 1), ('GES-CP-1', 1), ('MOT-CP-1', 1), ('NUM-GS-1', 1),
    ('OPE-CE2-1', 1), ('OPE-CM1-2', 1), ('SON-MS-1', 1), ('TEM-CE1-1', 1),
  ]) {
    capture(
      'jeu_${code}_$level',
      location: Routes.exercise(1, code, level: level),
    );
  }
}

final List<GameNode> _own = [
  for (final node in testCatalogue.nodes)
    if (node.grade == lina.grade) node,
];

/// Deux semaines de jeu inventées.
Future<void> _weeks(Database database) async {
  final progress = ProgressRepository(database);
  final plays = PlayRepository(database);
  final minutes = [12, 15, 0, 9, 14, 15, 3, 11, 0, 15, 6];
  for (final (i, value) in minutes.indexed) {
    if (value == 0) continue;
    final day = testNow.subtract(Duration(days: minutes.length - 1 - i));
    await progress.saveDay(
      1,
      DayLog(day: '$day'.substring(0, 10), seconds: value * 60),
    );
  }
  // Une part des nœuds de la classe est validée ou commencée.
  for (final (i, node) in _own.indexed) {
    final stars = const [3, 2, 1, 0, 0, 2, 1][i % 7];
    if (stars == 0) continue;
    await progress.saveProgress(
      1,
      node.code,
      NodeProgress(
        level: (stars + 1).clamp(1, 3),
        stars: stars,
        successes: 1,
        nextReview: stars < 2 ? null : (i.isEven ? '2026-12-24' : '2027-01-04'),
        explainedAt: testNow.subtract(Duration(days: i % 12)),
      ),
    );
    final play = Play(
      id: 'p$i',
      childId: 1,
      node: node.code,
      level: stars,
      startedAt: testNow.subtract(Duration(days: i % 4, minutes: 5 * i)),
    );
    await plays.start(play);
    await plays.finish(
      play.id,
      duration: const Duration(seconds: 100),
      score: 3 + i % 3,
      helpOpened: false,
    );
  }
  for (final code in stickers.take(7)) {
    await progress.addReward(
      1,
      Reward(kind: .sticker, code: code, day: '2026-12-20'),
    );
  }
  for (final (i, code) in freeDecors.take(3).indexed) {
    await progress.addReward(
      1,
      Reward(kind: .decor, code: code, day: '2026-12-20'),
    );
    if (i > 1) continue;
    await progress.placeReward(8 + i, (.25 + i * .3, .45));
  }
}
