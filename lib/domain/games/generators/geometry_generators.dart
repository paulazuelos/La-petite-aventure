import 'dart:math';

import '../question.dart';
import '../visual.dart';
import 'context.dart';

final Map<String, Generator> geometryGenerators = {
  'tri-formes': _sortShapes,
  'puzzle': _puzzle,
  'figure': _findShape,
  'cotes': _sides,
  'angle-droit': _rightAngle,
  'angles-droits': _countRightAngles,
  'comparer-angle': _compareAngle,
  'estimer-angle': _estimateAngle,
  'ranger-angles': _orderAngles,
  'droites': _lines,
  'cercle': _circle,
  'patron-cube': _cubeNet,
  'face-opposee': _oppositeFace,
  'patron-solide': _solidNet,
  'robot': _robot,
  'programme': _program,
  'alignes': _aligned,
  'intrus-aligne': _notAligned,
  'dessin': _drawing,
  'miroir': _mirror,
  'miroir-traits': _mirrorSegments,
  'tour': _perimeter,
  'aire': _area,
  'longueurs': _lengths,
  'ordre-longueurs': _orderLengths,
};

const shapeNames = {
  'disque': 'rond', 'carre': 'carré', 'triangle': 'triangle', //
  'rectangle': 'rectangle', 'losange': 'losange', 'trapeze': 'trapèze',
  'parallelogramme': 'parallélogramme', 'pentagone': 'pentagone',
  'hexagone': 'hexagone', 'octogone': 'octogone', 'ovale': 'ovale',
  'triangle-rectangle': 'triangle rectangle',
  'isocele': 'triangle isocèle', 'equilateral': 'triangle équilatéral',
  'quelconque': 'triangle quelconque',
  'rectangle-isocele': 'triangle rectangle isocèle',
  'cube': 'cube', 'boule': 'boule', 'pave': 'pavé', 'cylindre': 'cylindre',
  'cone': 'cône', 'pyramide': 'pyramide', 'prisme': 'prisme',
};

const _solids = {
  'cube', 'boule', 'pave', 'cylindre', 'cone', 'pyramide', 'prisme', //
};

Visual _figure(GenContext c, String kind, {bool turned = false}) =>
    _solids.contains(kind)
    ? SolidVisual(kind)
    : ShapeVisual(
        kind,
        color: c.random.nextInt(6),
        angle: turned ? c.pick([-1, 1]) * c.between(15, 75).toDouble() : 0,
      );

Question _sortShapes(GenContext c) {
  final kinds = c.strings('formes');
  final count = c.i('objets', 6);
  final items = [
    for (var i = 0; i < count; i++)
      () {
        final zone = i < kinds.length ? i : c.random.nextInt(kinds.length);
        final kind = kinds[zone];
        return DragItem(
          _solids.contains(kind)
              ? SolidVisual(kind)
              : ShapeVisual(
                  kind,
                  color: c.random.nextInt(6),
                  scale: c.b('tailles') ? c.pick([.55, .75, 1]) : 1,
                ),
          zone,
          speech: shapeNames[kind],
        );
      }(),
  ];
  return DragQuestion(
    key: '${c.random.nextInt(1 << 30)}',
    solution: kinds.map((k) => shapeNames[k]).join(', '),
    items: c.shuffled(items),
    zones: [
      for (final kind in kinds)
        DragZone(shapeNames[kind]!, visual: _figure(c, kind)),
    ],
  );
}

