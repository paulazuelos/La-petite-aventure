import 'dart:math';

import '../french_numbers.dart';
import '../question.dart';
import '../visual.dart';
import 'bank_generators.dart';
import 'context.dart';

final Map<String, Generator> calculationGenerators = {
  'cache-cache': _hidden,
  'ailes': _wings,
  'boite': _box,
  'partage': _share,
  'groupes': _groups,
  'barres': _bars,
  'rectangle': _rectangle,
  'memory-tables': _tables,
  'cible': _target,
  'methode': _method,
  'pyramide': _pyramid,
  'carre-magique': _magicSquare,
  'regle-machine': _machineRule,
  'addition-posee': _writtenAddition,
  'soustraction-posee': _writtenSubtraction,
  'multiplication-posee': _writtenMultiplication,
  'division-posee': _writtenDivision,
};

const _animals = ['poussin', 'lapin', 'souris', 'grenouille', 'chat', 'poule'];

ChoiceQuestion _numbers(
  GenContext c, {
  required String key,
  required int answer,
  String text = '',
  String say = '',
  Visual? visual,
  int min = 0,
}) => c.textChoice(
  key: key,
  text: text,
  say: say,
  visual: visual,
  right: '$answer',
  wrong: c
      .near(answer, c.i('choix', 3) - 1, min: min, spread: 1)
      .map((v) => '$v'),
);

Question _hidden(GenContext c) {
  final total = c.between(c.i('min', 2), c.i('max'));
  final visible = c.between(1, total - 1);
  return _numbers(
    c,
    key: '$total-$visible',
    answer: total - visible,
    text: '$total en tout',
    say: 'Il y a $total poussins en tout. Tu en vois $visible.',
    visual: HiddenVisual('poussin', visible),
  );
}

Question _wings(GenContext c) {
  final n = c.between(c.i('min', 1), c.i('max'));
  if (c.b('moitie')) {
    return _numbers(
      c,
      key: 'moitié$n',
      answer: n,
      text: '${2 * n} points en tout. Combien sur une aile ?',
      say: 'Il y a ${2 * n} points en tout. Combien sur une seule aile ?',
      min: 1,
    );
  }
  return _numbers(
    c,
    key: '$n',
    answer: 2 * n,
    say: '$n points, et encore $n points.',
    visual: RowVisual([DiceVisual(n), DiceVisual(n)]),
    min: 1,
  );
}

Question _box(GenContext c) {
  final modes = c.strings('modes');
  final mode = c.pick(modes);
  final max = c.i('max');
  final change = c.i('pas_max', 3);
  final animal = c.pick(_animals);
  switch (mode) {
    case 'enleve':
      final start = c.between(2, max);
      final gone = c.between(1, min(change, start - 1));
      return _numbers(
        c,
        key: '-$start-$gone$animal',
        answer: start - gone,
        text: '$start − $gone',
        say:
            'Il y en a $start dans la boîte. $gone s’en ${gone > 1 ? 'vont' : 'va'}. '
            'Combien en reste-t-il ?',
        visual: RowVisual([
          ObjectsVisual(animal, start, perRow: 4),
          TextVisual('− $gone'),
        ]),
      );
    case 'trouve':
      final start = c.between(1, max - 1);
      final end = c.between(start + 1, max);
      return _numbers(
        c,
        key: '?$start-$end',
        answer: end - start,
        text: '$start, puis $end',
        say:
            'Il y en avait $start. Maintenant, il y en a $end. '
            'Combien sont entrés ?',
        visual: RowVisual([
          ObjectsVisual(animal, start, perRow: 4),
          const TextVisual('+ ?'),
        ]),
        min: 1,
      );
    default:
      final start = c.between(1, max - 1);
      final more = c.between(1, min(change, max - start));
      return _numbers(
        c,
        key: '+$start-$more$animal',
        answer: start + more,
        text: '$start + $more',
        say:
            'Il y en a $start dans la boîte. $more arrive${more > 1 ? 'nt' : ''}. '
            'Combien en tout ?',
        visual: RowVisual([
          ObjectsVisual(animal, start, perRow: 4),
          const TextVisual('+'),
          ObjectsVisual(animal, more, perRow: 4),
        ]),
        min: 1,
      );
  }
}

