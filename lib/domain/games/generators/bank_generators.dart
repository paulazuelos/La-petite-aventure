import '../expression.dart';
import '../french_numbers.dart';
import '../question.dart';
import '../visual.dart';
import 'context.dart';

/// Générateurs qui tirent dans la banque du fichier de contenu. Le format de
/// chaque banque est décrit dans `docs/CONTENU.md`.
final Map<String, Generator> bankGenerators = {
  'choix': _choice,
  'choix-multiple': _multiple,
  'phrase': _sentence,
  'ordre': _order,
  'lettres': _letters,
  'paires': _pairs,
  'tri': _sort,
  'pieces-de-mot': _wordParts,
  'texte': _text,
  'texte-choix': _passageChoice,
  'probleme': _problem,
};

String _draw(GenContext c) => c.pick(c.questions) as String;

/// `énoncé|bonne|leurre|leurre`. Un énoncé `[img:chat] Le _ dort` porte une
/// image. Avec `fixe`, les choix sont toujours présentés dans le même ordre.
Question _choice(GenContext c) {
  final parts = _draw(c).split('|');
  final (visual, text) = _prompt(parts.first);
  final right = parts[1].trim();
  var wrong = [for (final value in parts.skip(2)) value.trim()];
  final max = c.i('choix', 6) - 1;
  if (wrong.length > max) wrong = c.shuffled(wrong).take(max).toList();
  final fixed = c.strings('fixe');
  // « dicte » : la réponse est dite, pas écrite. « mot » : l'énoncé est dit
  // complet, car c'est l'écriture qui est demandée, pas le son.
  final say = c.b('dicte')
      ? Visual.parse(right).label
      : c.b('mot')
      ? text.replaceFirst('_', right)
      : _spoken(text);
  final long = [right, ...wrong].any((value) => value.length > 16);
  return c.choice(
    key: '${parts.first}$right',
    text: text,
    visual: visual,
    say: say,
    right: Visual.parse(right),
    wrong: [for (final value in wrong) Visual.parse(value)],
    keepOrder: fixed.isEmpty ? null : fixed.map(Visual.parse).toList(),
    stacked: long,
    solution: text.contains('_') && !text.contains('__')
        ? text.replaceFirst('_', right)
        : null,
  );
}

/// Dans un énoncé dit à voix haute, le trou devient un silence.
String _spoken(String text) => text.replaceAll('_', '<pause:500>');

(Visual?, String) _prompt(String source) {
  final match = RegExp(r'^\[([^\]]+)\]\s*').firstMatch(source);
  if (match == null) return (null, source);
  return (Visual.parse(match[1]!), source.substring(match.end));
}

/// `consigne|bonne,bonne,bonne|leurre,leurre,leurre`.
Question _multiple(GenContext c) {
  final [title, rights, wrongs] = _draw(c).split('|');
  final right = c
      .shuffled(rights.split(',').map((w) => w.trim()))
      .take(c.i('bonnes', 3))
      .toList();
  final wrong = c
      .shuffled(wrongs.split(',').map((w) => w.trim()))
      .take(c.i('leurres', 3));
  final all = c.shuffled([...right, ...wrong]);
  return ChoiceQuestion(
    key: '$title${right.join()}',
    text: title,
    say: title,
    solution: right.join(', '),
    choices: all.map(Visual.parse).toList(),
    answers: {for (final value in right) all.indexOf(value)},
    multiple: true,
  );
}

/// Phrase à reconstruire : les mots ou groupes sont séparés par `/`. Les
/// autres ordres justes suivent, séparés par `=`, puis les étiquettes en trop
/// après `+`.
/// `Tu viens.> Est-ce que/tu/viens ?=Viens/-tu ?+pas/ne` : avant `>`, l'énoncé.
Question _sentence(GenContext c) {
  var source = _draw(c);
  var text = '';
  final arrow = source.indexOf('>');
  if (arrow > 0) {
    text = source.substring(0, arrow).trim();
    source = source.substring(arrow + 1);
  }
  final plus = source.indexOf('+');
  final extras = plus < 0 ? <String>[] : source.substring(plus + 1).split('/');
  if (plus >= 0) source = source.substring(0, plus);
  final versions = [
    for (final version in source.split('='))
      [for (final word in version.split('/')) word.trim()],
  ];
  // Les étiquettes : les mots de toutes les versions, plus ceux en trop.
  final labels = <String>[];
  for (final word in [...versions.expand((v) => v), ...extras]) {
    final needed = versions
        .map((v) => v.where((w) => w == word).length)
        .fold(1, (a, b) => a > b ? a : b);
    if (labels.where((label) => label == word).length < needed) {
      labels.add(word.trim());
    }
  }
  var shuffled = c.shuffled(labels);
  if (shuffled.join() == versions.first.join()) {
    shuffled = shuffled.reversed.toList();
  }
  final sentence = _join(versions.first);
  final ghost = c.b('fantome');
  return OrderQuestion(
    key: source,
    text: text,
    say: ghost ? sentence : text,
    solution: sentence,
    passage: ghost ? sentence : null,
    hideAfter: ghost
        ? Duration(seconds: sentence.split(' ').length.clamp(4, 30))
        : null,
    items: shuffled.map(TextVisual.new).toList(),
    orders: _ordersOf(shuffled, versions),
  );
}