/// Pièces : figure, couleur, x, y, largeur, hauteur.
const _puzzles = <String, List<(String, int, double, double, double, double)>>{
  'une maison': [
    ('carre', 3, .25, .45, .5, .5), ('triangle', 0, .2, .05, .6, .4), //
  ],
  'une glace': [
    ('disque', 0, .28, .05, .44, .44), ('triangle-bas', 3, .3, .47, .4, .48), //
  ],
  'un sapin': [
    ('triangle', 2, .2, .05, .6, .65),
    ('rectangle-haut', 4, .4, .7, .2, .25), //
  ],
  'un champignon': [
    ('demi-disque', 0, .15, .1, .7, .4), ('carre', 3, .34, .5, .32, .4), //
  ],
  'une sucette': [
    ('disque', 5, .25, .05, .5, .5), ('rectangle-haut', 4, .45, .55, .1, .4), //
  ],
  'une fusée': [
    ('triangle', 0, .32, .02, .36, .25),
    ('rectangle-haut', 1, .32, .27, .36, .5),
    ('triangle', 3, .22, .77, .56, .2), //
  ],
  'un bonhomme de neige': [
    ('rectangle', 4, .33, .02, .34, .14), ('disque', 1, .32, .16, .36, .32),
    ('disque', 1, .22, .48, .56, .5), //
  ],
  'un feu tricolore': [
    ('disque', 0, .35, .03, .3, .3), ('disque', 3, .35, .35, .3, .3),
    ('disque', 2, .35, .67, .3, .3), //
  ],
  'une fleur': [
    ('disque', 0, .3, .05, .4, .4), ('rectangle-haut', 2, .46, .45, .08, .5),
    ('demi-disque', 2, .2, .7, .26, .14), //
  ],
  'un bateau': [
    ('trapeze-bas', 4, .1, .7, .8, .25),
    ('rectangle-haut', 4, .47, .15, .06, .55),
    ('triangle', 0, .55, .2, .35, .45), ('triangle', 3, .15, .3, .3, .35), //
  ],
  'un camion': [
    ('rectangle', 1, .05, .25, .55, .45), ('carre', 0, .62, .4, .3, .3),
    ('disque', 4, .13, .7, .22, .22), ('disque', 4, .63, .7, .22, .22), //
  ],
  'un chat': [
    ('disque', 3, .2, .25, .6, .6), ('triangle', 3, .2, .05, .24, .26),
    ('triangle', 3, .56, .05, .24, .26),
    ('triangle-bas', 0, .44, .52, .12, .1), //
  ],
  'un poisson': [
    ('ovale', 1, .25, .28, .55, .44), ('triangle', 3, .02, .32, .22, .36),
    ('triangle', 3, .42, .08, .2, .2), ('disque', 4, .64, .4, .09, .09), //
  ],
  'une voiture': [
    ('rectangle', 0, .05, .45, .9, .27), ('trapeze', 1, .25, .2, .5, .25),
    ('disque', 4, .15, .7, .2, .2), ('disque', 4, .65, .7, .2, .2), //
  ],
  'un robot': [
    ('carre', 1, .35, .02, .3, .26), ('rectangle-haut', 0, .3, .3, .4, .38),
    ('rectangle-haut', 3, .16, .32, .11, .32),
    ('rectangle-haut', 3, .73, .32, .11, .32),
    ('rectangle-haut', 4, .33, .7, .13, .28),
    ('rectangle-haut', 4, .54, .7, .13, .28), //
  ],
  'un train': [
    ('rectangle', 0, .05, .45, .45, .28), ('carre', 1, .52, .25, .4, .48),
    ('rectangle-haut', 4, .13, .2, .1, .25), ('disque', 4, .1, .74, .17, .17),
    ('disque', 4, .33, .74, .17, .17), ('disque', 4, .64, .74, .17, .17), //
  ],
  'une école': [
    ('rectangle', 3, .08, .45, .84, .5), ('triangle', 0, .3, .1, .4, .34),
    ('rectangle-haut', 4, .43, .65, .14, .3), ('carre', 1, .17, .55, .16, .16),
    ('carre', 1, .67, .55, .16, .16), ('disque', 5, .45, .25, .1, .1), //
  ],
  'un château': [
    ('rectangle', 3, .25, .5, .5, .45),
    ('rectangle-haut', 4, .06, .35, .18, .6),
    ('rectangle-haut', 4, .76, .35, .18, .6),
    ('triangle', 0, .04, .12, .22, .22),
    ('triangle', 0, .74, .12, .22, .22), ('demi-disque', 1, .42, .72, .16, .23),
    ('carre', 1, .31, .57, .1, .1), ('carre', 1, .59, .57, .1, .1), //
  ],
  'une locomotive': [
    ('rectangle', 0, .05, .5, .5, .25), ('carre', 1, .56, .3, .36, .45),
    ('rectangle-haut', 4, .12, .25, .1, .25), ('ovale', 3, .08, .12, .18, .12),
    ('carre', 3, .64, .38, .16, .16), ('disque', 4, .1, .76, .17, .17),
    ('disque', 4, .33, .76, .17, .17), ('disque', 4, .66, .76, .17, .17), //
  ],
  'un papillon': [
    ('rectangle-haut', 4, .46, .2, .08, .6), ('disque', 4, .44, .08, .12, .12),
    ('disque', 0, .12, .15, .33, .33), ('disque', 0, .55, .15, .33, .33),
    ('disque', 3, .18, .5, .27, .27), ('disque', 3, .55, .5, .27, .27),
    ('disque', 1, .22, .25, .12, .12), ('disque', 1, .66, .25, .12, .12), //
  ],
};

Question _puzzle(GenContext c) {
  final count = c.i('pieces');
  final name = c.pick([
    for (final MapEntry(:key, :value) in _puzzles.entries)
      if (value.length == count) key,
  ]);
  final pieces = _puzzles[name]!;
  // Deux pièces identiques sont interchangeables : même zone acceptée.
  return DragQuestion(
    key: name,
    text: '',
    say: 'Fais $name.',
    solution: name,
    single: true,
    visual: SceneVisual([
      for (final (kind, color, x, y, w, h) in pieces)
        PlacedVisual(ShapeVisual(kind, color: color), x, y, w, h),
    ], name: name),
    items: c.shuffled([
      for (final (i, (kind, color, _, _, _, _)) in pieces.indexed)
        DragItem(ShapeVisual(kind, color: color), i, speech: shapeNames[kind]),
    ]),
    zones: [
      for (final (kind, _, x, y, w, h) in pieces)
        DragZone('', visual: ShapeVisual(kind, color: -1), rect: (x, y, w, h)),
    ],
  );
}

