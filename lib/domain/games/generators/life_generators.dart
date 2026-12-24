import 'dart:math';

import '../french_numbers.dart';
import '../question.dart';
import '../visual.dart';
import 'context.dart';

/// Temps, monnaie et données.
final Map<String, Generator> lifeGenerators = {
  'lire-heure': _readClock,
  'placer-heure': _setClock,
  'duree': _duration,
  'calendrier': _calendar,
  'payer': _pay,
  'rendre': _change,
  'tableau-formes': _shapeTable,
  'compter-cases': _countCells,
  'graphique': _chart,
  'sac': _bag,
};

const _units = [
  '', 'une', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', //
  'neuf', 'dix', 'onze', 'douze',
];

String _hourWords(int h) =>
    h == 12 ? 'midi' : '${_units[h]} heure${h > 1 ? 's' : ''}';

/// « quatre heures et demie », « trois heures moins le quart ».
String clockWords(int h, int m) {
  final next = h % 12 + 1;
  return switch (m) {
    0 => _hourWords(h),
    15 => '${_hourWords(h)} et quart',
    30 => '${_hourWords(h)} et demi${h == 12 ? '' : 'e'}',
    45 => '${_hourWords(next)} moins le quart',
    _ => '$h h ${'$m'.padLeft(2, '0')}',
  };
}

int _pickMinute(GenContext c) {
  final minutes = c.ints('minutes');
  if (minutes.isNotEmpty) return c.pick(minutes);
  final step = c.i('pas', 5);
  return c.between(1, 60 ~/ step - 1) * step;
}

Question _readClock(GenContext c) {
  final h = c.between(1, 12);
  final m = _pickMinute(c);
  if (c.b('apres_midi') && h != 12) {
    final digital = '${h + 12} h ${'$m'.padLeft(2, '0')}';
    return c.textChoice(
      key: '$h:$m',
      visual: ClockVisual(h, m),
      text: 'C’est l’après-midi. Quelle heure est-il ?',
      say: 'C’est l’après-midi. Quelle heure est-il ?',
      right: digital,
      wrong: {
        '${h + 10} h ${'$m'.padLeft(2, '0')}',
        '${h % 12 + 13} h ${'$m'.padLeft(2, '0')}',
      },
    );
  }
  // Confondre les deux aiguilles est l'erreur la plus courante.
  final swappedHour = m ~/ 5 == 0 ? 12 : m ~/ 5;
  final swapped = clockWords(swappedHour, (h % 12) * 5);
  final right = clockWords(h, m);
  final wrong = <String>{
    if (!swapped.contains(' h ')) swapped,
    if (m == 45) '${_hourWords(h)} moins le quart',
    clockWords(h % 12 + 1, m),
    clockWords(h == 1 ? 12 : h - 1, m),
    if (m.remainder(15) != 0) clockWords(h, 60 - m),
  }..remove(right);
  return c.textChoice(
    key: '$h:$m',
    visual: ClockVisual(h, m),
    right: right,
    wrong: wrong.take(2),
    stacked: true,
  );
}

Question _setClock(GenContext c) {
  final h = c.between(1, 12);
  final m = c.b('heures') ? 0 : _pickMinute(c);
  final words = clockWords(h, m);
  return ClockQuestion(
    key: '$h:$m',
    instruction: 'Règle l’horloge.',
    text: words,
    say: 'Mets l’horloge sur $words.',
    solution: words,
    hour: h,
    minute: m,
    minuteStep: m % 5 == 0 ? 5 : 1,
    lockMinute: c.b('heures'),
  );
}

String _digital(int minutes) =>
    '${minutes ~/ 60} h ${'${minutes % 60}'.padLeft(2, '0')}';

PadQuestion _time(
  String text,
  int answer, {
  bool hours = false,
  String unit = 'min',
  String help = '',
}) => hours
    ? PadQuestion(
        key: text,
        text: text,
        say: text,
        solution: _digital(answer),
        answers: [(answer ~/ 60).toDouble(), (answer % 60).toDouble()],
        labels: const ['heures', 'minutes'],
        help: help,
      )
    : PadQuestion(
        key: text,
        text: text,
        say: text,
        solution: '$answer $unit',
        answers: [answer.toDouble()],
        unit: unit,
        help: help,
      );

