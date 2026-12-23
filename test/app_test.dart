import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/family/child.dart';
import 'package:la_petite_aventure/domain/family/grade.dart';
import 'package:la_petite_aventure/ui/family/pin_pad.dart';
import 'package:la_petite_aventure/ui/family/profiles_screen.dart';
import 'package:la_petite_aventure/ui/family/welcome_screen.dart';
import 'package:la_petite_aventure/ui/router.dart';
import 'package:la_petite_aventure/ui/shared/pending_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Future<void> _enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit));
    await tester.pumpAndSettle();
  }
}

void main() {
  Future<void> open(
    WidgetTester tester,
    Widget app, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  testWidgets('première ouverture : le parent crée son code', (tester) async {
    final test = await buildTestApp();
    await open(tester, test.app);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tester.tap(find.text('Créer le code parent'));
    await tester.pumpAndSettle();
    // Un chiffre effacé ne compte pas.
    await _enterPin(tester, '129');
    await tester.tap(find.bySemanticsLabel('Effacer'));
    await tester.pumpAndSettle();
    await _enterPin(tester, '34');
    await _enterPin(tester, '1243');
    expect(find.textContaining('Les deux codes sont différents'), findsOne);
    expect(test.family.pinDefined, isFalse);

    await _enterPin(tester, '1234');
    await _enterPin(tester, '1234');
    expect(find.byType(ProfilesScreen), findsOneWidget);
  });

  testWidgets('l’espace parents demande le code à chaque entrée', (
    tester,
  ) async {
    final test = await buildTestApp();
    await open(tester, test.app);
    await tester.tap(find.text('Créer le code parent'));
    await tester.pumpAndSettle();
    await _enterPin(tester, '1234');
    await _enterPin(tester, '1234');

    // Même juste après la création du code, l'enfant ne peut pas entrer.
    await tester.tap(find.text('Espace parents'));
    await tester.pumpAndSettle();
    expect(find.byType(PinPad), findsOneWidget);
    await _enterPin(tester, '9999');
    expect(find.text('Ce n’est pas le bon code.'), findsOneWidget);
    await _enterPin(tester, '1234');
    expect(find.byType(PinPad), findsNothing);

    // Changer d'écran dans l'espace parents ne redemande pas le code.
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.byType(PinPad), findsNothing);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(PinPad), findsNothing);

    // En sortir le verrouille.
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilesScreen), findsOneWidget);
    await tester.tap(find.text('Espace parents'));
    await tester.pumpAndSettle();
    expect(find.byType(PinPad), findsOneWidget);
  });

  testWidgets('quitter l’application verrouille l’espace parents', (
    tester,
  ) async {
    final test = await buildTestApp(
      pin: '1234',
      initialLocation: Routes.settings,
    );
    await open(tester, test.app);
    await _enterPin(tester, '1234');
    expect(find.byType(PinPad), findsNothing);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.byType(PinPad), findsOneWidget);
  });

  testWidgets('chaque enfant ouvre sa carte, ou choisit son compagnon', (
    tester,
  ) async {
    final test = await buildTestApp(
      pin: '1234',
      children: [
        lina,
        const Child(name: 'Zoé', grade: Grade.cm1, dailyMinutes: 20),
      ],
    );
    await open(tester, test.app);
    expect(find.text('CE1 · 15 min par jour'), findsOneWidget);
    await tester.tap(find.text('Lina'));
    await tester.pumpAndSettle();
    expect(find.text('La carte'), findsOneWidget);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zoé'));
    await tester.pumpAndSettle();
    expect(find.text('Choisis ton compagnon'), findsOneWidget);
  });

  testWidgets('le son coupé est signalé, puis remis', (tester) async {
    final test = await buildTestApp(pin: '1234');
    await open(tester, test.app);
    expect(find.text('Le son est coupé'), findsNothing);
    test.speech
      ..muted = true
      ..volumeChanged();
    await tester.pumpAndSettle();
    expect(find.text('Le son est coupé'), findsOneWidget);
    await tester.tap(find.text('Remettre le son'));
    await tester.pumpAndSettle();
    expect(find.text('Le son est coupé'), findsNothing);
    expect(test.speech.muted, isFalse);
  });

  group('navigation :', () {
    for (final (location, title) in [
      (Routes.companion(1), 'Choisis ton compagnon'),
      (Routes.map(1), 'La carte'),
      ('/enfant/1', 'La carte'),
      (Routes.archipelago(1, 'Formes et mesures'), 'L’archipel'),
      (Routes.exercise(1, 'NUM-CP-2'), 'L’exercice'),
      (Routes.result(1, 'NUM-CP-2'), 'Bravo !'),
      (Routes.explanation(1, 'NUM-CP-2'), 'L’explication'),
      (Routes.bedtime(1), 'À demain !'),
      (Routes.album(1), 'Mon album'),
      (Routes.notebook(1), 'Mon carnet'),
    ]) {
      testWidgets('$location ouvre « $title »', (tester) async {
        final test = await buildTestApp(
          pin: '1234',
          children: [lina],
          initialLocation: location,
        );
        await open(tester, test.app);
        expect(find.byType(PendingScreen), findsOneWidget);
        expect(find.text(title), findsOneWidget);
      });
    }

    for (final location in [
      Routes.parents,
      Routes.skills,
      Routes.settings,
      Routes.newChild,
    ]) {
      testWidgets('$location reste derrière le code', (tester) async {
        final test = await buildTestApp(pin: '1234', initialLocation: location);
        await open(tester, test.app);
        expect(find.byType(PinPad), findsOneWidget);
        expect(find.byType(PendingScreen), findsNothing);
      });
    }

    for (final location in ['/enfant/99/carte', '/enfant/x/carte', '/rien']) {
      testWidgets('$location ramène au choix du profil', (tester) async {
        final test = await buildTestApp(
          pin: '1234',
          children: [lina],
          initialLocation: location,
        );
        await open(tester, test.app);
        expect(find.byType(ProfilesScreen), findsOneWidget);
      });
    }

    testWidgets('sans code parent, tout ramène à la bienvenue', (tester) async {
      final test = await buildTestApp(initialLocation: Routes.settings);
      await open(tester, test.app);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });
  });

  // Un débordement fait échouer le test.
  group('taille d’écran :', () {
    for (final (name, size, scale) in [
      ('petit téléphone', const Size(320, 568), 1.0),
      ('petit téléphone, texte doublé', const Size(320, 568), 2.0),
      ('tablette en portrait', const Size(800, 1280), 1.0),
      ('tablette en paysage', const Size(1280, 800), 1.3),
    ]) {
      testWidgets(name, (tester) async {
        for (final (pin, location, type) in [
          (null, Routes.welcome, WelcomeScreen),
          (null, Routes.createPin, PinPad),
          ('1234', Routes.profiles, ProfilesScreen),
          ('1234', Routes.map(1), PendingScreen),
        ]) {
          final test = await buildTestApp(
            pin: pin,
            children: [lina, tom],
            initialLocation: location,
            speech: FakeSpeech(muted: true),
          );
          await open(tester, test.app, size: size, textScale: scale);
          expect(find.byType(type), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  });

  testWidgets('boutons nommés, assez grands et contrastés', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (pin, location) in [
      (null, Routes.welcome),
      (null, Routes.createPin),
      ('1234', Routes.profiles),
      ('1234', Routes.parents),
    ]) {
      final test = await buildTestApp(
        pin: pin,
        children: [lina, tom],
        initialLocation: location,
      );
      await open(tester, test.app);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(56, 56), link: 'ENF-05'),
        ),
      );
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });
}