/// Toucher la figure nommée. `jamais` liste les figures à ne pas proposer
/// comme erreur : un carré est aussi un rectangle.
Question _findShape(GenContext c) {
  final kinds = c.strings('figures');
  final kind = c.pick(
    c.strings('cibles').isEmpty ? kinds : c.strings('cibles'),
  );
  const alsoTrue = {
    'rectangle': {'carre'},
    'losange': {'carre'},
    'parallelogramme': {'carre', 'rectangle', 'losange'},
    'trapeze': {'parallelogramme', 'carre', 'rectangle', 'losange'},
    'pave': {'cube'},
    'prisme': {'cube', 'pave'},
    'triangle': {'triangle-rectangle', 'isocele', 'equilateral'},
    'isocele': {'equilateral', 'rectangle-isocele'},
    'triangle-rectangle': {'rectangle-isocele'},
  };
  final wrong = c
      .shuffled(
        kinds.where(
          (k) => k != kind && !(alsoTrue[kind]?.contains(k) ?? false),
        ),
      )
      .take(c.i('choix', 3) - 1);
  final turned = c.b('tourne') && c.flip || c.b('toujours_tourne');
  final right = _figure(c, kind, turned: turned && kind != 'disque');
  final name = shapeNames[kind]!;
  return ChoiceQuestion(
    key: '$kind${right is ShapeVisual ? right.angle : ''}${wrong.join()}',
    text: name,
    say: name,
    solution: name,
    choices: [],
    answers: const {},
  )._with(c, right, [for (final k in wrong) _figure(c, k, turned: turned)]);
}

extension on ChoiceQuestion {
  /// Mélange les figures en gardant la place de la bonne.
  ChoiceQuestion _with(GenContext c, Visual right, List<Visual> wrong) {
    final shown = c.shuffled([right, ...wrong]);
    return ChoiceQuestion(
      key: key,
      text: text,
      say: say,
      visual: visual,
      instruction: instruction,
      solution: solution,
      choices: shown,
      answers: {shown.indexWhere((v) => identical(v, right))},
    );
  }
}

Question _sides(GenContext c) {
  const sides = {
    'triangle': 3, 'carre': 4, 'rectangle': 4, 'losange': 4, //
    'pentagone': 5, 'hexagone': 6, 'trapeze': 4,
  };
  if (c.flip) {
    return _findShape(
      GenContext(
        random: c.random,
        lexicon: c.lexicon,
        params: const {
          'figures': ['cone', 'cylindre', 'cube', 'boule', 'pave'],
        },
      ),
    );
  }
  final kind = c.pick(sides.keys.toList());
  final n = sides[kind]!;
  return c.textChoice(
    key: 'cotes$kind',
    text: 'Combien de côtés ?',
    say: 'Combien de côtés ?',
    visual: _figure(c, kind),
    right: '$n',
    wrong: c.near(n, 2, min: 2, spread: 1).map((v) => '$v'),
  );
}

AngleVisual _angle(GenContext c, num degrees, {bool turned = true}) =>
    AngleVisual(
      degrees.toDouble(),
      rotation: turned ? c.between(0, 359).toDouble() : 0,
      lengthA: c.between(60, 100) / 100,
      lengthB: c.between(60, 100) / 100,
    );

Question _rightAngle(GenContext c) {
  final right = c.flip;
  final degrees = right ? 90 : c.pick([c.between(35, 72), c.between(108, 145)]);
  final visual = _angle(c, degrees, turned: c.b('tourne'));
  return c.textChoice(
    key: '$degrees-${visual.rotation}-${visual.lengthA}',
    visual: visual,
    right: right ? 'oui' : 'non',
    wrong: const [],
    keepOrder: const ['oui', 'non'],
    solution: right ? 'oui, c’est un angle droit' : 'non, pas d’angle droit',
  );
}

Question _countRightAngles(GenContext c) {
  final (kind, n) = c.pick(const [
    ('carre', 4), ('rectangle', 4), ('triangle-rectangle', 1), //
    ('losange', 0), ('hexagone', 0), ('triangle', 0), ('maison', 2),
    ('trapeze-rectangle', 2), ('fleche', 3), ('parallelogramme', 0),
  ]);
  return c.textChoice(
    key: kind,
    visual: ShapeVisual(kind, color: c.random.nextInt(6)),
    text: 'Combien d’angles droits dans la figure ?',
    say: 'Combien d’angles droits dans la figure ?',
    right: '$n',
    wrong: c
        .shuffled([0, 1, 2, 3, 4].where((v) => v != n))
        .take(2)
        .map((v) => '$v'),
  );
}

Question _compareAngle(GenContext c) {
  final acute = c.flip;
  final degrees = acute ? c.between(20, 75) : c.between(105, 160);
  final words = c.b('noms');
  final (small, large) = words
      ? ('aigu', 'obtus')
      : ('plus petit qu’un angle droit', 'plus grand qu’un angle droit');
  final visual = _angle(c, degrees);
  return c.textChoice(
    key: '$degrees-${visual.rotation}',
    visual: visual,
    right: acute ? small : large,
    wrong: const [],
    keepOrder: [small, if (words) 'droit', large],
    stacked: !words,
  );
}

Question _orderAngles(GenContext c) {
  final base = c.between(20, 45);
  final gap = c.between(20, 45);
  final values = [base, base + gap, base + 2 * gap];
  final shown = c.shuffled([0, 1, 2]);
  return OrderQuestion(
    key: values.join('-'),
    instruction: 'Range du plus petit angle au plus grand.',
    solution: values.map((v) => '$v°').join(' < '),
    items: [for (final i in shown) _angle(c, values[i])],
    itemSpeech: const ['un angle', 'un angle', 'un angle'],
    orders: [
      [for (var i = 0; i < 3; i++) shown.indexOf(i)],
    ],
  );
}