Question _duration(GenContext c) {
  switch (c.s('mode')) {
    case 'heures':
      final a = c.between(1, 8), d = c.between(1, 4);
      return _clocks(c, a * 60, (a + d) * 60, '$d heure${d > 1 ? 's' : ''}', [
        '${d + 1} heures',
        if (d > 1) '${d - 1} heure${d > 2 ? 's' : ''}' else '3 heures',
      ]);
    case 'demi':
      final a = c.between(1, 11), late = c.flip;
      final start = a * 60 + (late ? 30 : 0);
      return _clocks(c, start, start + 30, '30 minutes', [
        '1 heure',
        '15 minutes',
      ]);
    case 'quart':
      final a = c.between(1, 11), q = c.between(0, 3);
      final start = a * 60 + q * 15;
      return _clocks(c, start, start + 15, '15 minutes', [
        '30 minutes',
        '45 minutes',
      ]);
    case 'meme-heure':
      final h = c.between(8, 20), a = c.between(0, 6) * 5;
      final d = c.between(1, (55 - a) ~/ 5) * 5;
      return _time(
        'De ${_digital(h * 60 + a)} à ${_digital(h * 60 + a + d)}, '
        'combien de minutes ?',
        d,
        help: '${a + d} − $a',
      );
    case 'passer-heure':
      final h = c.between(8, 19), a = c.between(6, 11) * 5;
      final d = c.between((60 - a) ~/ 5 + 1, 11) * 5;
      return _time(
        'De ${_digital(h * 60 + a)} à ${_digital(h * 60 + a + d)}, '
        'combien de minutes ?',
        d,
        help: '${60 - a} min jusqu’à ${h + 1} h, puis ${a + d - 60} min',
      );
    case 'debut-fin':
      final d = c.pick([60, 75, 90, 105, 120]);
      final start = c.between(13, 17) * 60 + c.between(0, 3) * 15;
      return c.flip
          ? _time(
              'Un film de ${_digital(d)} finit à ${_digital(start + d)}. '
              'À quelle heure a-t-il commencé ?',
              start,
              hours: true,
              help: 'Enlève d’abord les heures, puis les minutes.',
            )
          : _time(
              'Un film de ${_digital(d)} commence à ${_digital(start)}. '
              'À quelle heure finit-il ?',
              start + d,
              hours: true,
              help: 'Ajoute d’abord les heures, puis les minutes.',
            );
    case 'matinee':
      final a = c.between(8, 9) * 60 + c.between(1, 11) * 5;
      final d = c.between(13, 40) * 5;
      return _time(
        'De ${_digital(a)} à ${_digital(a + d)}, combien de temps ?',
        d,
        hours: true,
        help: 'Va d’abord jusqu’à l’heure pile suivante.',
      );
    case 'ajouter':
      final a = 60 + c.between(6, 11) * 5, b = c.between(6, 11) * 5;
      return _time(
        '${_digital(a)} + $b min',
        a + b,
        hours: true,
        help: '60 minutes font 1 heure.',
      );
    case 'trains':
      final a = c.between(80, 170);
      var b = c.between(80, 170);
      if ((a - b).abs() < 3) b += 7;
      return c.textChoice(
        key: '$a$b',
        text:
            'Le train A met ${_digital(a)}. Le train B met ${_digital(b)}. '
            'Lequel est le plus rapide ?',
        say: 'Lequel est le plus rapide ?',
        right: a < b ? 'le train A' : 'le train B',
        wrong: const [],
        keepOrder: const ['le train A', 'le train B'],
      );
    case 'secondes':
      final m = c.between(1, 9), s = c.between(1, 11) * 5;
      return _time(
        '$m min $s s = _ s',
        m * 60 + s,
        unit: 's',
        help: '$m × 60 = ${m * 60}, puis + $s',
      );
    case 'hms':
      final m = c.between(2, 57), s = c.between(6, 11) * 5;
      final plus = c.between(7, 11) * 5;
      final total = m * 60 + s + plus;
      return PadQuestion(
        key: '$m$s$plus',
        text: '1 h $m min $s s + $plus s',
        solution: '1 h ${total ~/ 60} min ${total % 60} s',
        answers: [1, total ~/ 60, total % 60].map((v) => v.toDouble()).toList(),
        labels: const ['h', 'min', 's'],
        help:
            '$s + $plus = ${s + plus} secondes, et 60 secondes font 1 minute.',
      );
    default:
      final laps = c.between(3, 6), s = c.between(1, 11) * 5;
      final total = laps * (60 + s);
      return PadQuestion(
        key: '$laps$s',
        text: '$laps tours de 1 min $s s. Combien de temps en tout ?',
        say: '$laps tours de 1 minute $s secondes. Combien de temps en tout ?',
        solution: '${total ~/ 60} min ${total % 60} s',
        answers: [(total ~/ 60).toDouble(), (total % 60).toDouble()],
        labels: const ['min', 's'],
        help: '$laps × $s = ${laps * s} secondes, et $laps minutes.',
      );
  }
}