DragQuestion _fillZones(
  GenContext c, {
  required String key,
  required String text,
  required String image,
  required int total,
  required List<DragZone> zones,
  required String solution,
}) => DragQuestion(
  key: key,
  text: text,
  say: text,
  solution: solution,
  fill: true,
  items: [for (var i = 0; i < total; i++) DragItem(ImageVisual(image), 0)],
  zones: zones,
);

const _people = ['Léo', 'Mia', 'Zoé', 'Tom', 'Lina', 'Hugo'];

Question _share(GenContext c) {
  final children = c.i('enfants');
  final each = c.between(c.i('min', 1), c.i('max', 3));
  final rest = c.b('reste') ? c.between(1, children - 1) : 0;
  final total = children * each + rest;
  final image = c.pick(['gateau', 'biscuit', 'bonbon', 'fraise']);
  final names = c.shuffled(_people).take(children);
  return _fillZones(
    c,
    key: '$total-$children-$image',
    text: 'Partage entre $children enfants.',
    image: image,
    total: total,
    solution:
        '$each chacun${rest > 0 ? ', et il en reste $rest dans la boîte' : ''}',
    zones: [
      for (final name in names) DragZone(name, count: each),
      if (rest > 0) DragZone('Boîte', count: rest),
    ],
  );
}

Question _groups(GenContext c) {
  final share = c.b('partage') || (c.b('melange') && c.flip);
  final size = c.pick(c.ints('tailles'));
  final count = c.between(2, c.i('max', 4));
  if (share) {
    return _fillZones(
      c,
      key: 'p$size-$count',
      text:
          '${size * count} fraises pour $size enfants. Donne autant à chacun.',
      image: 'fraise',
      total: size * count,
      solution: '$count chacun',
      zones: [
        for (final name in c.shuffled(_people).take(size))
          DragZone(name, count: count),
      ],
    );
  }
  return _fillZones(
    c,
    key: 'g$size-$count',
    text: 'Fais des bouquets de $size fleurs.',
    image: 'fleur',
    total: size * count,
    solution: '$count bouquets de $size',
    zones: [
      for (var i = 1; i <= count; i++) DragZone('Bouquet $i', count: size),
    ],
  );
}

/// Schéma en barres : poser le bon nombre de barres.
Question _bars(GenContext c) {
  final times = c.between(2, 5);
  final value = c.between(2, 9);
  final [a, b] = c.shuffled(_people).take(2).toList();
  if (c.s('mode') == 'moins') {
    return DragQuestion(
      key: '$times/$value',
      text:
          '$a a ${times * value} €. $b en a $times fois moins. '
          'Mets la somme de $b.',
      say: '$a a ${times * value} euros. $b en a $times fois moins.',
      solution: '${times * value} ÷ $times = $value €',
      fill: true,
      items: [
        for (var i = 0; i < value + 3; i++)
          const DragItem(TextVisual('1 €'), 0),
      ],
      zones: [DragZone(b, count: value)],
    );
  }
  if (c.s('mode') == 'melange' && c.flip) {
    return DragQuestion(
      key: '+$times/$value',
      text:
          '$a a $value €. $b a $times € de plus. '
          'Complète la barre de $b.',
      say: '$a a $value euros. $b a $times euros de plus.',
      solution: '$value + $times = ${value + times} €',
      fill: true,
      items: [
        for (var i = 0; i < times + 3; i++)
          const DragItem(TextVisual('1 €'), 0),
      ],
      zones: [DragZone('$b : $value € + …', count: times)],
    );
  }
  return DragQuestion(
    key: '*$times/$value',
    text:
        '$a a $value €. $b en a $times fois plus. '
        'Pose les barres de $b.',
    say: '$a a $value euros. $b en a $times fois plus.',
    solution: '$times × $value = ${times * value} €',
    fill: true,
    items: [
      for (var i = 0; i < times + 2; i++) DragItem(TextVisual('$value €'), 0),
    ],
    zones: [DragZone(b, count: times)],
  );
}

