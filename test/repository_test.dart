import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/data/app_database.dart';
import 'package:la_petite_aventure/data/family/family_repository.dart';
import 'package:la_petite_aventure/data/session/play_repository.dart';
import 'package:la_petite_aventure/domain/family/companion.dart';
import 'package:la_petite_aventure/domain/family/grade.dart';
import 'package:la_petite_aventure/domain/session/play.dart';
import 'package:la_petite_aventure/services/family/pin_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

Play _play(int childId, {String id = 'a', DateTime? at}) => Play(
  id: id,
  childId: childId,
  node: 'NUM-CP-2',
  level: 2,
  startedAt: at ?? testNow,
);

const _wrong = Answer(
  position: 1,
  question: '52, 25, 38',
  given: '52, 38, 25',
  correct: false,
  attempts: 2,
);

void main() {
  test('les enfants sont enregistrés, modifiés puis relus', () async {
    final repository = FamilyRepository(await openTestDatabase());
    final saved = await repository.saveChild(lina);
    await repository.saveChild(tom);
    await repository.saveChild(
      saved.copyWith(
        grade: Grade.ce2,
        dailyMinutes: 25,
        companion: Companion.nino,
      ),
    );

    final [first, second] = await repository.fetchChildren();
    expect(first.id, saved.id);
    expect(first.name, 'Lina');
    expect(first.grade, Grade.ce2);
    expect(first.dailyMinutes, 25);
    expect(first.companion, Companion.nino);
    expect(second.name, 'Tom');
    expect(second.dailyMinutes, 10);
  });

  test('le code parent est vérifié sans être enregistré en clair', () async {
    final database = await openTestDatabase();
    final pins = PinService(FamilyRepository(database));
    expect(await pins.isDefined(), isFalse);
    expect(await pins.verify('1234'), isFalse);

    await pins.define('1234');
    expect(await pins.isDefined(), isTrue);
    expect(await pins.verify('1234'), isTrue);
    expect(await pins.verify('4321'), isFalse);
    final [row] = await database.query('settings');
    expect(row['value'], isNot(contains('1234')));
  });

  test('fermer en pleine série ne fait perdre aucune réponse', () async {
    sqfliteFfiInit();
    final folder = await Directory.systemTemp.createTemp('petite_aventure');
    addTearDown(() => folder.delete(recursive: true));
    final path = p.join(folder.path, 'test.db');

    final before = await openAppDatabase(databaseFactoryFfiNoIsolate, path);
    final child = await FamilyRepository(before).saveChild(lina);
    final plays = PlayRepository(before);
    await plays.start(_play(child.id!));
    await plays.recordAnswer(
      'a',
      const Answer(
        position: 0,
        question: '12, 21, 15',
        given: '12, 15, 21',
        correct: true,
      ),
    );
    await plays.recordAnswer('a', _wrong);
    // L'exercice n'est pas terminé quand l'application se ferme.
    await before.close();

    final after = await openAppDatabase(databaseFactoryFfiNoIsolate, path);
    addTearDown(after.close);
    final [play] = await PlayRepository(after).fetchPlays(child.id!);
    expect(play.finished, isFalse);
    expect(play.node, 'NUM-CP-2');
    expect(play.startedAt, testNow);
    final answers = await PlayRepository(after).fetchAnswers('a');
    expect(answers.map((answer) => answer.correct), [true, false]);
    expect(answers.last.given, '52, 38, 25');
    expect(answers.last.attempts, 2);
  });

  test('la fin d’un exercice garde durée, score et aide', () async {
    final database = await openTestDatabase();
    final child = await FamilyRepository(database).saveChild(lina);
    final plays = PlayRepository(database);
    await plays.start(_play(child.id!));
    await plays.finish(
      'a',
      duration: const Duration(seconds: 95),
      score: 4,
      helpOpened: true,
    );
    final [play] = await plays.fetchPlays(child.id!);
    expect(play.duration, const Duration(seconds: 95));
    expect(play.score, 4);
    expect(play.helpOpened, isTrue);
    expect(play.finished, isTrue);
  });

  test('après 90 jours, les réponses partent et les scores restent', () async {
    final database = await openTestDatabase();
    final child = await FamilyRepository(database).saveChild(lina);
    final plays = PlayRepository(database);
    for (final (id, days) in [('old', 91), ('recent', 89)]) {
      await plays.start(
        _play(
          child.id!,
          id: id,
          at: testNow.subtract(Duration(days: days)),
        ),
      );
      await plays.recordAnswer(id, _wrong);
    }
    await plays.deleteExpiredAnswers(testNow);
    expect(await plays.fetchPlays(child.id!), hasLength(2));
    expect(await plays.fetchAnswers('old'), isEmpty);
    expect(await plays.fetchAnswers('recent'), hasLength(1));
  });

  test('supprimer un enfant efface toutes ses données', () async {
    final database = await openTestDatabase();
    final repository = FamilyRepository(database);
    final child = await repository.saveChild(lina);
    final other = await repository.saveChild(tom);
    final plays = PlayRepository(database);
    for (final (id, owner) in [('a', child), ('b', other)]) {
      await plays.start(_play(owner.id!, id: id));
      await plays.recordAnswer(id, _wrong);
      await database.insert('progress', {
        'child_id': owner.id,
        'node': 'NUM-CP-2',
        'state': 'open',
      });
      await database.insert('rewards', {
        'child_id': owner.id,
        'kind': 'sticker',
        'code': '01-trophy',
        'day': '2026-12-24',
      });
    }

    await repository.deleteChild(child.id!);
    for (final table in ['days', 'plays', 'answers', 'progress', 'rewards']) {
      expect(await database.query(table), hasLength(1), reason: table);
    }
    expect((await repository.fetchChildren()).single.name, 'Tom');
  });
}