Question _clocks(
  GenContext c,
  int from,
  int to,
  String right,
  List<String> wrong,
) {
  Visual clock(int t) => ClockVisual((t ~/ 60 - 1) % 12 + 1, t % 60);
  String words(int t) => clockWords((t ~/ 60 - 1) % 12 + 1, t % 60);
  return c.textChoice(
    key: '$from$to',
    text: 'De ${words(from)} à ${words(to)}',
    say: 'De ${words(from)} à ${words(to)}, combien de temps ?',
    visual: RowVisual([clock(from), const TextVisual('→'), clock(to)]),
    right: right,
    wrong: wrong,
    stacked: true,
  );
}

const _days = [
  'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche', //
];
const months = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', //
  'septembre', 'octobre', 'novembre', 'décembre',
];

Question _calendar(GenContext c) {
  switch (c.s('mode')) {
    case 'semaine':
      final year = c.between(2027, 2030), month = c.between(1, 12);
      final day = c.between(1, 20);
      final date = DateTime.utc(year, month, day);
      final (gap, words) = c.pick(const [
        (7, 'Dans une semaine'), (14, 'Dans deux semaines'), //
      ]);
      if (day + gap > DateTime.utc(year, month + 1, 0).day) return _calendar(c);
      String name(int d) =>
          '${_days[(date.weekday - 1 + d - day) % 7]} ${d == 1 ? '1er' : d}';
      return c.textChoice(
        key: '$year$month$day$gap',
        visual: CalendarVisual(year, month, day: day),
        text: 'Aujourd’hui : ${name(day)}. $words ?',
        say: 'Aujourd’hui, c’est le ${name(day)}. $words, quel jour ?',
        right: name(day + gap),
        wrong: [name(day + gap - 1), name(day + gap + 1)],
      );
    case 'mois':
      final m = c.random.nextInt(12);
      if (c.flip) {
        final after = c.flip;
        final right = months[(m + (after ? 1 : -1)) % 12];
        return c.textChoice(
          key: '$m$after',
          text: 'Quel mois vient ${after ? 'après' : 'avant'} ${months[m]} ?',
          say: 'Quel mois vient ${after ? 'après' : 'avant'} ${months[m]} ?',
          right: right,
          wrong: [months[(m + (after ? -1 : 1)) % 12], months[(m + 3) % 12]],
        );
      }
      final length = DateTime.utc(2027, m + 2, 0).day;
      return c.textChoice(
        key: 'j$m',
        text: 'Combien de jours en ${months[m]} ?',
        say: 'Combien de jours en ${months[m]} ?',
        right: '$length',
        wrong: ['28', '30', '31'].where((d) => d != '$length'),
      );
    default:
      final d = c.random.nextInt(7);
      final (offset, text) = c.pick([
        (1, 'Aujourd’hui, c’est ${_days[d]}. Et demain ?'),
        (-1, 'Aujourd’hui, c’est ${_days[d]}. Et hier ?'),
        (1, 'Hier, c’était ${_days[d]}. Et aujourd’hui ?'),
        (2, 'Aujourd’hui, c’est ${_days[d]}. Et dans deux jours ?'),
      ]);
      final right = _days[(d + offset) % 7];
      return c.textChoice(
        key: text,
        text: text,
        say: text,
        right: right,
        wrong: c
            .shuffled(
              {
                _days[(d - offset) % 7],
                _days[d],
                _days[(d + 3) % 7],
              }.where((v) => v != right),
            )
            .take(2),
      );
  }
}

