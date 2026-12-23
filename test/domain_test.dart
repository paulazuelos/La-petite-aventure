import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/content/archipelago.dart';
import 'package:la_petite_aventure/domain/family/grade.dart';
import 'package:la_petite_aventure/domain/shared/dates.dart';
import 'package:la_petite_aventure/domain/shared/unique_id.dart';

void main() {
  test('les huit classes gardent les codes du catalogue', () {
    expect(Grade.values.map((grade) => grade.code), [
      'PS', 'MS', 'GS', 'CP', 'CE1', 'CE2', 'CM1', 'CM2', //
    ]);
    expect(Grade.fromCode('CE2'), Grade.ce2);
  });

  test('la limite proposée suit la classe : 10, 15 puis 20 minutes', () {
    expect(Grade.values.map((grade) => grade.suggestedDailyMinutes), [
      10, 10, 10, 15, 15, 20, 20, 20, //
    ]);
    expect(Grade.values.where((grade) => grade.isKindergarten), [
      Grade.ps,
      Grade.ms,
      Grade.gs,
    ]);
  });

  test('les six archipels gardent les noms du catalogue', () {
    expect(Archipelago.values.map((archipelago) => archipelago.code), [
      'Lecture', 'Écriture', 'Langue', 'Nombres', 'Calcul', //
      'Formes et mesures',
    ]);
    expect(Archipelago.fromCode('Calcul'), Archipelago.calculation);
  });

  test('la journée change à minuit, heure du téléphone', () {
    expect(dayKey(DateTime(2026, 12, 24, 23, 59)), '2026-12-24');
    expect(dayKey(DateTime(2026, 12, 25)), '2026-12-25');
    expect(dayKey(DateTime(2027, 1, 2)), '2027-01-02');
  });

  test('un identifiant est long, unique et rejouable', () {
    final random = Random(1);
    final ids = {for (var i = 0; i < 1000; i++) newUniqueId(random)};
    expect(ids, hasLength(1000));
    expect(ids, everyElement(matches(RegExp(r'^[0-9a-f]{32}$'))));
    expect(newUniqueId(Random(1)), ids.first);
  });
}
