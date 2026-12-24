import 'dart:math';

import '../content/game_node.dart';
import '../content/lexicon.dart';
import 'generators/context.dart';
import 'generators/registry.dart';
import 'question.dart';

/// Tire une série de questions différentes. La même [seed] redonne exactement
/// la même série : c'est ce qui permet de vérifier un retour.
List<Question> drawSeries(
  GameNode node,
  int level, {
  required int seed,
  required Lexicon lexicon,
  String childName = 'LINA',
  int? length,
}) {
  final spec = node.levels[level - 1];
  final generator = generators[spec.generator];
  if (generator == null) {
    throw StateError('${node.code} : générateur inconnu ${spec.generator}');
  }
  final random = Random(seed);
  final count = length ?? spec.length;
  final series = <Question>[];
  final keys = <String>{};
  int? lastPlace;
  var repeats = 0;
  for (var tries = 0; series.length < count; tries++) {
    final question = generator(
      GenContext(
        random: random,
        lexicon: lexicon,
        params: spec.params,
        questions: spec.questions,
        childName: childName,
        index: series.length,
        seriesSeed: seed,
      ),
    );
    // Certains paliers ont moins de questions que la série (« 1 ou 2 ») : une
    // question peut alors revenir, mais jamais deux fois de suite.
    if (series.isNotEmpty && question.key == series.last.key) {
      if (tries < 200 * count) continue;
    } else if (keys.contains(question.key) && tries < 60 * count) {
      continue;
    }
    // La bonne réponse n'est jamais plus de deux fois de suite à la même place.
    if (question
        case ChoiceQuestion(multiple: false, :final answers, :final choices)
        when choices.length > 1) {
      final place = answers.single;
      if (place == lastPlace && repeats >= 2 && tries < 60 * count) continue;
      repeats = place == lastPlace ? repeats + 1 : 1;
      lastPlace = place;
    }
    keys.add(question.key);
    series.add(question);
  }
  return series;
}