Question _rectangle(GenContext c) {
  final a = c.ints('valeurs').isNotEmpty
      ? c.pick(c.ints('valeurs'))
      : c.between(c.i('min', 11), c.i('max', 19));
  final b = c.between(c.i('facteur_min', 2), c.i('facteur_max', 9));
  final (tens, units) = (a ~/ 10 * 10, a % 10);
  final help = '$tens × $b = ${tens * b} et $units × $b = ${units * b}';
  if (units == 0 || c.b('sans_etapes')) {
    return PadQuestion(
      key: '$a×$b',
      text: '$a × $b',
      solution: formatNumber(a * b),
      answers: [(a * b).toDouble()],
      help: units == 0 ? '${a ~/ 10} × $b = ${a ~/ 10 * b}, puis × 10' : help,
    );
  }
  return PadQuestion(
    key: '$a×$b',
    text: '$a × $b',
    solution: '${tens * b} + ${units * b} = ${a * b}',
    answers: [tens * b, units * b, a * b].map((v) => v.toDouble()).toList(),
    labels: ['$tens × $b', '$units × $b', 'En tout'],
  );
}

Question _tables(GenContext c) {
  final pairs = <int, String>{};
  while (pairs.length < 6) {
    final a = c.between(c.i('min', 2), c.i('max', 5));
    final b = c.between(2, 9);
    pairs.putIfAbsent(a * b, () => '$a × $b');
  }
  return matchQuestion(c, [
    for (final MapEntry(key: product, value: text) in pairs.entries)
      (TextVisual(text), TextVisual('$product')),
  ], memory: true);
}

Question _target(GenContext c) {
  switch (c.s('mode')) {
    case 'parentheses':
      while (true) {
        final a = c.between(2, 6), b = c.between(2, 9), d = c.between(2, 9);
        final right = a * (b + d);
        if (right == a * b + d) continue;
        final useRight = c.flip;
        return c.textChoice(
          key: '$a$b$d$useRight',
          text: '$a × $b + $d = ${useRight ? right : a * b + d}',
          instruction: 'Où sont les parenthèses ?',
          right: useRight ? '$a × ($b + $d)' : '($a × $b) + $d',
          wrong: [useRight ? '($a × $b) + $d' : '$a × ($b + $d)'],
          stacked: true,
        );
      }
    case 'quatre':
      while (true) {
        final n = [for (var i = 0; i < 4; i++) c.between(2, 9)];
        final [a, b, d, e] = n;
        final goal = (a + b) * d - e;
        final options = {
          '($a + $b) × $d − $e': goal,
          '$a + $b × $d − $e': a + b * d - e,
          '($a + $b) × ($d + $e)': (a + b) * (d + e),
          '$a × $b + $d × $e': a * b + d * e,
        };
        final wrong = options.entries.where((o) => o.value != goal).toList();
        if (wrong.length < 3 || goal > 100) continue;
        return c.textChoice(
          key: n.join('-'),
          text: 'Atteins $goal avec $a, $b, $d et $e.',
          right: options.keys.first,
          wrong: wrong.take(2).map((o) => o.key),
          stacked: true,
          solution: '${options.keys.first} = $goal',
        );
      }
    default:
      while (true) {
        final a = c.between(2, 9), b = c.between(2, 9), d = c.between(2, 6);
        final goal = (a + b) * d;
        if (goal == a + b * d || goal == a * d + b) continue;
        return c.textChoice(
          key: '$a$b$d',
          text: 'Quel calcul fait $goal ?',
          right: '($a + $b) × $d',
          wrong: ['$a + $b × $d', '$a × $d + $b'],
          stacked: true,
          solution: '($a + $b) × $d = $goal',
        );
      }
  }
}

