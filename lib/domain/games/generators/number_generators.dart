import 'dart:math';

import '../french_numbers.dart';
import '../question.dart';
import '../visual.dart';
import 'bank_generators.dart';
import 'context.dart';

final Map<String, Generator> numberGenerators = {
  'compter': _count,
  'coup-d-oeil': _glance,
  'panier': _basket,
  'quantites': _quantities,
  'suite-nombres': _numberPath,
  'meme-nombre': _sameNumber,
  'escargots': _snails,
  'plus-grand': _greatest,
  'blocs': _blocks,
  'ranger': _sortNumbers,
  'ranger-fractions': _sortFractions,
  'droite': _numberLine,
  'droite-fraction': _fractionLine,
  'nombres-lettres': _numberWords,
  'signe': _sign,
  'multiples': _multiples,
  'diviseurs': _divisors,
  'pizza': _pizza,
  'pizza-calcul': _pizzaSum,
  'part-quantite': _fractionOf,
  'fractions': _fractions,
  'motif': _pattern,
};

const _countable = [
  'pomme', 'poire', 'ballon', 'fleur', 'etoile', 'poisson', 'papillon', //
  'voiture', 'fraise', 'cerise', 'banane', 'canard', 'abeille', 'bonbon',
];

Question _count(GenContext c) {
  final n = c.between(c.i('min', 1), c.i('max'));
  final image = c.pick(_countable);
  return CountQuestion(
    key: '$n$image',
    solution: '$n',
    objects: ObjectsVisual(
      image,
      n,
      scattered: c.b('desordre'),
      seed: c.random.nextInt(1 << 20),
      perRow: n > 6 ? 4 : 3,
    ),
    choices: ([n, ...c.near(n, 2, min: 1, spread: 1).take(2)]..sort()),
    countAloud: !c.b('silencieux'),
  );
}

Question _glance(GenContext c) {
  final n = c.between(1, c.i('max'));
  final scattered = c.b('desordre');
  final seed = c.random.nextInt(1 << 20);
  final wrong = c
      .shuffled([
        for (var i = 1; i <= c.i('max') + 1; i++)
          if (i != n) i,
      ])
      .take(c.i('choix', 3) - 1);
  return c.textChoice(
    // Peu de nombres possibles : la disposition compte aussi.
    key: '$n-$scattered-${seed % 7}',
    right: '$n',
    wrong: wrong.map((w) => '$w'),
    visual: DiceVisual(n, scattered: scattered, seed: seed),
    hideAfter: const Duration(seconds: 2),
  );
}

Question _basket(GenContext c) {
  final n = c.between(c.i('min', 1), c.i('max'));
  final image = c.pick(const [
    'pomme', 'poire', 'banane', 'fraise', 'orange', 'citron', 'cerise', //
  ]);
  final model = c.s('modele', 'nombre');
  final available = min(n + c.between(2, 3), 10);
  return DragQuestion(
    key: '$n$image',
    text: model == 'nombre' ? '$n' : '',
    visual: switch (model) {
      'de' => DiceVisual(n),
      'doigts' => FingersVisual(n),
      _ => null,
    },
    say: model == 'nombre' ? '$n' : '',
    solution: '$n',
    fill: true,
    items: [
      for (var i = 0; i < available; i++) DragItem(ImageVisual(image), 0),
    ],
    zones: [DragZone('Panier', count: n)],
  );
}

Question _quantities(GenContext c) {
  final small = c.between(c.i('petit_min', 1), c.i('petit_max'));
  final large = c.between(
    max(small + c.i('ecart', 1), c.i('grand_min')),
    c.i('grand_max'),
  );
  final image = c.pick(_countable);
  ObjectsVisual group(int n) =>
      ObjectsVisual(image, n, scattered: true, seed: c.random.nextInt(1 << 20));
  return c.choice(
    key: '$small-$large-$image',
    right: group(large),
    wrong: [group(small)],
    solution: '$large, c’est plus que $small',
  );
}