/// Le plus petit nombre de pièces pour [target].
int fewestCoins(int target, List<int> values) {
  var rest = target;
  var count = 0;
  for (final v in [...values]..sort((a, b) => b - a)) {
    count += rest ~/ v;
    rest %= v;
  }
  return count;
}

Question _pay(GenContext c) {
  final coins = c.ints('pieces');
  final step = coins.reduce(min);
  final target = c.between(c.i('min') ~/ step, c.i('max') ~/ step) * step;
  final count = fewestCoins(target, coins);
  final exact = c.b('moins_de_pieces');
  final amount = formatEuros(target);
  return CoinsQuestion(
    key: '$target',
    text: exact ? '$amount, avec $count pièces ou billets' : amount,
    say: exact
        ? 'Donne $amount, avec $count pièces ou billets.'
        : 'Donne $amount.',
    solution: amount,
    target: target,
    offered: coins,
    exactCount: exact ? count : null,
  );
}

Question _change(GenContext c) {
  final cents = c.b('centimes');
  final paid = c.pick(cents ? [500, 1000] : [1000, 2000]);
  final change = cents
      ? c.between(1, 19) * 10
      : c.between(1, paid ~/ 100 - 1) * 100;
  final price = paid - change;
  return CoinsQuestion(
    key: '$price',
    instruction: 'Rends la monnaie.',
    text: 'Prix : ${formatEuros(price)}. On te donne ${formatEuros(paid)}.',
    say:
        'Le prix est ${formatEuros(price)}. On te donne ${formatEuros(paid)}. '
        'Combien rends-tu ?',
    solution: formatEuros(change),
    target: change,
    offered: cents ? const [10, 20, 50, 100, 200] : const [100, 200, 500, 1000],
  );
}

const _tableShapes = ['disque', 'carre', 'triangle'];
const _tableNames = ['ronds', 'carrés', 'triangles'];

/// Tableau à double entrée : la forme donne la ligne, la couleur la colonne.
Question _shapeTable(GenContext c) {
  final n = c.i('taille', 2);
  final colors = c.shuffled([0, 1, 2, 3]).take(n).toList();
  final kinds = c.shuffled(_tableShapes).take(n).toList();
  final places = c.shuffled([for (var i = 0; i < n * n; i++) i]);
  return DragQuestion(
    key: '$colors$kinds$places',
    solution: 'la ligne donne la forme, la colonne donne la couleur',
    single: true,
    items: [
      for (final p in places.take(6))
        DragItem(ShapeVisual(kinds[p ~/ n], color: colors[p % n]), p),
    ],
    zones: [
      for (var p = 0; p < n * n; p++)
        DragZone(
          '',
          rect: (
            (p % n + 1) / (n + 1),
            (p ~/ n + 1) / (n + 1),
            1 / (n + 1),
            1 / (n + 1),
          ),
        ),
    ],
    visual: SceneVisual([
      for (final (i, color) in colors.indexed)
        PlacedVisual(
          ShapeVisual('tache', color: color),
          (i + 1.25) / (n + 1),
          .25 / (n + 1),
          .5 / (n + 1),
          .5 / (n + 1),
        ),
      for (final (i, kind) in kinds.indexed)
        PlacedVisual(
          ShapeVisual(kind, color: -2),
          .25 / (n + 1),
          (i + 1.25) / (n + 1),
          .5 / (n + 1),
          .5 / (n + 1),
        ),
    ], name: 'tableau'),
  );
}

Question _countCells(GenContext c) {
  const colorNames = ['rouges', 'bleus', 'verts'];
  final counts = [for (var i = 0; i < 4; i++) c.between(1, 4)];
  final shapes = c.shuffled([
    for (var i = 0; i < 4; i++)
      for (var k = 0; k < counts[i]; k++)
        ShapeVisual(_tableShapes[i ~/ 2], color: i % 2),
  ]);
  final asked = c.random.nextInt(4);
  // Rouge et rouges : « carrés rouges », « ronds bleus ».
  final name = '${_tableNames[asked ~/ 2]} ${colorNames[asked % 2]}';
  return c.textChoice(
    key: '$counts$asked',
    text: 'Combien de $name ?',
    say: 'Combien de $name ?',
    visual: RowVisual(shapes),
    right: '${counts[asked]}',
    wrong: c.near(counts[asked], 2, min: 0, spread: 1).map((v) => '$v'),
  );
}