Question _method(GenContext c) {
  switch (c.s('mode')) {
    case 'decomposer':
      final a = c.pick([12, 15, 25, 35, 45]);
      final b = c.pick([11, 12, 13]);
      return c.textChoice(
        key: '$a$b',
        text: '$a × $b',
        right: '$a × 10 + $a × ${b - 10}',
        wrong: ['$a × 10 + ${b - 10}', '$a × 10 × ${b - 10}'],
        stacked: true,
      );
    case 'courte':
      final tens = c.between(2, 10) * 10;
      final b = c.between(3, 9);
      return c.textChoice(
        key: '$tens$b',
        text: '${tens - 1} × $b',
        instruction: 'Quel est le chemin le plus court ?',
        right: '$tens × $b − $b',
        wrong: ['${tens - 10} × $b + 9 × $b', '$tens × $b − 1'],
        stacked: true,
      );
    default:
      while (true) {
        final units = c.between(1, 9);
        final a = c.between(1, 6) * 10 + units;
        final b = c.between(1, 6) * 10 + 10 - units;
        final d = c.between(11, 49);
        if ((a + d) % 10 == 0 || (b + d) % 10 == 0 || a == b) continue;
        return c.textChoice(
          key: '$a$d$b',
          text: '$a + $d + $b',
          instruction: 'Par quoi commencer pour aller vite ?',
          right: '$a + $b',
          wrong: ['$a + $d', '$d + $b'],
          solution: '$a + $b = ${a + b}, puis + $d',
        );
      }
  }
}

Question _pyramid(GenContext c) {
  if (c.i('etages', 2) == 2) {
    final a = c.between(5, 40), b = c.between(5, 40);
    final low = c.b('bas');
    return PadQuestion(
      key: '$a$b$low',
      visual: TableVisual([
        [low ? '${a + b}' : '_'],
        ['$a', low ? '_' : '$b'],
      ], pyramid: true),
      solution: low ? '$b' : '${a + b}',
      answers: [(low ? b : a + b).toDouble()],
      help: low ? '${a + b} − $a' : '$a + $b',
    );
  }
  final [a, b, d] = [for (var i = 0; i < 3; i++) c.between(2, 15)];
  if (c.b('bas')) {
    return PadQuestion(
      key: '$a$b$d',
      visual: TableVisual([
        ['${a + 2 * b + d}'],
        ['${a + b}', '①'],
        ['$a', '②', '③'],
      ], pyramid: true),
      labels: const ['①', '②', '③'],
      solution: '${b + d}, $b et $d',
      answers: [b + d, b, d].map((v) => v.toDouble()).toList(),
    );
  }
  return PadQuestion(
    key: '$a$b$d',
    visual: TableVisual([
      ['③'],
      ['①', '②'],
      ['$a', '$b', '$d'],
    ], pyramid: true),
    labels: const ['①', '②', '③'],
    solution: '${a + b}, ${b + d} et ${a + 2 * b + d}',
    answers: [a + b, b + d, a + 2 * b + d].map((v) => v.toDouble()).toList(),
  );
}

/// Les 8 carrés d'ordre 3 sont des rotations et des miroirs du même.
Question _magicSquare(GenContext c) {
  var square = [
    [2, 7, 6],
    [9, 5, 1],
    [4, 3, 8],
  ];
  for (var i = c.random.nextInt(4); i > 0; i--) {
    square = [
      for (var x = 0; x < 3; x++) [for (var y = 2; y >= 0; y--) square[y][x]],
    ];
  }
  if (c.flip) square = [for (final row in square) row.reversed.toList()];
  final shift = c.between(0, c.i('decalage', 5));
  final values = [
    for (final row in square) [for (final v in row) v + shift],
  ];
  final sum = 15 + 3 * shift;
  // Un ordre de remplissage où chaque trou se déduit des précédents.
  final holes = switch (c.i('trous', 1)) {
    1 => [(0, c.random.nextInt(3))],
    2 => [(0, 0), (1, 2)],
    _ => [(0, 2), (2, 0), (1, 0), (2, 1), (1, 2)],
  };
  const marks = ['①', '②', '③', '④', '⑤'];
  return PadQuestion(
    key: '$square$shift${holes.first}',
    text: 'Chaque ligne, colonne et diagonale fait $sum.',
    visual: TableVisual([
      for (final (y, row) in values.indexed)
        [
          for (final (x, v) in row.indexed)
            holes.contains((y, x))
                ? (holes.length == 1 ? '_' : marks[holes.indexOf((y, x))])
                : '$v',
        ],
    ]),
    labels: holes.length == 1 ? const [] : marks.sublist(0, holes.length),
    solution: [for (final (y, x) in holes) '${values[y][x]}'].join(', '),
    answers: [for (final (y, x) in holes) values[y][x].toDouble()],
  );
}