/// Un mot présent deux fois peut occuper l'une ou l'autre place.
List<List<int>> _ordersOf(List<String> items, List<List<String>> versions) {
  final orders = <List<int>>[];
  void place(List<String> words, List<int> done) {
    if (done.length == words.length) {
      orders.add(done);
      return;
    }
    for (final (i, item) in items.indexed) {
      if (item == words[done.length] && !done.contains(i)) {
        place(words, [...done, i]);
      }
    }
  }

  for (final version in versions) {
    place(version, const []);
  }
  return orders;
}

String _join(List<String> words) => words
    .join(' ')
    .replaceAll(' ,', ',')
    .replaceAll(' .', '.')
    .replaceAll(' -', '-')
    .replaceAll("' ", "'")
    .replaceAll('’ ', '’');

/// Images ou mots à ranger : `un|deux|trois`, dans le bon ordre. Une histoire
/// avant `>` est affichée et dite.
/// Avec `nombre`, seuls quelques éléments de la ligne sont tirés.
Question _order(GenContext c) {
  final source = _draw(c);
  final arrow = source.indexOf('>');
  final text = arrow < 0 ? '' : source.substring(0, arrow).trim();
  final words = [
    for (final w in source.substring(arrow + 1).split('|')) w.trim(),
  ];
  final count = c.i('nombre', words.length).clamp(2, words.length);
  final kept =
      c
          .shuffled([for (var i = 0; i < words.length; i++) i])
          .take(count)
          .toList()
        ..sort();
  var order = c.shuffled(kept);
  if (order.join(',') == kept.join(',')) order = order.reversed.toList();
  return OrderQuestion(
    key: kept.map((i) => words[i]).join('|'),
    text: text,
    say: text,
    solution: kept.map((i) => Visual.parse(words[i]).label).join(', '),
    items: [for (final i in order) Visual.parse(words[i])],
    itemSpeech: [for (final i in order) Visual.parse(words[i]).label],
    orders: [
      [for (final i in kept) order.indexOf(i)],
    ],
  );
}

/// Mot à écrire : `mouton`, ou `m-ou-t-on` quand une tuile porte un son. Une
/// phrase à trou précède le mot : `Il faut _ se lever.|absolument`.
Question _letters(GenContext c) {
  final parts = _draw(c).split('|');
  final source = parts.last;
  final sentence = parts.length > 1 ? parts.first : '';
  final answer = source.contains('-') && !c.b('tiret')
      ? source.split('-')
      : source.split('');
  final word = answer.join();
  final model = switch (c.s('modele')) {
    'visible' => WordModel.visible,
    'bref' => WordModel.brief,
    _ => WordModel.hidden,
  };
  return LettersQuestion(
    key: word,
    text: sentence,
    say: sentence.isEmpty
        ? word
        : '${sentence.replaceFirst('_', word)}<pause:500>$word',
    solution: word,
    answer: answer,
    tiles: c.shuffled([
      ...answer,
      ...extraLetters(c, answer, c.i('en_trop', 2)),
    ]),
    model: model,
  );
}

