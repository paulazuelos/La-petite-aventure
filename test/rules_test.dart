import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/content/game_node.dart';
import 'package:la_petite_aventure/domain/family/grade.dart';
import 'package:la_petite_aventure/domain/games/grid_check.dart';
import 'package:la_petite_aventure/domain/games/question.dart';
import 'package:la_petite_aventure/domain/map/map_rules.dart';
import 'package:la_petite_aventure/domain/map/node_progress.dart';
import 'package:la_petite_aventure/domain/map/recommendations.dart';
import 'package:la_petite_aventure/domain/map/reward.dart';
import 'package:la_petite_aventure/domain/review/report.dart';
import 'package:la_petite_aventure/domain/session/day_log.dart';
import 'package:la_petite_aventure/domain/session/play.dart';
import 'package:la_petite_aventure/domain/session/recorded_voices.dart';
import 'package:la_petite_aventure/domain/session/speech_line.dart';
import 'package:la_petite_aventure/domain/tracking/tracking.dart';

import 'support.dart';

const _done = NodeProgress(level: 3, stars: 2, successes: 1);

MapRules _rules({
  Grade grade = Grade.ce1,
  Map<String, NodeProgress> progress = const {},
  Set<String> disabled = const {},
}) => MapRules(
  catalogue: testCatalogue,
  grade: grade,
  progress: progress,
  today: '2026-12-24',
  disabledGames: disabled,
);

Play _play(String node, int daysAgo, {int score = 5, int level = 1}) => Play(
  id: '$node-$daysAgo-$score',
  childId: 1,
  node: node,
  level: level,
  startedAt: testNow.subtract(Duration(days: daysAgo)),
  score: score,
  finished: true,
);