Question _machineRule(GenContext c) {
  while (true) {
    final (m, p) = (c.between(2, 5), c.between(1, 5));
    final a = c.between(2, 4), b = c.between(5, 9);
    String rule(int m, int p) => 'multiplier par $m, puis ajouter $p';
    int run(int m, int p, int x) => m * x + p;
    final wrong =
        <(int, int)>{
          (m + 1, p), (m, p + 1), if (m > 2) (m - 1, p + a), (m + 1, p + 1), //
        }.where(
          (r) =>
              run(r.$1, r.$2, a) != run(m, p, a) ||
              run(r.$1, r.$2, b) != run(m, p, b),
        );
    return c.textChoice(
      key: '$m$p$a$b',
      text: '$a → ${run(m, p, a)}     $b → ${run(m, p, b)}',
      say: 'Quelle est la règle de la machine ?',
      instruction: 'Trouve la règle de la machine.',
      right: rule(m, p),
      wrong: wrong.take(3).map((r) => rule(r.$1, r.$2)),
      stacked: true,
    );
  }
}

// ——— Opérations posées ———

/// Chiffres de [value], avec la virgule accrochée au chiffre des unités.
List<String> _digits(int value, int places, {int? minimum}) {
  final digits = '$value'.padLeft(max(places + 1, minimum ?? 0), '0').split('');
  if (places > 0) digits[digits.length - places - 1] += ',';
  return digits;
}

List<String> _alignRight(List<String> cells, int width) => [
  for (var i = cells.length; i < width; i++) '',
  ...cells,
];

String _plain(int value, int places) => formatNumber(value / pow(10, places));

Question _writtenAddition(GenContext c) {
  final count = c.i('nombres', 2);
  final places = c.i('decimales');
  final min = c.i('min'), max = c.i('max');
  while (true) {
    final values = [for (var i = 0; i < count; i++) c.between(min, max)];
    // Nombres de décimales différents : un entier et un nombre à une décimale.
    if (c.b('melange')) {
      values[0] = values[0] ~/ 100 * 100;
      values[1] = values[1] ~/ 10 * 10;
    }
    final sum = values.fold(0, (a, b) => a + b);
    final width = '$sum'.length;
    final carries = <int, int>{};
    var carry = 0;
    for (var p = 0; p < width; p++) {
      final column = values.fold(carry, (s, v) => s + v ~/ pow(10, p) % 10);
      carry = column ~/ 10;
      if (carry > 0 && p + 1 < width) carries[p + 1] = carry;
    }
    final wanted = c.s('retenue');
    if (wanted == 'non' && carries.isNotEmpty) continue;
    if (wanted == 'oui' && carries.isEmpty) continue;
    final columns = width + 1;
    final result = _alignRight(_digits(sum, places), columns);
    final resultRow = count + 1;
    final steps = <ColumnStep>[];
    for (var p = 0; p < width; p++) {
      final column = columns - 1 - p;
      final added = [
        if (carries[p] case final r?) '$r',
        for (final v in values)
          if (v ~/ pow(10, p) > 0 || p == 0) '${v ~/ pow(10, p) % 10}',
      ].join(' + ');
      steps.add(ColumnStep(resultRow, column, result[column], added));
      if (carries[p + 1] case final r?) {
        steps.add(ColumnStep(0, column - 1, '$r', 'Je retiens $r.'));
      }
    }
    return ColumnsQuestion(
      key: values.join('+'),
      text: values.map((v) => _plain(v, places)).join(' + '),
      solution: _plain(sum, places),
      grid: [
        List.filled(columns, ''),
        for (final (i, v) in values.indexed)
          _alignRight(_digits(v, places), columns)
            ..[0] = i == count - 1 ? '+' : '',
        List.filled(columns, ''),
      ],
      steps: steps,
      lines: {count},
      smallRows: const {0},
    );
  }
}

