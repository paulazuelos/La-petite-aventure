import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/app_states.dart';
import 'package:la_petite_aventure/domain/content/game_node.dart';
import 'package:la_petite_aventure/domain/family/companion.dart';
import 'package:la_petite_aventure/domain/games/question.dart';
import 'package:la_petite_aventure/domain/games/series.dart';
import 'package:la_petite_aventure/l10n/app_localizations.dart';
import 'package:la_petite_aventure/ui/games/game_host.dart';
import 'package:la_petite_aventure/ui/games/game_view.dart';
import 'package:la_petite_aventure/ui/session/exercise_screen.dart';
import 'package:la_petite_aventure/ui/session/speech_bubble.dart';
import 'package:la_petite_aventure/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../robot.dart';
import '../support.dart';

/// Ouvre des questions de chaque nœud et de chaque palier, sur la taille
/// d'écran demandée : aucune ne doit déborder ni échouer. Un fichier par
/// taille : les contrôles tournent en parallèle.
///
/// `--dart-define=SERIES=3` contrôle plus de tirages.
///
/// Avec [part], le robot répond aussi à chaque question : un jeu dont la bonne
/// réponse ne peut pas être donnée fait échouer le test. Le contrôle, plus
/// long, se partage entre [parts] fichiers.
void checkLayout(
  String name,
  Size size, {
  double scale = 1,
  int? part,
  int parts = 1,
}) {
  const series = int.fromEnvironment('SERIES', defaultValue: 1);
  final all = [
    ...testCatalogue.nodes,
    ...testCatalogue.quests.map((quest) => quest.node),
  ];
  final nodes = [
    for (final (index, node) in all.indexed)
      if (part == null || index % parts == part) node,
  ];
  setUpAll(loadFonts);

  testWidgets('$name : toutes les questions tiennent', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final test = await buildTestApp(pin: '1234');

    final problems = <String, String>{};
    final old = FlutterError.onError;
    late String where;
    FlutterError.onError = (details) =>
        problems[where] ??= details.exceptionAsString().split('\n').first;
    for (final node in nodes) {
      for (var level = 1; level <= node.levels.length; level++) {
        for (var seed = 0; seed < series; seed++) {
          final questions = drawSeries(
            node,
            level,
            seed: seed * 7919 + level,
            lexicon: testCatalogue.lexicon,
            childName: 'Capucine',
          );
          // Première, dernière, et réponse montrée : les trois états utiles.
          for (final (question, errors) in [
            (questions.first, 0),
            (questions.last, 2),
          ]) {
            where = '${node.code} palier $level ${question.key}';
            var answered = false;
            await tester.pumpWidget(
              _Bench(
                onAnswer: ({required correct, required given}) {
                  answered = correct;
                  if (!correct) {
                    problems[where] ??= 'réponse refusée : $given';
                  }
                },
                key: ValueKey('$where$errors$seed'),
                states: test.states,
                node: node,
                level: level,
                question: question,
                errors: errors,
              ),
            );
            if (part == null || errors > 0) {
              await tester.pump(const Duration(seconds: 6));
              continue;
            }
            await tester.pump(const Duration(milliseconds: 100));
            try {
              await Robot(tester).solve(question);
              if (!answered) problems[where] ??= 'pas de réponse';
            } on Object catch (error) {
              problems[where] ??= '$error'.split('\n').take(3).join(' ');
            }
            await tester.pump(const Duration(seconds: 1));
          }
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
    FlutterError.onError = old;
    expect(
      problems,
      isEmpty,
      reason:
          '${problems.length} questions : \n'
          '${problems.entries.map((e) => '${e.key} : ${e.value}').join('\n')}',
    );
  }, timeout: const Timeout(Duration(minutes: 8)));
}

/// La même mise en page que l'écran d'exercice, sans enregistrement.
class _Bench extends StatelessWidget {
  const _Bench({
    super.key,
    required this.states,
    required this.node,
    required this.level,
    required this.question,
    required this.errors,
    required this.onAnswer,
  });

  final AppStates states;
  final GameNode node;
  final int level;
  final Question question;
  final int errors;
  final void Function({required bool correct, required String given}) onAnswer;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [ChangeNotifierProvider.value(value: states.sound)],
    child: MaterialApp(
      theme: buildTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                spacing: 10,
                children: [
                  const SizedBox(height: 56),
                  SpeechBubble(
                    companion: Companion.hulotte,
                    text: errors == 0
                        ? instructionOf(node, level, question)
                        : node.tip,
                    line: '',
                  ),
                  Expanded(
                    child: GameView(
                      question,
                      GameHost(
                        submit: onAnswer,
                        speak: (_) async {},
                        effect: (_) {},
                        errors: errors,
                        kindergarten: node.grade.isKindergarten,
                        readAloud: node.grade.isKindergarten,
                        animate: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