const _surveys = [
  (
    'Animaux de la classe',
    ['chats', 'chiens', 'lapins', 'poissons', 'oiseaux'],
  ),
  ('Fruits préférés', ['pommes', 'poires', 'bananes', 'fraises', 'cerises']),
  (
    'Venir à l’école',
    ['à pied', 'en vélo', 'en bus', 'en voiture', 'en train'],
  ),
  ('Sports du club', ['judo', 'foot', 'danse', 'tennis', 'natation']),
];

Question _chart(GenContext c) {
  final step = c.i('graduation', 1);
  final mode = c.pick(c.strings('modes'));
  final curve = mode.startsWith('courbe');
  if (curve) return _curve(c, mode);
  final sales = mode.startsWith('ventes');
  final (title, names) = sales
      ? ('Ventes de livres', ['mai', 'juin', 'juillet', 'août', 'septembre'])
      : c.pick(_surveys);
  final count = c.between(3, 5);
  final labels = sales
      ? names.take(count).toList()
      : c.shuffled(names).take(count).toList();
  final values = <int>[];
  while (values.length < count) {
    final v = step == 1 ? c.between(1, 10) : c.between(1, 8) * step;
    if (!values.contains(v)) values.add(v);
  }
  final Visual visual = c.b('tableau')
      ? TableVisual([
          ['', 'Nombre'],
          for (final (i, l) in labels.indexed) [l, '${values[i]}'],
        ], header: true)
      : ChartVisual(labels, values, step: step == 1 ? 1 : 10, title: title);
  final key = '$title$labels$values$mode';
  final [i, j] = c
      .shuffled([for (var k = 0; k < count; k++) k])
      .take(2)
      .toList();
  final (hi, lo) = values[i] > values[j] ? (i, j) : (j, i);
  Question number(String text, int answer, {String unit = '', int spread = 0}) {
    final wrong = {
      for (final v in values)
        if (v != answer) v,
      answer + step, if (answer > step) answer - step, //
    }..remove(answer);
    String write(int v) => '$v${unit.isEmpty ? '' : ' $unit'}';
    return c.textChoice(
      key: key,
      text: text,
      say: text,
      visual: visual,
      right: write(answer),
      wrong: c.shuffled(wrong).take(2).map(write),
    );
  }

  String of(int k) => labels[k];
  switch (mode) {
    case 'comparer':
      return c.textChoice(
        key: key,
        text: 'Qu’y a-t-il en plus grand nombre : ${of(i)} ou ${of(j)} ?',
        say: 'Qu’y a-t-il en plus grand nombre : ${of(i)} ou ${of(j)} ?',
        visual: visual,
        right: of(hi),
        wrong: [of(lo)],
      );
    case 'maximum':
      final best = values.indexOf(values.reduce(max));
      return c.textChoice(
        key: key,
        text: 'Quel est le plus grand nombre ?',
        say: 'Quel est le plus grand nombre ?',
        visual: visual,
        right: of(best),
        wrong: labels.where((l) => l != of(best)).take(2),
      );
    case 'ecart':
      return number(
        'Combien de plus pour « ${of(hi)} » que pour « ${of(lo)} » ?',
        values[hi] - values[lo],
      );
    case 'total':
      return number(
        'Combien en tout pour « ${of(i)} » et « ${of(j)} » ?',
        values[i] + values[j],
      );
    case 'ventes-total':
      return number(
        'Combien de ventes en ${of(i)} et ${of(j)} ?',
        values[i] + values[j],
      );
    case 'ventes-ecart':
      final price = c.between(2, 5);
      return number(
        'Combien d’euros de plus en ${of(hi)} qu’en ${of(lo)}, '
        'à $price € le livre ?',
        (values[hi] - values[lo]) * price,
        unit: '€',
      );
    case 'ventes-prix':
      final prices = [for (var k = 0; k < count; k++) c.between(2, 6)];
      final answer = values[i] * prices[i];
      return c.textChoice(
        key: key,
        text: 'Combien d’euros ont rapporté les ventes de ${of(i)} ?',
        say: 'Combien d’euros ont rapporté les ventes de ${of(i)} ?',
        visual: ColumnVisual([
          TableVisual([
            ['Mois', ...labels],
            ['Prix', for (final p in prices) '$p €'],
          ], header: true),
          visual,
        ]),
        right: '$answer €',
        wrong: {
          values[i] + prices[i],
          values[j] * prices[i],
          values[i] * prices[j], //
          answer + 10,
        }.where((v) => v != answer).take(2).map((v) => '$v €'),
      );
    default:
      return number('Combien pour « ${of(i)} » ?', values[i]);
  }
}