void main() {
  group('déblocage de la carte', () {
    test(
      'chaque enfant a des nœuds ouverts dans chaque branche de sa classe',
      () {
        for (final grade in Grade.values) {
          final rules = _rules(grade: grade);
          for (final branch in testCatalogue.branches) {
            final own = branch.nodes.where((n) => n.grade == grade);
            if (own.isEmpty) continue;
            expect(
              own.any((n) => rules.statusOf(n).playable),
              isTrue,
              reason: '${grade.code} ${branch.name}',
            );
          }
        }
      },
    );

    test('un nœud attend le précédent, les classes passées sont ouvertes', () {
      final rules = _rules();
      final node = testCatalogue.nodes.firstWhere(
        (n) => n.grade == Grade.ce1 && rules.previousOf(n) != null,
      );
      final previous = rules.previousOf(node)!;
      expect(rules.statusOf(node), NodeStatus.locked);
      expect(
        _rules(progress: {previous.code: _done}).statusOf(node),
        NodeStatus.open,
      );
      // Une seule étoile ne valide pas (DEC-15).
      expect(
        _rules(progress: {previous.code: const NodeProgress(stars: 1)})
            .statusOf(node),
        NodeStatus.locked,
      );
      expect(
        testCatalogue.nodes
            .where((n) => n.grade.index < Grade.ce1.index)
            .every((n) => rules.statusOf(n) == NodeStatus.open),
        isTrue,
      );
    });

    test('la classe suivante sort de la brume quand la branche est finie', () {
      for (final branch in testCatalogue.branches) {
        final own = branch.nodes.where((n) => n.grade == Grade.ce1);
        final next = branch.nodes
            .where((n) => n.grade.index > Grade.ce1.index)
            .firstOrNull;
        if (own.isEmpty || next == null) continue;
        expect(_rules().statusOf(next), NodeStatus.misty);
        expect(
          _rules(progress: {for (final n in own) n.code: _done}).statusOf(next),
          NodeStatus.open,
        );
      }
    });

    test('changer de classe garde la progression', () {
      final node = testCatalogue.nodes.firstWhere((n) => n.grade == Grade.ce1);
      final progress = {node.code: _done};
      for (final grade in Grade.values) {
        expect(
          _rules(grade: grade, progress: progress).statusOf(node),
          NodeStatus.done,
        );
      }
    });

    test('un jeu désactivé disparaît sans bloquer la suite', () {
      final rules = _rules();
      final node = testCatalogue.nodes.firstWhere((n) {
        final next = rules.nextOf(n);
        return n.grade == Grade.ce1 &&
            rules.previousOf(n) == null &&
            next?.grade == Grade.ce1 &&
            next!.game != n.game;
      });
      final without = _rules(disabled: {node.game});
      expect(
        without.visibleIn(testCatalogue.branchOf(node)),
        isNot(contains(node)),
      );
      expect(without.statusOf(rules.nextOf(node)!), NodeStatus.open);
    });

    test('un nœud ouvert par le parent est jouable', () {
      final node = testCatalogue.nodes.lastWhere((n) => n.grade == Grade.cm2);
      expect(
        _rules(progress: {node.code: const NodeProgress(opened: true)})
            .statusOf(node),
        NodeStatus.open,
      );
    });

    test('une quête s’ouvre avec ses deux nœuds', () {
      expect(testCatalogue.quests, hasLength(9));
      for (final quest in testCatalogue.quests) {
        for (final code in quest.requires) {
          expect(testCatalogue[code], isNotNull, reason: quest.code);
          expect(testCatalogue[code]!.grade, quest.grade, reason: quest.code);
        }
        expect(
          {for (final c in quest.requires) testCatalogue[c]!.archipelago},
          hasLength(2),
          reason: quest.code,
        );
        expect(_rules().questOpen(quest), isFalse);
        expect(
          _rules(progress: {quest.requires.first: _done}).questOpen(quest),
          isFalse,
        );
        expect(
          _rules(progress: {for (final c in quest.requires) c: _done})
              .questOpen(quest),
          isTrue,
        );
      }
    });
  });

  group('étoiles et révisions', () {
    NodeProgress after(
      NodeProgress from, {
      int level = 2,
      bool passed = true,
      String day = '2026-12-24',
    }) => from.afterSeries(
      level: level,
      passed: passed,
      today: DateTime.parse(day),
    );

    test('un palier réussi donne son étoile et ouvre le suivant', () {
      final one = after(const NodeProgress(), level: 1);
      expect((one.stars, one.level, one.validated), (1, 2, false));
      final two = after(one);
      expect((two.stars, two.level, two.validated), (2, 3, true));
      expect(after(two, level: 3).stars, 3);
      // Rejouer un palier facile n'enlève rien.
      expect(after(two, level: 1).stars, 2);
    });

    test('une série ratée ne retire rien', () {
      const start = NodeProgress(level: 2, stars: 1);
      final failed = after(start, passed: false);
      expect((failed.stars, failed.level), (1, 2));
    });

    test('la révision revient après 2, 7 puis 21 jours', () {
      var state = after(const NodeProgress(level: 2, stars: 1));
      expect(state.nextReview, '2026-12-26');
      // Rejouer avant la date ne change pas le rendez-vous.
      expect(after(state, day: '2026-12-25').nextReview, '2026-12-26');
      state = after(state, day: '2026-12-26');
      expect(state.nextReview, '2027-01-02');
      state = after(state, day: '2027-01-02');
      expect(state.nextReview, '2027-01-23');
      state = after(state, day: '2027-01-23');
      expect(state.nextReview, isNull);
      expect(state.validated, isTrue);
    });

    test('une révision ratée revient deux jours plus tard', () {
      final state = after(const NodeProgress(level: 2, stars: 1));
      final failed = after(state, passed: false, day: '2027-01-10');
      expect(failed.nextReview, '2027-01-12');
      expect(failed.validated, isTrue);
    });
  });

  group('recommandations', () {
    test('trois nœuds différents, jouables et de la classe', () {
      for (final grade in Grade.values) {
        final rules = _rules(grade: grade);
        final chosen = recommend(rules, const []);
        expect(chosen, hasLength(3), reason: grade.code);
        expect(
          {for (final c in chosen) c.node.archipelago},
          hasLength(3),
          reason: grade.code,
        );
        for (final item in chosen) {
          expect(item.node.grade, grade);
          expect(rules.statusOf(item.node).playable, isTrue);
          expect(item.reason, Reason.fresh);
        }
      }
    });

    test('un nœud à revoir, un délaissé, un nouveau', () {
      final open = [
        for (final node in testCatalogue.nodes)
          if (node.grade == Grade.ce1 && _rules().previousOf(node) == null)
            node,
      ];
      final [review, old, recent] = [
        open.first,
        open.firstWhere((n) => n.archipelago != open.first.archipelago),
        open.last,
      ];
      final rules = _rules(
        progress: {
          review.code: _done.copyWith(nextReview: () => '2026-12-23'),
          old.code: _done.copyWith(nextReview: () => '2027-01-20'),
          recent.code: _done.copyWith(nextReview: () => '2027-01-20'),
        },
      );
      final chosen = recommend(rules, [
        _play(old.code, 9),
        _play(review.code, 3),
        _play(recent.code, 0),
      ]);
      expect(chosen.map((c) => c.reason), [
        Reason.review,
        Reason.neglected,
        Reason.fresh,
      ]);
      expect(chosen.first.node, review);
      expect(chosen[1].node, old);
    });

    test('un nœud joué trois fois de suite laisse la place', () {
      final node = testCatalogue.nodes.firstWhere(
        (n) => n.grade == Grade.ce1 && _rules().previousOf(n) == null,
      );
      final plays = [
        for (final day in [2, 1, 0]) _play(node.code, day, score: 1),
      ];
      expect(
        recommend(_rules(), plays).map((c) => c.node),
        isNot(contains(node)),
      );
    });
  });

  group('temps de jeu', () {
    test('la prolongation donne cinq vraies minutes', () {
      const log = DayLog(day: '2026-12-24', seconds: 15 * 60 + 70);
      expect(log.remaining(15), -70);
      expect(log.extended(15).remaining(15), 300);
    });

    test('l’annonce de fin arrive quand il reste deux exercices', () {
      const average = Duration(seconds: 90);
      DayLog played(int seconds) => DayLog(day: '2026-12-24', seconds: seconds);
      expect(played(0).exercisesLeft(15, average), isNull);
      expect(played(15 * 60 - 180).exercisesLeft(15, average), 2);
      expect(played(15 * 60 - 100).exercisesLeft(15, average), 1);
      expect(played(15 * 60 - 10).exercisesLeft(15, average), 1);
      expect(played(15 * 60).exercisesLeft(15, average), isNull);
    });

    test('reculer l’horloge ne rend pas de temps', () {
      expect(effectiveDay('2026-12-23', '2026-12-24'), '2026-12-24');
      expect(effectiveDay('2026-12-25', '2026-12-24'), '2026-12-25');
      expect(effectiveDay('2026-12-25', null), '2026-12-25');
    });
  });

  group('voix', () {
    test('sons isolés et silences sont séparés du texte', () {
      expect(parseSpeech('Le son <son:ch><pause:300> comme chat.'), const [
        SpokenText('Le son'),
        SoundPart('ch'),
        PausePart(Duration(milliseconds: 300)),
        SpokenText('comme chat.'),
      ]);
      expect(const SoundPart('é').asset, endsWith('e-aigu.ogg'));
    });

    test('les signes sont dits en toutes lettres', () {
      for (final (written, spoken) in [
        ('7 × 8 = 56', '7 fois 8 égale 56'),
        ('12 ÷ 3', '12 divisé par 3'),
        ('1 320 + 5', '1320 plus 5'),
        ('3/4', 'trois quarts'),
        ('2/7', 'deux septièmes'),
        ('11/10', '11 dixièmes'),
        ('5/14', '5 sur 14'),
        ('le côté « ? » ?', 'le côté marqué d’un point d’interrogation ?'),
        ('5 cm', '5 centimètres'),
        ('3 €', '3 euros'),
        ('25 %', '25 pour cent'),
      ]) {
        expect(toSpoken(written), spoken);
      }
    });

    test('un énoncé fait seulement d’un trou ne dit rien', () {
      expect(parseSpeech('_ '), isEmpty);
    });
  });

  group('voix enregistrées', () {
    // Chaque morceau est son propre fichier : la liste se lit comme la phrase.
    final voices = RecordedVoices({
      for (final piece in [
        'Écoute bien.', 'mille', 'million', 'millions', 'virgule', 'fois', //
        'égale', 'divisé par', 'plus', 'heures', 'minutes',
        for (var i = 0; i < 100; i++) ...['$i', '$i,'],
        for (var i = 100; i < 1000; i += 100) ...['$i', '$i,'],
      ])
        piece: piece,
    });

    test('un texte enregistré est joué, un autre est laissé au téléphone', () {
      expect(voices.find('Écoute bien.'), ['Écoute bien.']);
      expect(voices.find('Mia a 3 pommes.'), isNull);
      expect(RecordedVoices.none.find('7 fois 8'), isNull);
    });

    test('nombres et calculs sont assemblés, le ton tombe à la fin', () {
      for (final (text, pieces) in [
        ('0', '0'),
        ('7 fois 8 égale 56', '7, fois 8, égale 56'),
        ('12 divisé par 3 ?', '12, divisé par 3'),
        ('300', '300'),
        ('345', '300, 45'),
        ('1000', 'mille'),
        ('4072', '4, mille 72'),
        ('300000', '300, mille'),
        ('1000001', '1, million 1'),
        ('245310678', '200, 45, millions 300, 10, mille 600, 78'),
        ('3,5 plus 0,05', '3, virgule 5, plus 0, virgule 0, 5'),
        ('8 heures 25', '8, heures 25'),
      ]) {
        expect(voices.find(text)?.join(' '), pieces, reason: text);
      }
    });

    test('« vingt et une heures » n’est pas dit au masculin', () {
      expect(voices.find('21 heures'), isNull);
      expect(voices.find('1 minutes'), isNull);
      expect(voices.find('11 heures'), ['11,', 'heures']);
    });

    test('un trou, une parenthèse ou un morceau absent : le téléphone', () {
      expect(voices.find('3, , ,'), isNull);
      expect(voices.find('(4 plus 6) fois 3'), isNull);
      expect(voices.find('4 moins 2'), isNull);
      expect(voices.find(''), isNull);
    });
  });

  test('récompenses : un autocollant par nœud, un décor tous les trois', () {
    expect(rewardsFor(1, {}), [(RewardKind.sticker, stickers.first)]);
    expect(rewardsFor(3, {...stickers.take(2)}), [
      (RewardKind.sticker, stickers[2]),
      (RewardKind.decor, freeDecors.first),
    ]);
    // Tout est gagné : plus rien à donner, et pas d'erreur.
    expect(rewardsFor(261, {...stickers, ...freeDecors}), isEmpty);
    // Une quête ne donne jamais un décor déjà gagné ailleurs.
    final decors = [for (final quest in testCatalogue.quests) quest.decor];
    expect(decors.toSet(), hasLength(decors.length));
    expect(decors.toSet().intersection(freeDecors.toSet()), isEmpty);
  });

  group('suivi', () {
    test('la semaine va du lundi au dimanche', () {
      final week = weekOf(DateTime(2026, 12, 27));
      expect(week.first, DateTime(2026, 12, 21));
      expect(week.last, DateTime(2026, 12, 27));
      expect(weekOf(DateTime(2027, 1, 1)).first, DateTime(2026, 12, 28));
    });

    test('trois séries ratées signalent une notion, une réussite l’efface', () {
      final code = testCatalogue.nodes.first.code;
      final failed = [
        for (final day in [3, 2, 1]) _play(code, day, score: 2),
      ];
      expect(strugglesIn(testCatalogue, failed).single.failures, 3);
      expect(strugglesIn(testCatalogue, failed.sublist(1)), isEmpty);
      expect(strugglesIn(testCatalogue, [...failed, _play(code, 0)]), isEmpty);
    });

    test('les remarques s’exportent en CSV', () {
      final csv = reportsToCsv([
        Report(
          createdAt: testNow,
          node: 'NUM-CP-2',
          level: 1,
          seed: 7,
          position: 0,
          question: 'Dis « oui » ; "non"',
          kind: ReportKind.mistake,
        ),
      ], (kind) => 'erreur');
      expect(csv.split('\r\n'), hasLength(2));
      expect(csv, contains('"Dis « oui » ; ""non"""'));
    });
  });

  group('quadrillage', () {
    const base = GridQuestion(
      key: 'k',
      solution: '',
      columns: 3,
      rows: 3,
      mode: GridMode.program,
      start: (0, 2),
      goal: (0, 0),
      obstacles: {(1, 2)},
    );

    test('le robot s’arrête devant un rocher ou un bord', () {
      expect(runProgram(base, [RobotMove.right]).crashed, isTrue);
      expect(runProgram(base, [RobotMove.down]).crashed, isTrue);
      final run = runProgram(base, [RobotMove.up, RobotMove.up]);
      expect((run.path.last.$1, run.crashed), ((0, 0), false));
    });

    test('une figure tracée en plusieurs fois ou décalée est acceptée', () {
      GridQuestion figure({required bool anywhere}) => GridQuestion(
        key: 'k',
        solution: '',
        columns: 5,
        rows: 5,
        mode: GridMode.segments,
        anywhere: anywhere,
        model: {GridSegment((0, 0), (2, 0)), GridSegment((2, 0), (2, 1))},
      );
      final cut = {
        GridSegment((0, 0), (1, 0)),
        GridSegment((2, 0), (1, 0)),
        GridSegment((2, 1), (2, 0)),
      };
      expect(matchesModel(figure(anywhere: false), cut), isTrue);
      final moved = {for (final s in cut) s.shifted(1, 2)};
      expect(matchesModel(figure(anywhere: false), moved), isFalse);
      expect(matchesModel(figure(anywhere: true), moved), isTrue);
      expect(matchesModel(figure(anywhere: true), {cut.first}), isFalse);
    });
  });

  test('chaque nœud a une règle, une astuce et un score atteignable', () {
    for (final GameNode node in testCatalogue.nodes) {
      for (var level = 1; level <= node.levels.length; level++) {
        final (:total, :required) = seriesOf(node, level);
        expect(required, inInclusiveRange(1, total), reason: node.code);
      }
    }
  });
}