Question _writtenSubtraction(GenContext c) {
  final places = c.i('decimales');
  while (true) {
    var a = c.between(c.i('min'), c.i('max'));
    if (c.b('zeros')) a = a ~/ 1000 * 1000 + c.between(1, 9);
    final b = c.between(c.i('min') ~/ 3, a - 1);
    if (b < 10) continue;
    final width = '$a'.length;
    final borrows = <int>{};
    var borrow = 0;
    for (var p = 0; p < width; p++) {
      final top = a ~/ pow(10, p) % 10 - borrow;
      borrow = top < b ~/ pow(10, p) % 10 ? 1 : 0;
      if (borrow == 1) borrows.add(p);
    }
    final wanted = c.s('retenue');
    if (wanted == 'non' && borrows.isNotEmpty) continue;
    if (wanted == 'oui' && borrows.isEmpty) continue;
    if (wanted == 'une' && borrows.length != 1) continue;
    final columns = width + 1;
    final difference = a - b;
    final result = _alignRight(_digits(difference, places), columns);
    final steps = <ColumnStep>[];
    borrow = 0;
    for (var p = 0; p < width; p++) {
      final column = columns - 1 - p;
      if (result[column].isEmpty) break;
      final top = a ~/ pow(10, p) % 10, bottom = b ~/ pow(10, p) % 10;
      final lent = borrow == 1 ? ' (une dizaine a été prise)' : '';
      final value = top - borrow;
      final hint = value < bottom
          ? '$value est trop petit : je prends une dizaine. '
                '${value + 10} − $bottom$lent'
          : '$value − $bottom$lent';
      borrow = value < bottom ? 1 : 0;
      steps.add(ColumnStep(2, column, result[column], hint));
    }
    return ColumnsQuestion(
      key: '$a-$b',
      text: '${_plain(a, places)} − ${_plain(b, places)}',
      solution: _plain(difference, places),
      grid: [
        _alignRight(_digits(a, places), columns),
        _alignRight(_digits(b, places), columns)..[0] = '−',
        List.filled(columns, ''),
      ],
      steps: steps,
      lines: const {1},
    );
  }
}

Question _writtenMultiplication(GenContext c) {
  final places = c.i('decimales');
  final a = c.between(c.i('min'), c.i('max'));
  final b = c.between(c.i('facteur_min', 2), c.i('facteur_max', 9));
  final digits = '$b'.split('').reversed.map(int.parse).toList();
  if (a % 10 == 0 || digits.contains(0) || digits.contains(1)) {
    return _writtenMultiplication(c);
  }
  final product = a * b;
  final columns = '$product'.length + 1;
  final partial = digits.length > 1;
  final grid = [
    List.filled(columns, ''),
    _alignRight(_digits(a, places), columns),
    _alignRight('$b'.split(''), columns)..[0] = '×',
    for (var i = 0; i < (partial ? digits.length + 1 : 1); i++)
      List.filled(columns, ''),
  ];
  final steps = <ColumnStep>[];
  for (final (i, digit) in digits.indexed) {
    final line = a * digit * pow(10, i).toInt();
    final cells = _alignRight(
      partial ? '$line'.split('') : _digits(line, places),
      columns,
    );
    var carry = 0;
    for (var p = 0; p < '$line'.length; p++) {
      final column = columns - 1 - p;
      final source = p - i;
      final String hint;
      if (source < 0) {
        hint = 'Zéro de décalage : on multiplie par des dizaines.';
      } else if (a ~/ pow(10, source) == 0) {
        hint = 'J’écris la retenue.';
      } else {
        final figure = a ~/ pow(10, source) % 10;
        hint = '$digit × $figure${carry > 0 ? ' + $carry' : ''}';
        carry = (digit * figure + carry) ~/ 10;
      }
      steps.add(ColumnStep(3 + i, column, cells[column], hint));
    }
  }
  if (partial) {
    final result = _alignRight(_digits(product, places), columns);
    for (var column = columns - 1; column > 0; column--) {
      if (result[column].isEmpty) break;
      steps.add(
        ColumnStep(
          3 + digits.length,
          column,
          result[column],
          'J’additionne la colonne, sans oublier la retenue.',
        ),
      );
    }
  }
  return ColumnsQuestion(
    key: '$a×$b',
    text: '${_plain(a, places)} × $b',
    solution: _plain(product, places),
    grid: grid,
    steps: steps,
    lines: {2, if (partial) 2 + digits.length},
  );
}