Question _numberPath(GenContext c) {
  final last = c.b('partout');
  final length = c.i('longueur', 3);
  final start = c.between(c.i('min', 1), c.i('max') - length + 1);
  final values = [for (var i = 0; i < length; i++) start + i];
  final hole = last ? c.random.nextInt(length) : length - 1;
  final answer = values[hole];
  final shown = [for (final (i, v) in values.indexed) i == hole ? '_' : '$v'];
  return c.textChoice(
    key: shown.join(),
    right: '$answer',
    wrong: c
        .near(answer, c.i('choix', 3) - 1, min: 0)
        .where((v) => !values.contains(v) || length < 4)
        .map((v) => '$v'),
    text: shown.join('   '),
    say: shown.join(', '),
    solution: '$answer',
  );
}

Question _sameNumber(GenContext c) {
  final n = c.between(1, c.i('max'));
  Visual draw(String kind, int value) => switch (kind) {
    'points' => DiceVisual(value),
    'doigts' => FingersVisual(value),
    _ => TextVisual('$value'),
  };
  final kinds = c.shuffled(c.strings('formes'));
  final wrong = c
      .shuffled([
        for (var i = 1; i <= c.i('max') + 1; i++)
          if (i != n) i,
      ])
      .take(2);
  return c.choice(
    key: '$n${kinds.first}${kinds[1]}',
    visual: draw(kinds.first, n),
    right: draw(kinds[1], n),
    wrong: [for (final w in wrong) draw(kinds[1], w)],
    solution: '$n',
  );
}

Question _snails(GenContext c) {
  final count = c.i('max');
  final toRight = c.flip;
  if (c.b('depassement')) {
    final rank = c.between(2, count - 1);
    return c.textChoice(
      key: 'double$rank',
      text:
          'Le ${ordinal(rank)} double le ${ordinal(rank - 1)}. '
          'Il est maintenant…',
      say:
          'Le ${ordinalInWords(rank)} double le ${ordinalInWords(rank - 1)}. '
          'Il est maintenant…',
      visual: RowVisual([for (var i = count; i >= 1; i--) SnailVisual(i)]),
      right: ordinal(rank - 1),
      wrong: [ordinal(rank), ordinal(rank == 2 ? 3 : rank - 2)],
      instruction: 'Où est-il après la course ?',
    );
  }
  final rank = c.b('extremes') ? c.pick([1, count]) : c.between(1, count);
  final name = rank == count && c.b('extremes')
      ? 'dernier'
      : ordinalInWords(rank);
  final order = [for (var i = 1; i <= count; i++) i];
  final shown = toRight ? order.reversed.toList() : order;
  return ChoiceQuestion(
    key: '$rank$toRight$count${c.b('extremes') ? c.index : ''}',
    text: 'Le $name',
    say: 'Touche le $name.',
    solution: 'le $name',
    choices: [for (final r in shown) SnailVisual(r, toRight: toRight)],
    answers: {shown.indexOf(rank)},
    choiceSpeech: [for (final r in shown) ordinalInWords(r)],
  );
}

Question _greatest(GenContext c) {
  final max = c.i('max', 10);
  final count = c.i('nombre', 2);
  final gap = c.i('ecart');
  final least = c.b('petit');
  late List<int> values;
  do {
    values = c
        .shuffled([for (var i = 0; i <= max; i++) i])
        .take(count)
        .toList();
  } while ((gap > 1 && (values[0] - values[1]).abs() < gap) ||
      (gap == 1 && (values[0] - values[1]).abs() != 1));
  final right = values.reduce((a, b) => (least ? a < b : a > b) ? a : b);
  return c.textChoice(
    key: ([...values]..sort()).join('-'),
    right: '$right',
    wrong: values.where((v) => v != right).map((v) => '$v'),
    instruction: least
        ? 'Touche le plus petit nombre.'
        : 'Touche le plus grand nombre.',
  );
}

/// Barres et cubes, à écrire en chiffres.
Question _blocks(GenContext c) {
  final n = c.between(c.i('min', 11), c.i('max'));
  final (h, t, u) = (n ~/ 100, n ~/ 10 % 10, n % 10);
  return PadQuestion(
    key: '$n',
    visual: BlocksVisual(h, t, u),
    text: [
      if (h > 0) '$h centaine${h > 1 ? 's' : ''}',
      if (t > 0) '$t dizaine${t > 1 ? 's' : ''}',
      if (u > 0) '$u unité${u > 1 ? 's' : ''}',
    ].join(', '),
    solution: formatNumber(n),
    answers: [n.toDouble()],
    help: [if (h > 0) '${h * 100}', '${t * 10}', '$u'].join(' + '),
  );
}

