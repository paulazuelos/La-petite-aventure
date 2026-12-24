import 'dart:math';

import '../../content/lexicon.dart';
import '../question.dart';
import '../visual.dart';

/// Ce dont un générateur dispose pour tirer une question.
class GenContext {
  GenContext({
    required this.random,
    required this.lexicon,
    this.params = const {},
    this.questions = const [],
    this.childName = 'LINA',
    this.index = 0,
    this.seriesSeed = 0,
  });

  final Random random;
  final Lexicon lexicon;
  final Map<String, Object?> params;
  final List<Object> questions;
  final String childName;

  /// Rang du tirage dans la série : permet d'alterner.
  final int index;

  /// Le même nombre pendant toute la série.
  final int seriesSeed;

  int i(String name, [int fallback = 0]) =>
      (params[name] as num?)?.toInt() ?? fallback;
  bool b(String name) => params[name] as bool? ?? false;
  String s(String name, [String fallback = '']) =>
      params[name] as String? ?? fallback;
  List<int> ints(String name) =>
      ((params[name] as List?) ?? const []).cast<int>();
  List<String> strings(String name) =>
      ((params[name] as List?) ?? const []).cast<String>();

  /// Entier entre [min] et [max] compris.
  int between(int min, int max) => min + random.nextInt(max - min + 1);
  T pick<T>(List<T> values) => values[random.nextInt(values.length)];
  List<T> shuffled<T>(Iterable<T> values) => [...values]..shuffle(random);
  bool get flip => random.nextBool();

  /// Leurres proches de [answer], tous différents et au moins égaux à [min].
  List<int> near(int answer, int count, {int min = 0, int spread = 2}) {
    final pool = <int>{
      for (var d = 1; d <= spread; d++) ...{answer - d, answer + d},
    }.where((value) => value >= min).toList();
    var far = spread;
    while (pool.length < count) {
      far++;
      pool.add(answer + far);
    }
    pool.shuffle(random);
    return pool.take(count).toList();
  }

  /// Question à choix : la bonne réponse et les leurres sont mélangés, sauf si
  /// [keepOrder] garde l'ordre donné (oui / non, signes).
  ChoiceQuestion choice({
    required String key,
    required Visual right,
    required List<Visual> wrong,
    String text = '',
    Visual? visual,
    String say = '',
    String? instruction,
    String? passage,
    String? solution,
    Duration? hideAfter,
    bool stacked = false,
    List<Visual>? keepOrder,
    Map<String, String>? speech,
  }) {
    final choices = keepOrder ?? shuffled([right, ...wrong]);
    return ChoiceQuestion(
      key: key,
      text: text,
      visual: visual,
      say: say,
      instruction: instruction,
      passage: passage,
      solution: solution ?? right.label,
      choices: choices,
      answers: {choices.indexWhere((choice) => choice.label == right.label)},
      hideAfter: hideAfter,
      stacked: stacked,
      choiceSpeech: speech == null
          ? null
          : [for (final c in choices) speech[c.label] ?? c.label],
    );
  }

  ChoiceQuestion textChoice({
    required String key,
    required String right,
    required Iterable<String> wrong,
    String text = '',
    Visual? visual,
    String say = '',
    String? instruction,
    String? passage,
    String? solution,
    List<String>? keepOrder,
    Duration? hideAfter,
    bool stacked = false,
  }) => choice(
    hideAfter: hideAfter,
    key: key,
    right: TextVisual(right),
    wrong: [for (final value in wrong) TextVisual(value)],
    text: text,
    visual: visual,
    say: say,
    instruction: instruction,
    passage: passage,
    solution: solution,
    stacked: stacked,
    keepOrder: keepOrder?.map(TextVisual.new).toList(),
  );
}

typedef Generator = Question Function(GenContext c);