/// Lettres en trop : celles que l'enfant confond le plus.
List<String> extraLetters(GenContext c, List<String> answer, int count) {
  const close = {
    'é': ['è', 'e'], 'è': ['é', 'ê'], 'ê': ['è', 'é'], 'e': ['é', 'a'], //
    's': ['c', 'z'], 'c': ['s', 'k'], 'b': ['d', 'p'], 'd': ['b', 't'],
    'p': ['b', 'q'], 'm': ['n'], 'n': ['m'], 't': ['d'], 'o': ['a'],
    'f': ['v'], 'v': ['f'], 'j': ['g'], 'g': ['j'], 'ou': ['on', 'oi'],
    'on': ['ou', 'an'], 'ch': ['j', 'c'], 'an': ['on', 'in'], 'à': ['a'],
  };
  final upper =
      answer.first == answer.first.toUpperCase() &&
      answer.first != answer.first.toLowerCase();
  final present = answer.map((l) => l.toLowerCase()).toSet();
  final pool = <String>{for (final letter in present) ...?close[letter]}
      .difference(present);
  final others = c.shuffled(
    'aeioulrmnpstvbd'.split('').where((l) => !present.contains(l)),
  );
  final extras = {...c.shuffled(pool), ...others}.take(count);
  return [for (final l in extras) upper ? l.toUpperCase() : l];
}

/// `grand=petit`. Tire `nombre` paires ; avec `memory`, cartes retournées.
Question _pairs(GenContext c) {
  final count = c.i('nombre', 4);
  final pairs = <(String, String)>[];
  for (final line in c.shuffled(c.questions.cast<String>())) {
    final [a, b] = [for (final side in line.split('=')) side.trim()];
    // Un mot présent dans deux paires rendrait l'une d'elles ambiguë.
    if (pairs.any((p) => p.$1 == a || p.$2 == b || p.$1 == b || p.$2 == a)) {
      continue;
    }
    pairs.add((a, b));
    if (pairs.length == count) break;
  }
  return matchQuestion(c, [
    for (final (a, b) in pairs) (Visual.parse(a), Visual.parse(b)),
  ], memory: c.b('memory'));
}

MatchQuestion matchQuestion(
  GenContext c,
  List<(Visual, Visual)> pairs, {
  bool memory = false,
}) => MatchQuestion(
  key: pairs.map((p) => p.$1.label).join('|'),
  solution: pairs.map((p) => '${p.$1.label} : ${p.$2.label}').join(' ; '),
  pairs: pairs,
  memory: memory,
  rightOrder: c.shuffled([
    for (var i = 0; i < pairs.length * (memory ? 2 : 1); i++) i,
  ]),
);

/// `boîte:mot,mot;boîte:mot,mot`, avec `;*:mot` pour les intrus. Une phrase
/// avant `>` est affichée. Tire `objets` éléments, au moins un par boîte.
Question _sort(GenContext c) {
  var source = _draw(c);
  var text = '';
  final arrow = source.indexOf('>');
  if (arrow > 0) {
    text = source.substring(0, arrow).trim();
    source = source.substring(arrow + 1);
  }
  final boxes = <String>[];
  final all = <DragItem>[];
  final first = <DragItem>[];
  for (final group in source.split(';')) {
    final colon = group.indexOf(':');
    final name = group.substring(0, colon).trim();
    final zone = name == '*' ? null : boxes.length;
    if (zone != null) boxes.add(name);
    final words = c.shuffled(
      group.substring(colon + 1).split(',').map((w) => w.trim()),
    );
    for (final (i, word) in words.indexed) {
      final item = DragItem(Visual.parse(word), zone);
      (i == 0 ? first : all).add(item);
    }
  }
  final count = c.i('objets', 6);
  final items = c.shuffled([
    ...first,
    ...c.shuffled(all).take((count - first.length).clamp(0, all.length)),
  ]);
  return DragQuestion(
    key: items.map((i) => i.visual.label).join('|'),
    text: text,
    say: text,
    solution: [
      for (final (z, box) in boxes.indexed)
        '$box : ${items.where((i) => i.zone == z).map((i) => i.visual.label).join(', ')}',
    ].join(' ; '),
    items: items,
    zones: [for (final box in boxes) DragZone(box)],
  );
}

/// Construire un mot ou un sens : `faire de nouveau|re+faire|dé,para`.
Question _wordParts(GenContext c) {
  final [text, answer, extras] = _draw(c).split('|');
  final parts = answer.split('+');
  final items = c.shuffled([
    for (final (i, part) in parts.indexed)
      DragItem(Visual.parse(part.trim()), i),
    for (final extra in extras.split(','))
      DragItem(Visual.parse(extra.trim()), null),
  ]);
  return DragQuestion(
    key: text,
    text: text,
    say: text,
    solution: parts.map((p) => Visual.parse(p.trim()).label).join(' + '),
    single: true,
    items: items,
    zones: [
      for (var i = 0; i < parts.length; i++)
        DragZone(parts.length == 1 ? '' : '${i + 1}'),
    ],
  );
}

