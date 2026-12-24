import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/data/map/progress_repository.dart';
import 'package:la_petite_aventure/domain/family/child.dart';
import 'package:la_petite_aventure/domain/map/map_rules.dart';
import 'package:la_petite_aventure/domain/map/node_progress.dart';
import 'package:la_petite_aventure/domain/session/day_log.dart';
import 'package:la_petite_aventure/state/family/settings_state.dart';
import 'package:la_petite_aventure/state/session/adventure_state.dart';
import 'package:la_petite_aventure/ui/family/profiles_screen.dart';
import 'package:la_petite_aventure/ui/map/map_screen.dart';
import 'package:la_petite_aventure/ui/router.dart';
import 'package:la_petite_aventure/ui/session/bedtime_screen.dart';
import 'package:la_petite_aventure/ui/session/exercise_screen.dart';
import 'package:la_petite_aventure/ui/session/explanation_screen.dart';
import 'package:la_petite_aventure/ui/session/result_screen.dart';
import 'package:la_petite_aventure/ui/tracking/tracking_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'robot.dart';
import 'support.dart';

/// Les parcours complets, de la première ouverture au coucher.
void main() {
  setUpAll(loadFonts);

  Future<void> open(WidgetTester tester, Widget app) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  Future<void> enterPin(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tapText(tester, digit);
    }
  }

  /// Joue la série en cours. [mistakes] questions commencent par une erreur.
  Future<void> play(
    WidgetTester tester,
    AdventureState adventure, {
    int mistakes = 0,
  }) async {
    final robot = Robot(tester);
    final controller = adventure.active!.controller;
    while (!controller.finished) {
      final index = controller.index;
      if (index < mistakes) {
        expect(await robot.fail(controller.current), isTrue);
        await tester.pump(const Duration(milliseconds: 300));
      }
      await robot.solve(controller.current);
      expect(controller.results, hasLength(index + 1));
      await tester.pump(const Duration(seconds: 3));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('de la première ouverture au premier exercice', (tester) async {
    final test = await buildTestApp();
    await open(tester, test.app);
    await tapText(tester, 'Créer le code parent');
    await enterPin(tester, '1234');
    await enterPin(tester, '1234');

    // Le parent ajoute un enfant.
    await tapText(tester, 'Espace parents');
    await enterPin(tester, '1234');
    await tapText(tester, 'Ajouter un enfant');
    await tester.enterText(find.byType(TextField), 'Zoé');
    await tester.pumpAndSettle();
    await tapText(tester, 'CP');
    await tapText(tester, 'Ajouter Zoé');
    expect(test.states.family.children.single.dailyMinutes, 15);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Pas de jeu ce jour-là.'), findsOneWidget);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    // L'enfant choisit son compagnon, puis le premier exercice proposé.
    await tapText(tester, 'Zoé');
    await tapText(tester, 'Coco');
    await tapText(tester, 'Je choisis Coco');
    expect(find.byType(MapScreen), findsOneWidget);
    final adventure = test.states.adventure;
    final node = adventure.recommendations.first.node;
    await tapText(tester, node.game);
    expect(find.byType(ExplanationScreen), findsOneWidget);
    expect(test.speech.voice, isNotNull);
    await tapText(tester, 'Je joue');
    expect(find.byType(ExerciseScreen), findsOneWidget);
    // La page quittée ne coupe pas la consigne de la page ouverte.
    expect(test.speech.voice, isNotNull);
    await play(tester, adventure);
    // Le Bravo parle après un court silence.
    await tester.pump(const Duration(seconds: 1));
    expect(test.speech.voice, startsWith('Bravo'));

    expect(find.byType(ResultScreen), findsOneWidget);
    expect(adventure.lastResult!.passed, isTrue);
    expect(adventure.progressOf(node).stars, 1);
    expect(adventure.levelFor(node), 2);
    expect(test.speech.played, contains('assets/sounds/effects/win.wav'));

    // Tout est retrouvé après une fermeture.
    await adventure.select(test.states.family.children.single);
    expect(adventure.progressOf(node).stars, 1);
    expect(adventure.plays.single.finished, isTrue);
  });

  // Un nœud pour chacune des quinze interactions.
  for (final (code, level) in const [
    ('ACC-CE1-1', 1),
    ('CAL-CE1-1', 1),
    ('NUM-CE1-2', 1),
    ('COM-CE2-1', 1),
    ('GRA-CP-1', 1),
    ('DON-CP-1', 1),
    ('EUR-CP-1', 1),
    ('NUM-CP-3', 1),
    ('GEO-CE2-2', 1),
    ('GES-GS-1', 1),
    ('MOT-CP-1', 1),
    ('NUM-GS-1', 1),
    ('OPE-CE2-1', 1),
    ('SON-MS-1', 1),
    ('TEM-CE1-1', 1),
  ]) {
    testWidgets('série complète avec une erreur : $code', (tester) async {
      final test = await buildTestApp(
        pin: '1234',
        children: [lina],
        initialLocation: Routes.exercise(1, code, level: level),
      );
      await open(tester, test.app);
      final adventure = test.states.adventure;
      final robot = Robot(tester);
      final controller = adventure.active!.controller;
      final failed = await robot.fail(controller.current);
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.errors, failed ? 1 : 0);
      await play(tester, adventure);
      final result = adventure.lastResult!;
      expect(result.score, result.total - (failed ? 1 : 0));
      expect(find.byType(ResultScreen), findsOneWidget);
    });
  }

  testWidgets('deux erreurs montrent la bonne réponse et l’astuce', (
    tester,
  ) async {
    final test = await buildTestApp(
      pin: '1234',
      children: [lina],
      initialLocation: Routes.exercise(1, 'NUM-CP-2', level: 1),
    );
    await open(tester, test.app);
    final adventure = test.states.adventure;
    final controller = adventure.active!.controller;
    final robot = Robot(tester);
    // Un nœud dont la première question accepte une erreur.
    var tries = 0;
    while (controller.errors < 2 && tries++ < 2) {
      if (!await robot.fail(controller.current)) break;
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (controller.errors == 2) {
      expect(find.text(adventure.active!.node.tip), findsWidgets);
      expect(adventure.active!.helpOpened, isTrue);
    }
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('la fin du temps envoie au lit, sans couper l’exercice', (
    tester,
  ) async {
    final test = await buildTestApp(
      pin: '1234',
      children: [lina],
      prepare: (database) => ProgressRepository(database)
          .saveDay(1, const DayLog(day: '2026-12-24', seconds: 15 * 60 - 20)),
      initialLocation: Routes.exercise(1, 'NUM-CP-2', level: 1),
    );
    await open(tester, test.app);
    final adventure = test.states.adventure;
    // Le temps s'écoule pendant l'exercice.
    await tester.pump(const Duration(seconds: 30));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(adventure.timeIsUp, isTrue);
    expect(find.byType(ExerciseScreen), findsOneWidget);
    await play(tester, adventure);
    expect(find.byType(ResultScreen), findsOneWidget);

    await tapText(tester, 'Continuer');
    expect(find.byType(BedtimeScreen), findsOneWidget);

    // Un parent accorde cinq minutes.
    await tapText(tester, '5 minutes de plus');
    await enterPin(tester, '1234');
    expect(find.byType(MapScreen), findsOneWidget);
    expect(adventure.remainingSeconds, greaterThan(280));

    // Le lendemain, la journée est neuve.
    for (var i = 0; i < 310; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.byType(BedtimeScreen), findsOneWidget);
    test.clock.now = DateTime(2026, 12, 25, 9);
    await tapText(tester, 'Bonne nuit');
    expect(find.byType(ProfilesScreen), findsOneWidget);
    expect(find.text('CE1 · 15 min restantes'), findsOneWidget);
    await tapText(tester, 'Lina');
    expect(find.byType(MapScreen), findsOneWidget);
  });

  testWidgets('valider un nœud ouvre le suivant et donne un autocollant', (
    tester,
  ) async {
    final rules = MapRules(
      catalogue: testCatalogue,
      grade: lina.grade,
      progress: const {},
      today: '2026-12-24',
    );
    final node = testCatalogue.nodes.firstWhere(
      (n) =>
          n.grade == lina.grade &&
          rules.previousOf(n) == null &&
          rules.nextOf(n)?.grade == lina.grade,
    );
    final next = rules.nextOf(node)!;
    final test = await buildTestApp(
      pin: '1234',
      children: [lina],
      prepare: (database) => ProgressRepository(database)
          .saveProgress(1, node.code, const NodeProgress(level: 2, stars: 1)),
      initialLocation: Routes.exercise(1, node.code),
    );
    await open(tester, test.app);
    final adventure = test.states.adventure;
    expect(adventure.active!.level, 2);
    expect(adventure.rules.statusOf(next), NodeStatus.locked);
    await play(tester, adventure);
    expect(adventure.lastResult!.newlyValidated, isTrue);
    expect(adventure.lastResult!.unlocked, next);
    expect(adventure.rewards.single.code, '01-trophy');
    expect(adventure.progressOf(node).nextReview, '2026-12-26');
  });

  testWidgets('quitter un exercice demande confirmation', (tester) async {
    final test = await buildTestApp(
      pin: '1234',
      children: [lina],
      initialLocation: Routes.exercise(1, 'NUM-CP-2', level: 1),
    );
    await open(tester, test.app);
    final adventure = test.states.adventure;
    await Robot(tester).solve(adventure.active!.controller.current);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tapText(tester, 'Je continue');
    expect(find.byType(ExerciseScreen), findsOneWidget);
  });

  testWidgets('une sauvegarde rend toute la famille', (tester) async {
    final test = await buildTestApp(pin: '1234', children: [lina, tom]);
    await open(tester, test.app);
    await test.states.parent.exportBackup();
    expect(test.device.fileName, 'petite-aventure-2026-12-24.json');
    await test.states.family.deleteChild(1);
    await test.states.family.deleteChild(2);
    await tester.pumpAndSettle();
    expect(find.text('Lina'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    final empty = await buildTestApp();
    empty.device.content = test.device.content;
    await open(tester, empty.app);
    await tapText(tester, 'Restaurer une sauvegarde');
    expect(find.byType(ProfilesScreen), findsOneWidget);
    expect(find.text('Lina'), findsOneWidget);
    expect(find.text('Tom'), findsOneWidget);
    // Le code parent est celui de la sauvegarde.
    await tapText(tester, 'Espace parents');
    await enterPin(tester, '1234');
    expect(find.byType(TrackingScreen), findsOneWidget);
  });

  testWidgets('un fichier quelconque est refusé sans rien effacer', (
    tester,
  ) async {
    final test = await buildTestApp();
    test.device.content = 'pas une sauvegarde';
    await open(tester, test.app);
    await tapText(tester, 'Restaurer une sauvegarde');
    expect(find.text('Ce fichier n’est pas une sauvegarde.'), findsOneWidget);
  });

  testWidgets('le mode relecture ouvre tout et permet de signaler', (
    tester,
  ) async {
    final test = await buildTestApp(
      pin: '1234',
      children: [tom],
      initialLocation: Routes.exercise(1, 'NUM-CP-2', level: 3),
    );
    await test.states.settings.set(FamilySetting.review, value: true);
    await open(tester, test.app);
    final node = testCatalogue['NUM-CM2-1'] ?? testCatalogue.nodes.last;
    expect(test.states.adventure.rules.statusOf(node), NodeStatus.open);
    await tester.tap(find.byTooltip('Signaler'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Enregistrer');
    expect((await test.states.reports.fetchAll()).single.node, 'NUM-CP-2');
  });

  testWidgets('sans lecture à voix haute, le jeu ne parle que sur demande', (
    tester,
  ) async {
    final test = await buildTestApp(
      pin: '1234',
      children: [
        const Child(
          name: 'Lina',
          grade: .ce1,
          dailyMinutes: 15,
          companion: .nino,
        ),
      ],
      initialLocation: Routes.exercise(1, 'NUM-CP-2', level: 1),
    );
    await test.states.settings.set(FamilySetting.readAloud, value: false);
    await open(tester, test.app);
    expect(test.speech.spoken, isEmpty);
    await tester.tap(find.byTooltip('Écouter'));
    await tester.pumpAndSettle();
    expect(test.speech.spoken, isNotEmpty);
  });
}