Question _writtenDivision(GenContext c) {
  while (true) {
    final divisor = c.between(2, 9);
    final places = c.i('decimales');
    final dividendPlaces = c.i('decimales_dividende');
    final value = c.between(c.i('min'), c.i('max'));
    // Tout se calcule en entiers : `value` est complété par des zéros.
    final extra = places - dividendPlaces;
    final scaled = value * pow(10, extra).toInt();
    final rest = scaled % divisor;
    if (places == 0) {
      if (c.b('reste') != (rest != 0)) continue;
    } else if (rest != 0 || scaled ~/ divisor % 10 == 0) {
      continue;
    }
    final digits = '$scaled'.split('').map(int.parse).toList();
    if (digits.length <= places) continue;
    if (dividendPlaces > 0 && value % 10 == 0) continue;

    // Premier dividende partiel : un ou deux chiffres.
    var start = digits.first >= divisor ? 1 : 2;
    if (start > digits.length - places) continue;
    var part = int.parse(digits.take(start).join());
    final quotientLength = digits.length - start + 1;
    final left = digits.length + 1;
    final columns = left + quotientLength;
    final shownDigits = [
      for (final (i, d) in digits.indexed)
        i >= digits.length - extra ? '' : '$d',
    ];
    if (dividendPlaces > 0) {
      shownDigits[digits.length - places - 1] += ',';
    }
    final rows = <List<String>>[
      [
        ...shownDigits,
        '',
        '$divisor',
        for (var i = left + 1; i < columns; i++) '',
      ],
    ];
    final steps = <ColumnStep>[];
    for (var q = 0; q < quotientLength; q++) {
      final column = start - 1 + q;
      final digit = part ~/ divisor;
      final remainder = part % divisor;
      final comma = places > 0 && q == quotientLength - places - 1 ? ',' : '';
      steps.add(
        ColumnStep(
          1,
          left + q,
          '$digit$comma',
          'Dans $part, combien de fois $divisor ?',
        ),
      );
      steps.add(
        ColumnStep(
          q + 1,
          column,
          '$remainder',
          '$digit × $divisor = ${digit * divisor}. Il reste ?',
        ),
      );
      if (q + 1 < quotientLength) {
        final next = digits[column + 1];
        steps.add(
          ColumnStep(
            q + 1,
            column + 1,
            '$next',
            column + 1 >= digits.length - extra
                ? 'J’abaisse un zéro après la virgule.'
                : 'J’abaisse le $next.',
          ),
        );
        part = remainder * 10 + next;
      }
    }
    for (var r = 1; r <= quotientLength; r++) {
      rows.add(List.filled(columns, ''));
    }
    final quotient = scaled ~/ divisor;
    return ColumnsQuestion(
      key: '$value/$divisor',
      text: '${_plain(value, dividendPlaces)} ÷ $divisor',
      solution: '${_plain(quotient, places)}${rest > 0 ? ', reste $rest' : ''}',
      grid: rows,
      steps: steps,
      divider: left,
    );
  }
}