/// Texte où l'on touche les mots qui répondent :
/// `Le chat dort sous {la table}.|Où dort le chat ?`.
Question _text(GenContext c) {
  final [source, question] = _draw(c).split('|');
  final words = <String>[];
  final target = <int>{};
  var inside = false;
  for (final raw in source.split(' ')) {
    if (raw.contains('{')) inside = true;
    if (inside) target.add(words.length);
    if (raw.contains('}')) inside = false;
    words.add(raw.replaceAll(RegExp('[{}]'), ''));
  }
  return TextQuestion(
    key: source + question,
    text: question,
    say: question,
    solution: [for (final i in target.toList()..sort()) words[i]]
        .join(' ')
        .replaceAll(RegExp(r'[.,!?;:]+$'), '')
        .trim(),
    words: words,
    target: target,
    tolerance: c.i('tolerance', 1),
  );
}

/// Texte suivi de questions : `{"texte": …, "questions": ["q|bonne|leurre"]}`.
/// Avec `suivi`, les questions d'un même texte se suivent. Avec `dire`, le texte
/// n'est pas affiché : c'est une histoire à écouter.
Question _passageChoice(GenContext c) {
  final all = [
    for (final raw in c.questions)
      for (final question in ((raw as Map)['questions'] as List))
        (raw['texte'] as String, question as String),
  ];
  final int index;
  if (c.b('suivi')) {
    // La série commence au début d'un texte, choisi une fois pour toutes.
    final starts = [
      for (var i = 0; i < all.length; i++)
        if (i == 0 || all[i].$1 != all[i - 1].$1) i,
    ];
    index = (starts[c.seriesSeed % starts.length] + c.index) % all.length;
  } else {
    index = c.random.nextInt(all.length);
  }
  final (passage, line) = all[index];
  final parts = line.split('|');
  final told = c.b('dire');
  return c.choice(
    key: '$passage$line',
    passage: told ? null : passage,
    text: parts.first,
    say: told ? '$passage<pause:600>${parts.first}' : parts.first,
    right: Visual.parse(parts[1]),
    wrong: parts.skip(2).map(Visual.parse).toList(),
    stacked: parts.skip(1).any((value) => value.length > 14),
  );
}

/// Problème à trous : `énoncé avec {a}|expression|a:3-9,b:2-6|unité|condition`.
/// `a:2-9*10` tire un multiple de 10. L'unité `€` accepte des centimes. La
/// condition, par exemple `a-b`, doit être strictement positive.
Question _problem(GenContext c) {
  final parts = _draw(c).split('|');
  final [text, formula, ranges, ...rest] = parts;
  final unit = rest.isEmpty ? '' : rest.first;
  final condition = rest.length > 1 ? rest[1] : '';
  for (var attempt = 0; attempt < 400; attempt++) {
    final variables = <String, num>{};
    for (final range in ranges.split(',')) {
      final match = RegExp(r'^\s*([a-z]):(\d+)-(\d+)(?:\*([\d.]+))?\s*$')
          .firstMatch(range);
      if (match == null) throw FormatException('Intervalle mal formé', range);
      final factor = num.parse(match[4] ?? '1');
      final value = c.between(int.parse(match[2]!), int.parse(match[3]!));
      variables[match[1]!] = double.parse((value * factor).toStringAsFixed(3));
    }
    final answer = evaluate(formula, variables);
    final rounded = double.parse(answer.toStringAsFixed(3));
    final decimals = c.b('decimal') ? 100 : 1;
    final whole = (rounded * decimals - (rounded * decimals).round()).abs();
    if (rounded <= 0 || whole > 1e-6) continue;
    if (condition.isNotEmpty &&
        condition.split('&').any((e) => evaluate(e, variables) <= 0)) {
      continue;
    }
    final filled = text.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) {
      final value = double.parse(evaluate(m[1]!, variables).toStringAsFixed(3));
      // « 2,50 € », mais « 2,5 kg ».
      final euros = text.substring(m.end).trimLeft().startsWith('€');
      return euros && value != value.roundToDouble()
          ? formatEuros((value * 100).round()).replaceFirst(' €', '')
          : formatNumber(value);
    });
    return PadQuestion(
      key: filled,
      text: filled,
      say: filled,
      solution: unit == '€'
          ? formatEuros((rounded * 100).round())
          : '${formatNumber(rounded)}${unit.isEmpty ? '' : ' $unit'}',
      answers: [rounded],
      decimal: c.b('decimal'),
      unit: unit,
    );
  }
  throw StateError('Aucun tirage possible : $text');
}