Question _curve(GenContext c, String mode) {
  const hours = ['8 h', '10 h', '12 h', '14 h', '16 h', '18 h'];
  final top = c.between(2, 4);
  final values = <int>[c.between(4, 10)];
  for (var i = 1; i < 6; i++) {
    values.add(values.last + (i <= top ? 1 : -1) * c.between(1, 4));
  }
  if (values.any((v) => v < 0)) return _curve(c, mode);
  final visual = ChartVisual(
    hours,
    values,
    curve: true,
    step: 1,
    title: 'Température',
  );
  final key = '$values$mode';
  if (mode == 'courbe-sens') {
    final up = c.flip;
    final right = up ? 'de 8 h à ${hours[top]}' : 'de ${hours[top]} à 18 h';
    return c.textChoice(
      key: '$key$up',
      text: 'Quand la température ${up ? 'monte' : 'baisse'}-t-elle ?',
      say: 'Quand la température ${up ? 'monte' : 'baisse'}-t-elle ?',
      visual: visual,
      right: right,
      wrong: [
        up ? 'de ${hours[top]} à 18 h' : 'de 8 h à ${hours[top]}',
        'toute la journée',
      ],
      stacked: true,
    );
  }
  final i = c.random.nextInt(6);
  return c.textChoice(
    key: '$key$i',
    text: 'Quelle température à ${hours[i]} ?',
    say: 'Quelle température à ${hours[i]} ?',
    visual: visual,
    right: '${values[i]} °C',
    wrong: {
      ...values, values[i] + 1, values[i] + 3, //
    }.where((v) => v != values[i]).take(2).map((v) => '$v °C'),
  );
}

Question _bag(GenContext c) {
  switch (c.s('mode')) {
    case 'comparer':
      while (true) {
        final a = MarblesVisual(
          c.between(1, 6),
          c.between(1, 6),
          name: 'sac A',
        );
        final b = MarblesVisual(
          c.between(1, 6),
          c.between(1, 6),
          name: 'sac B',
        );
        final pa = a.red / (a.red + a.blue), pb = b.red / (b.red + b.blue);
        if ((pa - pb).abs() < .15) continue;
        return c.textChoice(
          key: '${a.red}${a.blue}${b.red}${b.blue}',
          text: 'Où a-t-on le plus de chances de tirer une rouge ?',
          say: 'Où a-t-on le plus de chances de tirer une bille rouge ?',
          instruction: 'Compare les deux sacs.',
          visual: RowVisual([a, b]),
          right: pa > pb ? 'sac A' : 'sac B',
          wrong: const [],
          keepOrder: const ['sac A', 'sac B'],
        );
      }
    case 'probable':
      final likely = c.flip;
      final many = c.between(6, 9), few = c.between(1, 2);
      final red = c.flip;
      final bag = MarblesVisual(
        red == likely ? many : few,
        red == likely ? few : many,
      );
      return c.textChoice(
        key: '$many$few$red$likely',
        text: 'Tirer une bille ${red ? 'rouge' : 'bleue'}, c’est…',
        say: 'Tirer une bille ${red ? 'rouge' : 'bleue'}, c’est comment ?',
        visual: bag,
        right: likely ? 'probable' : 'peu probable',
        wrong: const [],
        keepOrder: const ['probable', 'peu probable', 'impossible'],
        stacked: true,
      );
    default:
      final n = c.between(3, 8);
      final redBag = c.flip, askRed = c.flip;
      return c.textChoice(
        key: '$n$redBag$askRed',
        text: 'Tirer une bille ${askRed ? 'rouge' : 'bleue'}, c’est…',
        say: 'Tirer une bille ${askRed ? 'rouge' : 'bleue'}, c’est comment ?',
        visual: MarblesVisual(redBag ? n : 0, redBag ? 0 : n),
        right: redBag == askRed ? 'certain' : 'impossible',
        wrong: const [],
        keepOrder: const ['certain', 'impossible'],
      );
  }
}