OrderQuestion orderQuestion(
  GenContext c,
  List<(String, double)> values, {
  bool descending = false,
}) {
  final sorted = [...values]
    ..sort((a, b) => descending ? b.$2.compareTo(a.$2) : a.$2.compareTo(b.$2));
  var shown = c.shuffled(values);
  while (shown.map((v) => v.$1).join() == sorted.map((v) => v.$1).join()) {
    shown = c.shuffled(values);
  }
  return OrderQuestion(
    key: sorted.map((v) => v.$1).join(' '),
    instruction: descending
        ? 'Range du plus grand au plus petit.'
        : 'Range du plus petit au plus grand.',
    solution: sorted.map((v) => v.$1).join(descending ? ' > ' : ' < '),
    items: [for (final v in shown) TextVisual(v.$1)],
    orders: [
      [for (final v in sorted) shown.indexOf(v)],
    ],
  );
}

Question _sortNumbers(GenContext c) {
  final count = c.i('nombre', 3);
  final places = c.i('decimales');
  final values = <double>{};
  if (c.b('memes_chiffres')) {
    // Mêmes chiffres dans un autre ordre : seule leur place compte.
    final digits = c.shuffled([1, 2, 3, 4, 5, 6, 7, 8, 9]).take(3).toList()
      ..add(c.pick([0, 5]));
    while (values.length < count) {
      final order = c.shuffled(digits);
      if (order.first != 0) values.add(double.parse(order.join()));
    }
  } else if (c.b('inverses')) {
    final a = c.between(1, 8);
    final b = c.between(a + 1, 9);
    values.addAll([a * 10.0 + b, b * 10.0 + a, a * 11.0, b * 11.0]);
    while (values.length < count) {
      values.add(c.between(10, 99).toDouble());
    }
  } else if (places > 0) {
    final whole = c.between(0, 9);
    final mixed = c.b('longueurs_melangees');
    while (values.length < count) {
      final p = mixed ? 1 + values.length % places : places;
      final scale = pow(10, p).toInt();
      final value = whole + c.between(1, scale - 1) / scale;
      // « 3,50 » s'écrirait « 3,5 » : on garde le nombre de chiffres voulu.
      if ((value * scale).round() % 10 != 0) values.add(value);
    }
  } else {
    while (values.length < count) {
      values.add(c.between(c.i('min'), c.i('max')).toDouble());
    }
  }
  return orderQuestion(c, [
    for (final v in values) (formatNumber(v), v),
  ], descending: c.b('decroissant'));
}

Question _sortFractions(GenContext c) {
  final values = <(String, double)>[];
  final count = c.i('nombre', 3);
  final mixed = c.b('melange');
  for (var tries = 0; values.length < count && tries < 500; tries++) {
    final (String, double) value;
    if (mixed && values.length.isEven) {
      final hundredths = c.between(5, 95);
      value = (formatNumber(hundredths / 100), hundredths / 100);
    } else {
      final d = c.pick([2, 3, 4, 5, 6, 8, 10]);
      final n = c.between(1, d - 1);
      if (n.gcd(d) != 1) continue;
      value = ('$n/$d', n / d);
    }
    if (values.every((v) => (v.$2 - value.$2).abs() > .02)) values.add(value);
  }
  return orderQuestion(c, values);
}

Question _numberLine(GenContext c) {
  final max = c.i('max');
  final every = c.i('numeros', 1);
  final target = c.between(1, max - 1);
  // « Les bouts de trait » : la règle part de zéro.
  final ruler = c.b('regle');
  return NumberLineQuestion(
    key: '$target',
    text: ruler ? 'Un trait de $target cm part de 0. Où finit-il ?' : '$target',
    say: ruler
        ? 'Un trait de $target centimètres part de zéro. Où finit-il ?'
        : 'Place $target.',
    solution: ruler ? '$target cm' : '$target',
    min: 0,
    max: max.toDouble(),
    step: 1,
    target: target.toDouble(),
    labels: {for (var v = 0; v <= max; v += every) v.toDouble(): '$v'},
  );
}