Question _estimateAngle(GenContext c) {
  final values = c.ints('valeurs');
  final gap = c.i('ecart', 20);
  final degrees = c.pick(values);
  final pool = {
    ...values,
    180 - degrees,
  }.where((v) => (v - degrees).abs() >= gap && v > 0).toList();
  final wrong = <int>[];
  for (final v in c.shuffled(pool)) {
    if (wrong.every((w) => (w - v).abs() >= gap)) wrong.add(v);
    if (wrong.length == 2) break;
  }
  final visual = _angle(c, degrees);
  return c.textChoice(
    key: '$degrees-${visual.rotation ~/ 45}',
    visual: visual,
    right: '$degrees°',
    wrong: wrong.map((v) => '$v°'),
  );
}

Question _lines(GenContext c) {
  const parallel = 'parallèles';
  const square = 'perpendiculaires';
  const neither = 'ni l’un ni l’autre';
  final kind = c.b('hors_dessin')
      ? c.pick([parallel, neither, neither])
      : c.pick([parallel, square, neither]);
  final base = c.b('penche') ? c.between(0, 17) * 10.0 : c.pick([0.0, 90.0]);
  final visual = switch (kind) {
    parallel => LinesVisual(base, base, gap: .4),
    square => LinesVisual(base, base + 90),
    _ when c.b('hors_dessin') => LinesVisual(
      base,
      base + c.pick([-1, 1]) * c.between(12, 18),
      gap: .5,
    ),
    _ => LinesVisual(base, base + c.pick([35, 50, 65, 115, 130, 145])),
  };
  return c.textChoice(
    key: '${visual.angleA}-${visual.angleB}-${visual.gap}',
    visual: visual,
    right: kind,
    wrong: const [],
    keepOrder: const [parallel, square, neither],
    stacked: true,
  );
}

Question _circle(GenContext c) {
  const names = {
    'rayon': 'un rayon',
    'diametre': 'un diamètre',
    'corde': 'une corde',
  };
  final kind = c.pick(names.keys.toList());
  if (c.flip) {
    return c.textChoice(
      key: 'nom$kind',
      visual: CircleVisual(kind),
      text: 'Comment s’appelle ce segment ?',
      say: 'Comment s’appelle ce segment ?',
      right: names[kind]!,
      wrong: names.values.where((n) => n != names[kind]),
      stacked: true,
    );
  }
  return c.choice(
    key: 'touche$kind',
    text: 'Quel segment est ${names[kind]} ?',
    say: 'Quel segment est ${names[kind]} ?',
    right: CircleVisual(kind),
    wrong: [
      for (final k in names.keys)
        if (k != kind) CircleVisual(k),
    ],
    solution: names[kind],
  );
}

/// Les 11 patrons du cube.
const _cubeNets = [
  [(1, 0), (0, 1), (1, 1), (2, 1), (3, 1), (1, 2)],
  [(0, 0), (0, 1), (1, 1), (2, 1), (3, 1), (0, 2)],
  [(0, 0), (0, 1), (1, 1), (2, 1), (3, 1), (1, 2)],
  [(0, 0), (0, 1), (1, 1), (2, 1), (3, 1), (2, 2)],
  [(0, 0), (0, 1), (1, 1), (2, 1), (3, 1), (3, 2)],
  [(1, 0), (0, 1), (1, 1), (2, 1), (3, 1), (2, 2)],
  [(0, 0), (1, 0), (1, 1), (2, 1), (3, 1), (2, 2)],
  [(0, 0), (1, 0), (1, 1), (2, 1), (3, 1), (1, 2)],
  [(0, 0), (1, 0), (1, 1), (2, 1), (3, 1), (3, 2)],
  [(0, 0), (1, 0), (1, 1), (2, 1), (2, 2), (3, 2)],
  [(0, 0), (1, 0), (2, 0), (2, 1), (3, 1), (4, 1)],
];