Question _fractionLine(GenContext c) {
  if (c.b('decimal')) {
    final whole = c.between(0, 8);
    final hundredths = c.between(1, 99);
    final value = whole + hundredths / 100;
    final written = c.flip
        ? formatNumber(value)
        : '${whole * 100 + hundredths}/100';
    return NumberLineQuestion(
      key: '$value',
      text: written,
      solution: '$written, entre $whole et ${whole + 1}',
      min: whole.toDouble(),
      max: whole + 1.0,
      step: .05,
      target: value,
      labels: {
        for (var i = 0; i <= 10; i += 2)
          whole + i / 10: formatNumber(whole + i / 10),
      },
    );
  }
  final d = c.pick(c.ints('denominateurs'));
  final max = c.i('max', 2);
  final n = c.between(1, max * d - 1);
  return NumberLineQuestion(
    key: '$n/$d',
    text: '$n/$d',
    solution: '$n/$d',
    min: 0,
    max: max.toDouble(),
    step: 1 / d,
    target: n / d,
    labels: {for (var v = 0; v <= max; v++) v.toDouble(): '$v'},
  );
}

Question _numberWords(GenContext c) {
  final values = <int>{};
  while (values.length < 4) {
    var n = c.between(c.i('min', 20), c.i('max'));
    if (c.b('dizaines_difficiles')) {
      n = n ~/ 100 * 100 + c.pick<int>([70, 80, 90]) + c.between(1, 9);
    }
    if (c.b('zeros')) {
      // Un seul chiffre non nul par tranche : ce sont les zéros qui piègent.
      n =
          c.between(1, 9) * pow(10, '$n'.length - 1).toInt() +
          c.between(1, 9) * pow(10, c.between(0, '$n'.length - 2)).toInt();
    } else if (c.b('ronds') && n > 1000) {
      n -= n % 10;
    }
    values.add(n);
  }
  return matchQuestion(c, [
    for (final n in values)
      (TextVisual(formatNumber(n)), TextVisual(numberInWords(n))),
  ]);
}

Question _sign(GenContext c) {
  final max = c.i('max');
  final min = c.i('min', 10);
  var a = c.between(min, max);
  int b;
  var left = formatNumber(a);
  if (c.random.nextInt(8) == 0) {
    b = a;
    left = '${formatNumber(a - a % 10)} + ${a % 10}';
  } else if (c.b('proches')) {
    if (c.flip) a = a ~/ 100 * 100;
    b = a + c.pick([-1, 1, 10, -10]);
    left = formatNumber(a);
  } else {
    // Mêmes chiffres inversés une fois sur deux.
    final reversed = int.parse('$a'.split('').reversed.join());
    b = c.flip && reversed >= min ? reversed : c.between(min, max);
  }
  final right = a < b ? '<' : (a > b ? '>' : '=');
  return c.textChoice(
    key: '$left$b',
    text: '$left  _  ${formatNumber(b)}',
    right: right,
    wrong: const [],
    keepOrder: const ['<', '=', '>'],
    solution: '$left $right ${formatNumber(b)}',
  );
}

Question _multiples(GenContext c) {
  final of = c.b('ensemble') ? c.ints('de') : [c.pick(c.ints('de'))];
  bool fits(int n) => of.every((d) => n % d == 0);
  final max = c.i('max', 100);
  final all = [for (var n = of.first; n <= max; n++) n];
  final right = c.shuffled(all.where(fits)).take(c.between(3, 4)).toList();
  final wrong = c
      .shuffled(
        all.where(
          (n) =>
              !fits(n) &&
              (of.length == 1 || of.any((d) => n % d == 0) || c.flip),
        ),
      )
      .take(8 - right.length);
  final shown = c.shuffled([...right, ...wrong]);
  final name = 'Multiples de ${of.join(' et de ')}';
  return ChoiceQuestion(
    key: '$name${right.join()}',
    text: name,
    say: name,
    solution: (right..sort()).join(', '),
    multiple: true,
    choices: [for (final n in shown) TextVisual('$n')],
    answers: {for (final n in right) shown.indexOf(n)},
  );
}

Question _divisors(GenContext c) {
  List<int> divisors(int n) => [
    for (var d = 1; d <= n; d++)
      if (n % d == 0) d,
  ];
  late String name;
  late List<int> right;
  late int top;
  if (c.b('communs')) {
    final [a, b] = c.pick(const [
      [12, 18], [8, 12], [20, 30], [16, 24], [15, 30], [10, 25], [18, 27], //
      [14, 21], [24, 30], [9, 15], [12, 20], [6, 15],
    ]);
    name = 'Diviseurs communs à $a et $b';
    right = divisors(a).toSet().intersection(divisors(b).toSet()).toList();
    top = a;
  } else {
    top = c.pick(const [6, 8, 10, 12, 14, 15, 16, 18, 20, 21, 24, 27, 28, 30]);
    name = 'Tous les diviseurs de $top';
    right = divisors(top);
  }
  final wrong = c
      .shuffled([
        for (var n = 2; n <= max(top, 12); n++)
          if (!right.contains(n)) n,
      ])
      .take(max(3, 8 - right.length));
  final shown = [...right, ...wrong]..sort();
  return ChoiceQuestion(
    key: name,
    text: name,
    say: name,
    solution: right.join(', '),
    multiple: true,
    choices: [for (final n in shown) TextVisual('$n')],
    answers: {for (final n in right) shown.indexOf(n)},
  );
}

const _fractionNames = {
  2: 'demi', 3: 'tiers', 4: 'quart', 5: 'cinquième', 6: 'sixième', //
  8: 'huitième', 10: 'dixième',
};

DragQuestion _parts(
  GenContext c,
  String text,
  int n,
  int d, {
  String say = '',
}) => DragQuestion(
  key: text,
  text: text,
  say: say,
  solution: '$n/$d',
  fill: true,
  items: [
    for (var i = 0; i < d; i++) DragItem(FractionVisual(1, d, pie: true), 0),
  ],
  zones: [
    DragZone('Assiette', count: n, visual: FractionVisual(0, d, pie: true)),
  ],
);

Question _pizza(GenContext c) {
  final d = c.pick(c.ints('denominateurs'));
  final n = c.b('plusieurs') ? c.between(2, d - 1) : 1;
  final name = _fractionNames[d]!;
  final words = n == 1
      ? (d == 2 ? 'la moitié' : 'un $name')
      : '${numberInWords(n)} $name${name.endsWith('s') ? '' : 's'}';
  return _parts(c, '$words  ($n/$d)', n, d, say: words);
}

Question _pizzaSum(GenContext c) {
  switch (c.s('mode')) {
    case 'un':
      final d = c.pick([3, 4, 5, 6, 8]);
      final a = c.between(1, d - 1);
      return _parts(c, '$a/$d + ${d - a}/$d', d, d);
    case 'multiple':
      final small = c.pick([2, 3, 4]);
      final d = small * 2;
      final b = c.between(1, d - 2 - 1);
      return _parts(c, '1/$small + $b/$d', 2 + b, d);
    default:
      final d = c.pick([4, 5, 6, 8, 10]);
      final a = c.between(2, d - 1);
      final b = c.between(1, a - 1);
      if (c.flip && a + b <= d) return _parts(c, '$a/$d + $b/$d', a + b, d);
      return _parts(c, '$a/$d − $b/$d', a - b, d);
  }
}