const _falseNets = [
  [(0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (5, 0)],
  [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1)],
  [(0, 0), (1, 0), (0, 1), (1, 1), (2, 1), (3, 1)],
  [(0, 0), (1, 0), (2, 0), (3, 0), (0, 1), (1, 1)],
  [(0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 2)],
  [(0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (2, 1)],
  [(0, 0), (1, 0), (2, 0), (3, 0), (1, 1), (2, 1)],
  [(1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (1, 2)],
];

List<(int, int)> _turnNet(GenContext c, List<(int, int)> cells) {
  var result = cells;
  for (var i = c.random.nextInt(4); i > 0; i--) {
    result = [for (final (x, y) in result) (-y, x)];
  }
  if (c.flip) result = [for (final (x, y) in result) (-x, y)];
  final minX = result.map((p) => p.$1).reduce(min);
  final minY = result.map((p) => p.$2).reduce(min);
  return [for (final (x, y) in result) (x - minX, y - minY)];
}

Question _cubeNet(GenContext c) {
  final yes = c.flip;
  final nets = c.b('simples')
      ? (yes ? _cubeNets.take(6).toList() : _falseNets.take(4).toList())
      : (yes ? _cubeNets : _falseNets);
  final index = c.random.nextInt(nets.length);
  return c.textChoice(
    key: '$yes$index',
    visual: NetVisual(_turnNet(c, nets[index])),
    right: yes ? 'oui' : 'non',
    wrong: const [],
    keepOrder: const ['oui', 'non'],
    solution: yes ? 'oui, il se plie en cube' : 'non, deux faces se recouvrent',
  );
}

/// Indice de la face opposée à chaque case, en faisant rouler un cube.
List<int> oppositeFaces(List<(int, int)> cells) {
  final normals = <int, List<int>>{};
  void visit(int i, List<int> normal, List<int> right, List<int> down) {
    if (normals.containsKey(i)) return;
    normals[i] = normal;
    List<int> negative(List<int> v) => [for (final x in v) -x];
    final (x, y) = cells[i];
    final right_ = cells.indexOf((x + 1, y));
    final left = cells.indexOf((x - 1, y));
    final below = cells.indexOf((x, y + 1));
    final above = cells.indexOf((x, y - 1));
    if (right_ >= 0) visit(right_, right, negative(normal), down);
    if (left >= 0) visit(left, negative(right), normal, down);
    if (below >= 0) visit(below, down, right, negative(normal));
    if (above >= 0) visit(above, negative(down), right, normal);
  }

  visit(0, [0, 0, 1], [1, 0, 0], [0, 1, 0]);
  return [
    for (var i = 0; i < cells.length; i++)
      [for (var j = 0; j < cells.length; j++) j].firstWhere(
        (j) => [0, 1, 2].every((k) => normals[j]![k] == -normals[i]![k]),
        orElse: () => -1,
      ),
  ];
}

Question _oppositeFace(GenContext c) {
  final cells = _turnNet(c, c.pick(_cubeNets));
  final star = c.random.nextInt(6);
  final opposite = oppositeFaces(cells)[star];
  final letters = c.shuffled(['A', 'B', 'C', 'D', 'E']);
  final marks = <int, String>{star: '★'};
  for (var i = 0; i < 6; i++) {
    if (i != star) marks[i] = letters.removeLast();
  }
  final wrong = c
      .shuffled(marks.entries.where((m) => m.key != star && m.key != opposite))
      .take(2)
      .map((m) => m.value);
  return c.textChoice(
    key: '$cells$star',
    visual: NetVisual(cells, marks: marks),
    text: 'Quelle face est en face de l’étoile ?',
    say: 'Quelle face est en face de l’étoile ?',
    instruction: 'Plie le cube dans ta tête.',
    right: marks[opposite]!,
    wrong: wrong,
  );
}

Question _solidNet(GenContext c) {
  final kinds = c.strings('solides');
  final kind = c.pick(kinds);
  final others = c.shuffled(kinds.where((k) => k != kind)).take(2);
  final toNet = c.b('associer') && c.flip;
  if (toNet) {
    return c.choice(
      key: 'p$kind${others.join()}',
      visual: SolidVisual(kind),
      instruction: 'Quel est son patron ?',
      right: SolidNetVisual(kind),
      wrong: [for (final k in others) SolidNetVisual(k)],
      solution: shapeNames[kind],
    );
  }
  return c.choice(
    key: 's$kind${others.join()}',
    visual: SolidNetVisual(kind),
    instruction: 'Quel solide obtient-on en pliant ?',
    right: SolidVisual(kind),
    wrong: [for (final k in others) SolidVisual(k)],
    solution: shapeNames[kind],
  );
}

const moves = [(0, -1), (1, 0), (0, 1), (-1, 0)];
const arrows = ['↑', '→', '↓', '←'];

/// Suivre un programme de flèches et toucher l'arrivée.
Question _robot(GenContext c) {
  final size = c.i('taille', 5);
  final steps = c.i('pas', 3);
  final turtle = c.b('tortue');
  while (true) {
    var (x, y) = (c.between(0, size - 1), c.between(0, size - 1));
    final start = (x, y);
    final visited = {start};
    final text = <String>[];
    var heading = turtle ? c.random.nextInt(4) : 0;
    final first = heading;
    var ok = true;
    if (turtle) {
      const turns = {1: 'tourne à droite', 3: 'tourne à gauche'};
      for (var i = 0; i < steps && ok; i++) {
        if (i.isOdd) {
          final turn = c.pick([1, 3]);
          heading = (heading + turn) % 4;
          text.add(turns[turn]!);
          continue;
        }
        final n = c.between(1, 3);
        text.add('avance de $n');
        for (var k = 0; k < n; k++) {
          x += moves[heading].$1;
          y += moves[heading].$2;
          visited.add((x, y));
        }
        ok = x >= 0 && y >= 0 && x < size && y < size;
      }
    } else {
      for (var i = 0; i < steps && ok; i++) {
        final d = c.random.nextInt(4);
        x += moves[d].$1;
        y += moves[d].$2;
        text.add(arrows[d]);
        ok = x >= 0 && y >= 0 && x < size && y < size && visited.add((x, y));
      }
    }
    if (!ok || (x, y) == start) continue;
    final obstacles = <(int, int)>{};
    while (obstacles.length < c.i('rochers')) {
      final cell = (c.random.nextInt(size), c.random.nextInt(size));
      if (!visited.contains(cell)) obstacles.add(cell);
    }
    final program = text.join(turtle ? ', ' : ' ');
    return GridQuestion(
      key: '$start$program',
      instruction: 'Suis le programme et touche la case d’arrivée.',
      text: program,
      solution: 'la case ${String.fromCharCode(65 + x)}${y + 1}',
      columns: size,
      rows: size,
      mode: GridMode.pick,
      start: start,
      heading: first,
      turtle: turtle,
      obstacles: obstacles,
      expected: {(x, y)},
    );
  }
}

/// Écrire le chemin jusqu'à la fleur.
Question _program(GenContext c) {
  final size = c.i('taille', 5);
  while (true) {
    (int, int) cell() => (c.random.nextInt(size), c.random.nextInt(size));
    final start = cell(), goal = cell();
    final distance = (start.$1 - goal.$1).abs() + (start.$2 - goal.$2).abs();
    if (distance < 3 || distance > 6) continue;
    final obstacles = <(int, int)>{};
    while (obstacles.length < c.i('rochers')) {
      final rock = cell();
      if (rock != start && rock != goal) obstacles.add(rock);
    }
    if (!_reachable(size, start, goal, obstacles)) continue;
    return GridQuestion(
      key: '$start$goal',
      instruction: c.b('tortue')
          ? 'Écris le programme jusqu’à la fleur.'
          : 'Écris le chemin avec les flèches.',
      solution: 'plusieurs chemins sont justes',
      columns: size,
      rows: size,
      mode: GridMode.program,
      start: start,
      goal: goal,
      heading: c.b('tortue') ? c.random.nextInt(4) : 0,
      turtle: c.b('tortue'),
      obstacles: obstacles,
      maxSteps: c.i('pas_max', 12),
    );
  }
}

bool _reachable(
  int size,
  (int, int) start,
  (int, int) goal,
  Set<(int, int)> obstacles,
) {
  final seen = {start};
  final queue = [start];
  while (queue.isNotEmpty) {
    final (x, y) = queue.removeLast();
    if ((x, y) == goal) return true;
    for (final (dx, dy) in moves) {
      final next = (x + dx, y + dy);
      if (next.$1 < 0 || next.$2 < 0 || next.$1 >= size || next.$2 >= size) {
        continue;
      }
      if (!obstacles.contains(next) && seen.add(next)) queue.add(next);
    }
  }
  return false;
}

/// Points sur une même droite. Les autres points restent à l'écart.
Question _aligned(GenContext c) {
  const size = 6;
  final count = c.i('points', 3);
  while (true) {
    final (dx, dy) = c.pick(
      c.b('penche') ? const [(1, 1), (1, -1)] : const [(1, 0), (0, 1)],
    );
    final (x, y) = (c.between(0, size - 1), c.between(0, size - 1));
    final line = [for (var i = 0; i < count; i++) (x + i * dx, y + i * dy)];
    if (line.any((p) => p.$1 < 0 || p.$2 < 0 || p.$1 >= size || p.$2 >= size)) {
      continue;
    }
    final others = <(int, int)>{};
    for (var tries = 0; others.length < 3 && tries < 200; tries++) {
      final p = (c.random.nextInt(size), c.random.nextInt(size));
      if (line.contains(p) || others.contains(p)) continue;
      final all = [...line, ...others];
      var safe = true;
      for (var i = 0; i < all.length && safe; i++) {
        for (var j = i + 1; j < all.length && safe; j++) {
          safe = _cross(all[i], all[j], p) != 0;
        }
      }
      if (safe) others.add(p);
    }
    if (others.length < 2) continue;
    return GridQuestion(
      key: '$line',
      instruction: 'Touche les $count points alignés.',
      solution: '$count points sur la même ligne',
      columns: size - 1,
      rows: size - 1,
      mode: GridMode.cells,
      points: {...line, ...others},
      expected: line.toSet(),
    );
  }
}

int _cross((int, int) a, (int, int) b, (int, int) p) =>
    (b.$1 - a.$1) * (p.$2 - a.$2) - (b.$2 - a.$2) * (p.$1 - a.$1);

Question _notAligned(GenContext c) {
  const size = 6;
  final diagonal = c.flip;
  final line = [for (var i = 0; i < 5; i++) diagonal ? (i, i) : (i, 2)];
  final odd = c.between(1, 4);
  final offset = c.pick([-1, 1]);
  final (ox, oy) = line[odd];
  final moved = diagonal && offset < 0 ? (ox, oy - 1) : (ox, oy + 1);
  return GridQuestion(
    key: '$diagonal$odd$offset',
    instruction: 'Touche le point qui n’est pas aligné.',
    solution: 'ce point sort de la ligne',
    columns: size - 1,
    rows: size - 1,
    mode: GridMode.pick,
    points: {...line.where((p) => p != line[odd]), moved},
    expected: {moved},
  );
}

Set<GridSegment> _polygon(List<(int, int)> nodes) => {
  for (var i = 0; i < nodes.length; i++)
    GridSegment(nodes[i], nodes[(i + 1) % nodes.length]),
};

Question _drawing(GenContext c) {
  List<(int, int)> nodes;
  switch (c.s('figure')) {
    case 'l':
      final (w, h) = (c.between(2, 4), c.between(2, 4));
      nodes = [(0, 0), (1, 0), (1, h - 1), (w, h - 1), (w, h), (0, h)];
    case 'penchee':
      final w = c.pick([2, 4]);
      final h = c.between(1, 3);
      final roof = w ~/ 2;
      nodes = c.pick([
        [(0, roof), (roof, 0), (w, roof), (w, roof + h), (0, roof + h)],
        [(0, 0), (w, 0), (w - 1, h), (1, h)],
        [(roof, 0), (w, roof), (roof, w), (0, roof)],
      ]);
    default:
      final (w, h) = (c.between(1, 4), c.between(1, 4));
      nodes = [(0, 0), (w, 0), (w, h), (0, h)];
  }
  return GridQuestion(
    key: '$nodes',
    solution: 'la même figure',
    columns: 5,
    rows: 5,
    mode: GridMode.segments,
    model: _polygon(nodes),
    anywhere: true,
  );
}

(int, int) reflect((int, int) p, String axis, int columns, int rows) =>
    switch (axis) {
      'v' => (columns - 1 - p.$1, p.$2),
      'h' => (p.$1, rows - 1 - p.$2),
      _ => (p.$2, p.$1),
    };

Question _mirror(GenContext c) {
  final axis = c.pick(c.strings('axes'));
  final count = c.i('cases', 3);
  final distance = c.i('distance');
  final crossing = c.b('a_cheval');
  const size = 6;
  bool allowed((int, int) p) {
    // Nombre de cases entre la case et l'axe.
    final gap = switch (axis) {
      'v' => size ~/ 2 - 1 - p.$1,
      'h' => size ~/ 2 - 1 - p.$2,
      _ => p.$1 - p.$2 - 1,
    };
    return gap >= distance && gap < size;
  }

  final sideCells = [
    for (var x = 0; x < size; x++)
      for (var y = 0; y < size; y++)
        if (allowed((x, y))) (x, y),
  ];
  final given = <(int, int)>{c.pick(sideCells)};
  for (var tries = 0; given.length < count && tries < 300; tries++) {
    final (x, y) = c.pick(given.toList());
    final (dx, dy) = c.pick(moves);
    final next = (x + dx, y + dy);
    if (sideCells.contains(next)) given.add(next);
  }
  final expected = {for (final p in given) reflect(p, axis, size, size)};
  if (crossing) {
    // Une partie de la figure est déjà complétée des deux côtés.
    final both = c.pick(given.toList());
    given.add(reflect(both, axis, size, size));
    expected.remove(reflect(both, axis, size, size));
    if (expected.isEmpty) return _mirror(c);
  }
  return GridQuestion(
    key: '$axis$given',
    solution: 'la figure pliée sur l’axe',
    columns: size,
    rows: size,
    mode: GridMode.cells,
    axis: axis,
    given: given,
    expected: expected,
  );
}

/// Symétrie d'un polygone sur les nœuds de la grille.
Question _mirrorSegments(GenContext c) {
  final nodes = c.pick(const [
    [(3, 1), (1, 1), (0, 3), (3, 5)],
    [(3, 0), (1, 2), (1, 4), (3, 5)],
    [(3, 1), (2, 0), (0, 2), (2, 5), (3, 4)],
    [(3, 1), (0, 1), (2, 3), (0, 5), (3, 5)],
    [(3, 0), (0, 3), (3, 6)],
    [(3, 1), (1, 0), (1, 5), (3, 4)],
    [(3, 2), (0, 0), (1, 4), (3, 5)],
  ]);
  (int, int) flip((int, int) p) => (6 - p.$1, p.$2);
  final half = {
    for (var i = 0; i + 1 < nodes.length; i++)
      GridSegment(nodes[i], nodes[i + 1]),
  };
  return GridQuestion(
    key: '$nodes',
    solution: 'la figure pliée sur l’axe',
    columns: 6,
    rows: 6,
    mode: GridMode.segments,
    axis: 'v',
    model: {for (final s in half) GridSegment(flip(s.a), flip(s.b))},
    given: {for (final n in nodes) n},
  );
}

Set<(int, int)> _block(int w, int h, {int dx = 0, int dy = 0}) => {
  for (var x = 0; x < w; x++)
    for (var y = 0; y < h; y++) (x + dx, y + dy),
};

/// Longueur du contour d'une figure faite de cases.
int perimeterOf(Set<(int, int)> cells) => cells.fold(
  0,
  (sum, p) =>
      sum +
      moves.where((m) => !cells.contains((p.$1 + m.$1, p.$2 + m.$2))).length,
);

PadQuestion _measure(
  String key,
  String text,
  int answer,
  String unit, {
  Visual? visual,
  String help = '',
}) => PadQuestion(
  key: key,
  text: text,
  say: text,
  visual: visual,
  solution: '$answer $unit',
  answers: [answer.toDouble()],
  unit: unit,
  help: help,
);

Question _perimeter(GenContext c) {
  switch (c.s('mode')) {
    case 'longueurs':
      final (w, h) = (c.between(5, 20), c.between(3, 12));
      return _measure(
        '$w-$h',
        'Quel est le tour du jardin ?',
        2 * (w + h),
        'm',
        visual: GridFigureVisual(
          5,
          3,
          _block(5, 3),
          sides: [
            '$w m', '$h m', '$w m', '$h m', //
          ],
        ),
        help: '$w + $h + $w + $h',
      );
    case 'manquant':
      final (w, h) = (c.between(4, 12), c.between(3, 9));
      final total = 2 * (w + h);
      return _measure(
        '$w-$h',
        'Le tour fait $total cm. Combien mesure le côté « ? » ?',
        w,
        'cm',
        visual: GridFigureVisual(
          5,
          3,
          _block(5, 3),
          sides: [
            '?', '$h cm', '$w cm', '$h cm', //
          ],
        ),
        help: '$total − $h − $w − $h',
      );
    default:
      final (w, h) = (c.between(2, 7), c.between(1, 5));
      final cells = _block(w, h);
      return _measure(
        '$w-$h',
        'Compte les côtés des carreaux tout autour.',
        perimeterOf(cells),
        'côtés',
        visual: GridFigureVisual(w, h, cells),
        help: '$w + $h + $w + $h',
      );
  }
}

Question _area(GenContext c) {
  switch (c.s('mode')) {
    case 'compter':
      final cells = {..._block(c.between(2, 5), c.between(1, 3))};
      final extra = c.between(1, 3);
      cells.addAll(
        _block(extra, 1, dy: cells.map((p) => p.$2).reduce(max) + 1),
      );
      final columns = cells.map((p) => p.$1).reduce(max) + 1;
      final rows = cells.map((p) => p.$2).reduce(max) + 1;
      return _measure(
        '$cells'.hashCode.toString(),
        'Un carreau mesure 1 cm². Quelle est l’aire ?',
        cells.length,
        'cm²',
        visual: GridFigureVisual(columns, rows, cells),
        help: 'Compte les carreaux, rangée par rangée.',
      );
    case 'choisir':
      final (w, h) = (c.between(2, 7), c.between(2, 5));
      final area = c.flip;
      final (a, p) = (w * h, 2 * (w + h));
      if (a == p) return _area(c);
      return c.textChoice(
        key: '$w$h$area',
        text: area ? 'Quelle est l’aire ?' : 'Quel est le périmètre ?',
        say: area ? 'Quelle est l’aire ?' : 'Quel est le périmètre ?',
        visual: GridFigureVisual(
          w,
          h,
          _block(w, h),
          sides: ['$w cm', '$h cm', '', ''],
        ),
        right: area ? '$a cm²' : '$p cm',
        wrong: area ? ['$p cm²', '$a cm'] : ['$a cm', '$p cm²'],
      );
    case 'meme-aire':
      final (cells, name) = c.pick([
        (_block(4, 2), 'rectangle'), (_block(8, 1), 'bande'), //
        ({..._block(3, 3)}..remove((1, 1)), 'cadre'),
        ({..._block(3, 2), (0, 2), (1, 2)}, 'marche'),
        (_block(6, 1), 'bande de 6'), (_block(3, 2), 'petit rectangle'),
        (_block(6, 2), 'rectangle de 12'), (_block(4, 3), 'carré presque'),
      ]);
      final columns = cells.map((p) => p.$1).reduce(max) + 1;
      final rows = cells.map((p) => p.$2).reduce(max) + 1;
      return _measure(
        name,
        'L’aire est de ${cells.length} cm². Quel est le périmètre ?',
        perimeterOf(cells),
        'cm',
        visual: GridFigureVisual(columns, rows, cells),
        help: 'Suis le bord, côté par côté.',
      );
    case 'deux-rectangles':
      final (w1, h1) = (c.between(3, 6), c.between(2, 4));
      final (w2, h2) = (c.between(1, w1 - 1), c.between(2, 3));
      final cells = {..._block(w1, h1), ..._block(w2, h2, dy: h1)};
      return _measure(
        '$w1$h1$w2$h2',
        'Un carreau mesure 1 cm². Quelle est l’aire de la figure ?',
        w1 * h1 + w2 * h2,
        'cm²',
        visual: GridFigureVisual(w1, h1 + h2, cells),
        help: '$w1 × $h1 + $w2 × $h2',
      );
    default:
      final (w, h) = (c.between(3, 12), c.between(2, 9));
      return _measure(
        '$w$h',
        'Rectangle de $w cm sur $h cm. Quelle est l’aire ?',
        w * h,
        'cm²',
        visual: GridFigureVisual(
          5,
          3,
          _block(5, 3),
          sides: ['$w cm', '$h cm', '', ''],
        ),
        help: '$w × $h',
      );
  }
}

Question _lengths(GenContext c) {
  final count = c.i('nombre', 2);
  final gap = c.i('ecart', 40) / 100;
  final top = c.between(80, 100) / 100;
  final values = [for (var i = 0; i < count; i++) top - i * gap];
  final colors = c.shuffled([0, 1, 2, 3, 5]);
  final snakes = [
    for (final (i, v) in values.indexed)
      LengthVisual(v, color: colors[i], snake: true),
  ];
  return c.choice(
    key: '$top${colors.take(count).join()}',
    right: snakes.first,
    wrong: snakes.skip(1).toList(),
    stacked: true,
    solution: 'le plus long',
  );
}

Question _orderLengths(GenContext c) {
  final count = c.i('nombre', 3);
  final gap = .8 / count;
  final start = c.between(12, 22) / 100;
  final order = c.shuffled([for (var i = 0; i < count; i++) i]);
  if ([for (var i = 0; i < count; i++) i].join() == order.join()) {
    return _orderLengths(c);
  }
  final colors = c.shuffled([0, 1, 2, 3, 5]);
  return OrderQuestion(
    key: '$order$start',
    solution: 'du plus petit au plus grand',
    items: [
      for (final i in order) LengthVisual(start + i * gap, color: colors[i]),
    ],
    itemSpeech: [for (final _ in order) ''],
    orders: [
      [for (var i = 0; i < count; i++) order.indexOf(i)],
    ],
  );
}