Question _fractionOf(GenContext c) {
  if (c.b('mesures')) {
    final n = c.between(1, 9);
    final (whole, unit, factor, small) = c.pick(const [
      (1, 'm', 100, 'cm'), (2, 'm', 100, 'cm'), (3, 'm', 100, 'cm'), //
      (1, 'kg', 1000, 'g'), (2, 'kg', 1000, 'g'), (1, 'L', 100, 'cL'),
      (2, 'L', 100, 'cL'), (5, 'km', 1000, 'm'),
    ]);
    final answer = whole * factor * n ~/ 10;
    return PadQuestion(
      key: '$n$whole$unit',
      text: '$n/10 de $whole $unit = _ $small',
      solution: '${formatNumber(answer)} $small',
      answers: [answer.toDouble()],
      unit: small,
      visual: FractionVisual(n, 10),
      help: '1/10 de $whole $unit = ${whole * factor ~/ 10} $small',
    );
  }
  final d = c.pick(c.ints('denominateurs'));
  final n = c.b('plusieurs') ? c.between(2, max(2, d - 1)) : 1;
  final share = c.between(2, 9);
  return PadQuestion(
    key: '$n/$d$share',
    text: '$n/$d de ${d * share}',
    solution: '${n * share}',
    answers: [(n * share).toDouble()],
    visual: FractionVisual(n, d),
    help: '1/$d de ${d * share} = $share',
  );
}

/// Comparer, ajouter ou égaler des fractions, avec les erreurs courantes.
Question _fractions(GenContext c) {
  Set<String> clean(Iterable<String> wrong, double right) => {
    for (final w in wrong)
      if ((_value(w) - right).abs() > 1e-9 && !w.startsWith('0/')) w,
  };
  Question ask(
    String text,
    int n,
    int d,
    List<String> wrong, {
    Visual? visual,
  }) {
    final options = clean([
      ...wrong,
      '${n + 1}/$d',
      '${n - 1}/$d',
      '$n/${d + 1}',
    ], n / d).take(2);
    return c.textChoice(
      key: text,
      text: text,
      visual: visual,
      right: '$n/$d',
      wrong: options,
    );
  }

  final d = c.pick(
    c.ints('denominateurs').isEmpty
        ? [3, 4, 5, 6, 8, 10]
        : c.ints('denominateurs'),
  );
  switch (c.s('mode')) {
    case 'comparer':
      final a = c.between(1, d - 1);
      var b = c.between(1, d);
      if (a == b) b = a == d ? a - 1 : a + 1;
      final (big, small) = a > b ? (a, b) : (b, a);
      return c.choice(
        key: '$big/$small/$d',
        text: 'La plus grande ?',
        say: 'Touche la plus grande.',
        visual: c.b('sans_dessin')
            ? null
            : RowVisual([FractionVisual(small, d), FractionVisual(big, d)]),
        right: TextVisual('$big/$d'),
        wrong: [TextVisual('$small/$d')],
      );
    case 'egale':
      final k = c.pick(c.ints('facteurs'));
      final n = c.between(1, d - 1);
      final right = '${n * k}/${d * k}';
      return c.textChoice(
        key: '$n/$d$k',
        text: '$n/$d = ?',
        visual: FractionVisual(n, d),
        right: right,
        wrong: c
            .shuffled(
              clean([
                '$n/${d * k}',
                '${n + k}/${d + k}',
                '${n * k}/${d * k + 1}',
                '${n * k + 1}/${d * k}',
              ], n / d),
            )
            .take(2),
      );
    case 'completer':
      final k = c.between(2, 4);
      final n = c.between(1, d - 1);
      return c.textChoice(
        key: '$n/$d$k',
        text: '$n/$d = _/${d * k}',
        right: '${n * k}',
        wrong: {
          n + d * k - d,
          n * k + 1,
          n * k - 1,
          n + k,
        }.where((w) => w != n * k && w > 0).take(2).map((w) => '$w'),
      );
    case 'entier':
      final whole = c.between(1, 4);
      final n = c.between(1, d - 1);
      return ask('$whole + $n/$d', whole * d + n, d, [
        '${whole + n}/$d',
        '${whole * n}/$d',
      ]);
    case 'multiple':
      final small = c.pick([2, 3, 4, 5]);
      final k = c.pick([2, 3]);
      final big = small * k;
      final b = c.between(1, big - k);
      return ask('1/$small + $b/$big', k + b, big, [
        '${1 + b}/${small + big}',
        '${1 + b}/$big',
      ]);
    default:
      final a = c.between(1, d - 2);
      final b = c.between(1, d - a);
      return ask(
        '$a/$d + $b/$d',
        a + b,
        d,
        ['${a + b}/${2 * d}', '${(a - b).abs()}/$d'],
        visual: c.b('sans_dessin')
            ? null
            : RowVisual([FractionVisual(a, d), FractionVisual(b, d)]),
      );
  }
}

double _value(String fraction) {
  final [n, d] = fraction.split('/').map(int.parse).toList();
  return n / d;
}

/// Suites de motifs. `motif` : `AB`, `AAB`, `ABC`, `ABCC`, `ABB`…
Question _pattern(GenContext c) {
  final motif = c.pick(c.strings('motifs')).split('');
  final letters = motif.toSet().toList();
  final all = <Visual>[
    ...switch (c.s('elements')) {
      'couleurs' => [
        for (final i in c.shuffled([0, 1, 2, 3]))
          ShapeVisual('disque', color: i),
      ],
      'formes' => [
        for (final (i, kind) in c.shuffled([
          'disque',
          'carre',
          'triangle',
          'rectangle',
        ]).indexed)
          ShapeVisual(kind, color: i),
      ],
      _ => [
        for (final name in c.shuffled(const [
          'chat', 'chien', 'lune', 'soleil', 'etoile', 'fleur', 'feuille', //
          'abeille', 'pomme', 'poire', 'banane', 'poisson',
        ]))
          ImageVisual(name),
      ],
    },
  ];
  Visual of(String letter) => all[letters.indexOf(letter)];
  String name(Visual v) => v is ShapeVisual ? '${v.kind}${v.color}' : v.label;
  final key = '${motif.join()}${letters.map((l) => name(of(l))).join()}';

  if (c.b('meme_motif')) {
    // Reconnaître le même motif avec d'autres objets.
    final others = c.shuffled(const [
      'lapin', 'vache', 'lion', 'velo', 'avion', 'ballon', 'livre', 'cle', //
    ]);
    RowVisual row(List<String> pattern) {
      final set = pattern.toSet().toList();
      return RowVisual([
        for (final l in pattern) ImageVisual(others[set.indexOf(l)]),
      ]);
    }

    final wrong = [
      ['A', 'B', 'A'], ['A', 'A', 'B'], ['A', 'B', 'B'], ['A', 'B', 'C'], //
    ].where((p) => p.join() != motif.join());
    return c.choice(
      key: key,
      visual: RowVisual([for (final l in motif) of(l)]),
      instruction: 'Trouve la suite faite de la même façon.',
      right: row(motif),
      wrong: [for (final p in c.shuffled(wrong).take(2)) row(p)],
      stacked: true,
      solution: 'la même suite, avec d’autres objets',
    );
  }
  if (c.b('morceau')) {
    final right = RowVisual([for (final l in motif) of(l)]);
    final short = RowVisual(right.children.sublist(0, motif.length - 1));
    final turned = RowVisual(right.children.reversed.toList());
    return c.choice(
      key: key,
      visual: RowVisual([...right.children, ...right.children]),
      right: right,
      wrong: [short, if (turned.label != right.label) turned],
      stacked: true,
      solution: 'ce morceau se répète',
    );
  }
  final repeated = [
    for (var i = 0; i < c.i('repetitions', 2); i++) ...motif,
    if (!c.b('milieu')) motif.first,
  ];
  // Le trou laisse toujours un motif complet visible avant lui.
  final hole = c.b('milieu')
      ? c.between(1, repeated.length - 2)
      : c.b('dernier')
      ? repeated.length - 2
      : repeated.length - 1;
  final shown = repeated.sublist(0, c.b('milieu') ? null : hole + 1);
  final right = of(shown[hole]);
  final wrong = [
    for (final l in letters)
      if (l != shown[hole]) of(l),
    if (letters.length < 3) all[letters.length],
  ].take(c.i('choix', 3) - 1).toList();
  final choices = c.shuffled([right, ...wrong]);
  return ChoiceQuestion(
    key: '$key$hole',
    visual: RowVisual([
      for (final (i, l) in shown.indexed)
        i == hole ? const TextVisual('?') : of(l),
    ]),
    solution: right.label,
    choices: choices,
    answers: {choices.indexOf(right)},
  );
}
