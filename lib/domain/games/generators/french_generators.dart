import '../../content/lexicon.dart';
import '../conjugation.dart';
import '../glyphs.dart';
import '../image_names.dart';
import '../question.dart';
import '../visual.dart';
import 'bank_generators.dart';
import 'context.dart';

/// Sons, lettres, lecture, conjugaison et tracé.
final Map<String, Generator> frenchGenerators = {
  'syllabes': _syllables,
  'rimes': _rhymes,
  'meme-debut': _sameStart,
  'coller-syllabes': _blend,
  'entendre-son': _hearSound,
  'place-son': _soundPlace,
  'coller-sons': _blendSounds,
  'lettre-prenom': _nameLetter,
  'lettre': _letter,
  'lettre-jumelle': _twinLetter,
  'train-lettres': _alphabet,
  'majuscule-minuscule': _letterCase,
  'lettre-son': _letterSound,
  'mot-image': _wordImage,
  'lire-syllabe': _readSyllable,
  'nommer': _naming,
  'intrus': _oddOne,
  'ranger-familles': _families,
  'position': _position,
  'prenom': _ownName,
  'conjuguer': _conjugate,
  'tracer': _trace,
};

ImageVisual _picture(LexWord word) =>
    ImageVisual(word.image!, caption: word.word.toLowerCase());

/// Choix d'images sans légende : lire le mot donnerait la réponse.
ChoiceQuestion _pictures(
  GenContext c, {
  required String key,
  required LexWord right,
  required Iterable<LexWord> wrong,
  String say = '',
  String text = '',
  Visual? visual,
}) {
  final shown = c.shuffled([right, ...wrong]);
  return ChoiceQuestion(
    key: key,
    text: text,
    say: say,
    visual: visual,
    solution: right.word.toLowerCase(),
    choices: [for (final w in shown) ImageVisual(w.image!)],
    answers: {shown.indexOf(right)},
    choiceSpeech: [for (final w in shown) w.word.toLowerCase()],
  );
}

Question _syllables(GenContext c) {
  final words = c.lexicon.illustrated.where(
    (w) =>
        !w.ambiguous &&
        w.syllables.length >= c.i('min', 1) &&
        w.syllables.length <= c.i('max', 3),
  );
  final word = c.pick(words.toList());
  final n = word.syllables.length;
  return RhythmQuestion(
    key: word.word,
    say: word.word.toLowerCase(),
    visual: _picture(word),
    solution: '$n frappe${n > 1 ? 's' : ''}',
    beats: n,
    demo: c.b('montrer'),
  );
}

Question _rhymes(GenContext c) {
  final words = c.lexicon.illustrated;
  while (true) {
    final model = c.pick(words);
    final same = words
        .where((w) => w != model && w.rhyme == model.rhyme)
        .toList();
    if (same.isEmpty) continue;
    final others = c.shuffled(words.where((w) => w.rhyme != model.rhyme));
    final wrong = <LexWord>[
      if (c.b('piege'))
        ...others.where((w) => w.sounds.first == model.sounds.first).take(1),
    ];
    wrong.addAll(
      others
          .where((w) => !wrong.contains(w))
          .take(c.i('choix', 3) - 1 - wrong.length),
    );
    return _pictures(
      c,
      key: model.word,
      right: c.pick(same),
      wrong: wrong,
      say: model.word.toLowerCase(),
      visual: ImageVisual(model.image!),
    );
  }
}

Question _sameStart(GenContext c) {
  final words = c.lexicon.illustrated;
  while (true) {
    final model = c.pick(words);
    final same = words
        .where((w) => w != model && w.firstSyllable == model.firstSyllable)
        .toList();
    if (same.isEmpty) continue;
    final others = c.shuffled(
      words.where((w) => w.firstSyllable != model.firstSyllable),
    );
    final wrong = <LexWord>[
      if (c.b('piege')) ...others.where((w) => w.rhyme == model.rhyme).take(1),
    ];
    wrong.addAll(
      others
          .where((w) => !wrong.contains(w))
          .take(c.i('choix', 3) - 1 - wrong.length),
    );
    return _pictures(
      c,
      key: model.word,
      right: c.pick(same),
      wrong: wrong,
      say: model.word.toLowerCase(),
      visual: ImageVisual(model.image!),
    );
  }
}

/// Écriture lisible par la voix pour une syllabe orale.
String spokenSyllable(List<String> sounds) {
  const written = {'w': 'ou', 'y': 'i', 'k': 'c', 'é': 'é', 'è': 'ê', 'z': 'z'};
  final text = StringBuffer();
  for (final (i, s) in sounds.indexed) {
    final next = i + 1 < sounds.length ? sounds[i + 1] : '';
    text.write(switch (s) {
      'k' when {'i', 'é', 'è', 'e', 'eu', 'in'}.contains(next) => 'qu',
      'g' when {'i', 'é', 'è', 'e', 'eu', 'in'}.contains(next) => 'gu',
      'o' => 'o',
      _ => written[s] ?? s,
    });
  }
  return '$text';
}

Question _blend(GenContext c) {
  final n = c.i('syllabes', 2);
  final words = c.lexicon.illustrated
      .where((w) => w.syllables.length == n && !w.ambiguous)
      .toList();
  final word = c.pick(words);
  final close = c.shuffled(
    words.where(
      (w) =>
          w != word &&
          w.syllables.any(
            (s) => word.syllables.any((t) => s.join() == t.join()),
          ),
    ),
  );
  final wrong = {
    if (c.b('piege')) ...close.take(1),
    ...c.shuffled(c.lexicon.illustrated.where((w) => w != word)),
  }.take(c.i('choix', 3) - 1);
  return _pictures(
    c,
    key: word.word,
    right: word,
    wrong: wrong,
    say: word.syllables.map(spokenSyllable).join('<pause:800>'),
  );
}

Question _blendSounds(GenContext c) {
  final n = c.i('sons', 3);
  final words = c.lexicon.illustrated
      .where(
        (w) => w.sounds.length == n && w.sounds.every(recordedSounds.contains),
      )
      .toList();
  final word = c.pick(words);
  return _pictures(
    c,
    key: word.word,
    right: word,
    wrong: {
      ...c.shuffled(words.where((w) => w != word)),
      ...c.shuffled(c.lexicon.illustrated.where((w) => w != word)),
    }.take(c.i('choix', 3) - 1),
    say: word.sounds.map((s) => '<son:$s>').join('<pause:600>'),
  );
}

/// Sons isolés enregistrés dans `assets/sounds/`.
const recordedSounds = {
  'a', 'i', 'o', 'u', 'é', 'ou', 'on', 'an', 'in', 'f', 'v', 's', 'z', 'ch', //
  'j', 'l', 'r', 'm', 'n', 'p', 'b', 't', 'd', 'k', 'g',
};

const _closeSounds = {
  'f': 'v', 'v': 'f', 's': 'ch', 'ch': 's', 'z': 'j', 'j': 'z', 'p': 'b', //
  'b': 'p', 't': 'd', 'd': 't', 'k': 'g', 'g': 'k', 'm': 'n', 'n': 'm',
  'on': 'an', 'an': 'on', 'ou': 'u', 'é': 'i', 'in': 'an', 'r': 'l',
};

Question _hearSound(GenContext c) {
  final sound = c.pick(c.strings('sons'));
  final yes = c.index.isEven == (c.random.nextInt(4) != 0);
  final close = _closeSounds[sound];
  final words = c.lexicon.illustrated.where((w) {
    if (w.sounds.contains(sound) != yes) return false;
    return true;
  }).toList();
  final trap = yes || close == null || !c.b('piege')
      ? <LexWord>[]
      : words.where((w) => w.sounds.contains(close)).toList();
  final word = c.pick(trap.isEmpty ? words : trap);
  return c.textChoice(
    key: '$sound${word.word}',
    visual: ImageVisual(word.image!),
    say: '<son:$sound><pause:500>${word.word.toLowerCase()}',
    right: yes ? 'oui' : 'non',
    wrong: const [],
    keepOrder: const ['oui', 'non'],
    solution: yes ? 'oui, on l’entend' : 'non, on ne l’entend pas',
  );
}

Question _soundPlace(GenContext c) {
  final sounds = c.strings('sons');
  final places = c.strings('places');
  while (true) {
    final word = c.pick(c.lexicon.illustrated);
    final sound = c.pick(sounds);
    if (word.sounds.where((s) => s == sound).length != 1) continue;
    if (word.sounds.length < 2) continue;
    final at = word.sounds.indexOf(sound);
    final place = at == 0
        ? 'début'
        : (at == word.sounds.length - 1 ? 'fin' : 'milieu');
    if (!places.contains(place)) continue;
    return c.textChoice(
      key: '$sound${word.word}',
      visual: ImageVisual(word.image!),
      say: '<son:$sound><pause:500>${word.word.toLowerCase()}',
      right: place,
      wrong: const [],
      keepOrder: places,
    );
  }
}

String _capital(String text) => text.toUpperCase();

const _alphabetLetters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Nom d'une lettre, écrit pour être bien dit par la voix.
String letterName(String letter) => switch (letter.toUpperCase()) {
  'A' => 'a',
  'B' => 'bé',
  'C' => 'cé',
  'D' => 'dé',
  'E' => 'eux', //
  'F' => 'effe',
  'G' => 'gé',
  'H' => 'hache',
  'I' => 'i',
  'J' => 'ji',
  'K' => 'ka',
  'L' => 'elle',
  'M' => 'emme',
  'N' => 'enne',
  'O' => 'oh',
  'P' => 'pé',
  'Q' => 'Q',
  'R' => 'erre',
  'S' => 'esse',
  'T' => 'té',
  'U' => 'u',
  'V' => 'vé',
  'W' => 'double vé',
  'X' => 'ixe',
  'Y' => 'i grec',
  'Z' => 'zède',
  'É' => 'é accent aigu',
  'È' => 'è accent grave',
  _ => letter,
};

const _twins = [
  'EFLH', 'OQCG', 'MNW', 'PRB', 'VWY', 'ILT', 'KXY', 'UVJ', 'SZC', 'DOB', //
];
const _lowerTwins = ['bdpqha', 'nuhmrv', 'iljtfk', 'aoeceg', 'mnwuvh'];

ChoiceQuestion _letters(
  GenContext c,
  String right,
  Iterable<String> wrong, {
  String? key,
  String text = '',
  String? say,
  Visual? visual,
  String? instruction,
}) {
  final shown = c.shuffled([right, ...wrong]);
  return ChoiceQuestion(
    key: key ?? right,
    text: text,
    say: say ?? letterName(right),
    visual: visual,
    instruction: instruction,
    solution: right,
    choices: [for (final l in shown) TextVisual(l)],
    answers: {shown.indexOf(right)},
    choiceSpeech: [for (final l in shown) letterName(l)],
  );
}

String _stripAccents(String text) {
  const from = 'ÀÂÄÇÉÈÊËÎÏÔÖÙÛÜŸ', to = 'AAACEEEEIIOOUUUY';
  return text
      .split('')
      .map((l) => from.contains(l) ? to[from.indexOf(l)] : l)
      .join();
}

Question _nameLetter(GenContext c) {
  final letters = _stripAccents(_capital(c.childName))
      .split('')
      .where(_alphabetLetters.contains)
      .toList();
  final name = letters.isEmpty ? ['L', 'I', 'N', 'A'] : letters;
  final right = c.b('premiere') ? name.first : c.pick(name);
  final wrong = c
      .shuffled(_alphabetLetters.split('').where((l) => !name.contains(l)))
      .take(c.i('choix', 3) - 1);
  return _letters(
    c,
    right,
    wrong,
    // Un prénom court redemande la même lettre, avec d'autres leurres.
    key: '$right${wrong.join()}',
    visual: TextVisual(name.join()),
    instruction: c.b('premiere')
        ? 'Touche la première lettre de ton prénom.'
        : 'Touche la lettre que tu entends.',
    say: c.b('premiere') ? '' : letterName(right),
  );
}

Question _letter(GenContext c) {
  final pool = c.s('lettres', _alphabetLetters).split('');
  final right = c.pick(pool);
  const rhymes = 'BCDGPTVW';
  final candidates = _alphabetLetters
      .split('')
      .where(
        (l) =>
            l != right &&
            (pool.length > 6 || pool.contains(l)) &&
            (c.b('piege') || !(rhymes.contains(l) && rhymes.contains(right))),
      );
  return _letters(c, right, c.shuffled(candidates).take(c.i('choix', 3) - 1));
}

Question _twinLetter(GenContext c) {
  final lower = c.b('minuscules');
  final group = c.pick(lower ? _lowerTwins : _twins).split('');
  final right = c.pick(group);
  final count = c.i('choix', 3) - 1;
  final Iterable<String> pool = c.b('differentes')
      ? _alphabetLetters.split('').where((l) => !group.contains(l))
      : {
          ...group,
          ...(lower ? _alphabetLetters.toLowerCase() : _alphabetLetters).split(
            '',
          ),
        }.where((l) => l != right);
  // Les lettres proches d'abord, le reste pour compléter.
  final wrong = c.b('differentes')
      ? c.shuffled(pool).take(count)
      : pool.take(count);
  return _letters(c, right, wrong, visual: TextVisual(right), say: '');
}

Question _alphabet(GenContext c) {
  final last = _alphabetLetters.indexOf(c.s('jusqu_a', 'Z'));
  final start = c.between(0, last - 3);
  final hole = c.between(1, 3);
  final row = [for (var i = 0; i < 4; i++) _alphabetLetters[start + i]];
  final right = row[hole];
  final wrong = c
      .shuffled([
        for (var i = start - 3; i <= start + 7; i++)
          if (i >= 0 && i <= last && !row.contains(_alphabetLetters[i]))
            _alphabetLetters[i],
      ])
      .take(2);
  final shown = [for (final (i, l) in row.indexed) i == hole ? '_' : l];
  return _letters(
    c,
    right,
    wrong,
    key: '$start$hole',
    text: shown.join('  '),
    say: [for (final l in shown) l == '_' ? '<pause:600>' : letterName(l)]
        .join(', '),
  );
}

Question _letterCase(GenContext c) {
  final right = c.pick(c.s('lettres', _alphabetLetters).split(''));
  final lower = right.toLowerCase();
  final group = _lowerTwins.firstWhere(
    (g) => g.contains(lower),
    orElse: () => 'aeiou',
  );
  final wrong = {
    ...group.split(''),
    ...c.shuffled('aeounrstlmbd'.split('')),
  }.where((l) => l != lower).take(2);
  final cursive = c.b('cursive') && c.flip;
  final shown = c.shuffled([lower, ...wrong]);
  return ChoiceQuestion(
    key: '$right$cursive',
    visual: TextVisual(right),
    say: letterName(right),
    solution: '$right et $lower',
    choices: [for (final l in shown) TextVisual(l, cursive: cursive)],
    answers: {shown.indexOf(lower)},
    choiceSpeech: [for (final _ in shown) ''],
  );
}

Question _letterSound(GenContext c) {
  final right = c.pick(c.s('lettres').split(''));
  // C, K, Q d'une part, G et J de l'autre, peuvent faire le même bruit.
  const same = ['CKQ', 'GJ', 'SCZ', 'IY', 'VW'];
  final wrong = c
      .shuffled(
        'AIOUFVSZJLRMNPBTDK'
            .split('')
            .where(
              (l) =>
                  l != right &&
                  !same.any((s) => s.contains(l) && s.contains(right)),
            ),
      )
      .take(c.i('choix', 3) - 1);
  return _letters(c, right, wrong, say: '<son:${right.toLowerCase()}>');
}

Question _wordImage(GenContext c) {
  final maxLength = c.i('lettres_max', 5);
  final minLength = c.i('lettres_min', 2);
  final words = c.lexicon.illustrated
      .where((w) => w.word.length <= maxLength && w.word.length >= minLength)
      .where((w) => !c.b('reguliers') || w.regular || w.frequency == 1)
      .toList();
  final limited = c.i('mots') > 0 ? words.take(c.i('mots')).toList() : words;
  final word = c.pick(limited);
  final pool = c.lexicon.illustrated.where((w) => w != word).toList();
  // Les leurres commencent si possible par la même lettre.
  final close = c.shuffled(pool.where((w) => w.word[0] == word.word[0]));
  final wrong = {
    ...close.take(1),
    ...c.shuffled(pool),
  }.take(c.i('choix', 3) - 1);
  final written = c.b('capitales') ? word.word : word.word.toLowerCase();
  if (c.b('entendu')) {
    final shown = c.shuffled([word, ...wrong]);
    return ChoiceQuestion(
      key: word.word,
      say: word.word.toLowerCase(),
      instruction: 'Touche le mot que tu entends.',
      solution: word.word.toLowerCase(),
      choices: [for (final w in shown) TextVisual(w.word.toLowerCase())],
      answers: {shown.indexOf(word)},
    );
  }
  return _pictures(c, key: word.word, right: word, wrong: wrong, text: written);
}

Question _readSyllable(GenContext c) {
  final consonants = 'lmrpfvstnbdj'.split('');
  const vowels = ['a', 'i', 'o', 'u', 'é'];
  final String right;
  final List<String> wrong;
  switch (c.s('mode')) {
    case 'inverse':
      final k = c.pick(['l', 'r', 's', 'f']);
      final v = c.pick(['a', 'i', 'o', 'u']);
      final other = c.pick(vowels.where((x) => x != v).toList());
      final reversed = c.flip;
      right = reversed ? '$v$k' : '$k$v';
      wrong = [reversed ? '$k$v' : '$v$k', '$k$other'];
    case 'double':
      final k = c.pick(['b', 'p', 't', 'f', 'c', 'g']);
      final v = c.pick(['a', 'i', 'o', 'u']);
      final link = c.pick(k == 't' ? ['r'] : ['r', 'l']);
      right = '$k$link$v';
      wrong = [
        '$k$v$link',
        k == 't' ? 'd$link$v' : '$k${link == 'r' ? 'l' : 'r'}$v',
      ];
    default:
      final k = c.pick(consonants);
      final [v, other] = c.shuffled(vowels).take(2).toList();
      right = '$k$v';
      wrong = ['$k$other'];
  }
  return c.textChoice(key: right, right: right, wrong: wrong, say: right);
}

Question _naming(GenContext c) {
  final names = c.lexicon.categories[c.pick(c.strings('familles'))]!;
  final shown = c.shuffled(names).take(c.i('choix', 3)).toList();
  final right = c.pick(shown);
  String say(String image) => imageNames[image] ?? image;
  return ChoiceQuestion(
    key: right,
    say: say(right),
    solution: say(right),
    choices: [for (final name in shown) ImageVisual(name)],
    answers: {shown.indexOf(right)},
    choiceSpeech: [for (final name in shown) say(name)],
  );
}

Question _oddOne(GenContext c) {
  final [a, b] = c.shuffled(c.strings('familles')).take(2).toList();
  final group = c
      .shuffled(c.lexicon.categories[a]!)
      .take(c.i('choix', 4) - 1)
      .toList();
  final odd = c.pick(
    c.lexicon.categories[b]!.where((n) => !group.contains(n)).toList(),
  );
  final shown = c.shuffled([...group, odd]);
  return ChoiceQuestion(
    key: '$odd${group.join()}',
    solution: '${imageNames[odd]!} : les autres sont des $a'.replaceAll(
      '-',
      ' ',
    ),
    choices: [for (final n in shown) ImageVisual(n)],
    answers: {shown.indexOf(odd)},
    choiceSpeech: [for (final n in shown) imageNames[n]!],
  );
}

Question _families(GenContext c) {
  final boxes = c
      .shuffled(c.strings('familles'))
      .take(c.i('boites', 2))
      .toList();
  final count = c.i('objets', 6);
  final items = <DragItem>[];
  for (var i = 0; i < count; i++) {
    final zone = i % boxes.length;
    final used = items.map((item) => item.visual.label).toSet();
    final name = c.pick(
      c.lexicon.categories[boxes[zone]]!
          .where((n) => !used.contains(imageNames[n]))
          .toList(),
    );
    items.add(DragItem(ImageVisual(name), zone, speech: imageNames[name]!));
  }
  return DragQuestion(
    key: items.map((i) => i.visual.label).join(),
    solution: boxes.join(', '),
    items: c.shuffled(items),
    zones: [for (final box in boxes) DragZone(box, speech: box)],
  );
}

/// Placer le chat par rapport à un objet, sur une scène à zones.
Question _position(GenContext c) {
  const zones = {
    'sur': (.36, .02, .28, .3),
    'sous': (.36, .7, .28, .3),
    'dans': (.38, .37, .24, .26),
    'à côté de': (.7, .36, .28, .3),
    'devant': (.36, .66, .28, .3),
    'derrière': (.36, .06, .28, .3),
    'au-dessus de': (.36, .0, .28, .28),
    'au-dessous de': (.36, .72, .28, .28),
    'entre': (.36, .36, .28, .3),
  };
  final words = c.strings('mots');
  final word = c.pick(words);
  final between = word == 'entre';
  final object = c.pick(const [
    ('cadeau', 'la boîte', 'de la boîte'),
    ('arbre', 'l’arbre', 'de l’arbre'),
    ('maison', 'la maison', 'de la maison'),
    ('chaise', 'la chaise', 'de la chaise'),
    ('voiture', 'la voiture', 'de la voiture'),
  ]);
  final sentence = between
      ? 'Mets le chat entre les deux.'
      : 'Mets le chat ${word.endsWith(' de') ? '${word.substring(0, word.length - 3)} ${object.$3}' : '$word ${object.$2}'}.';
  final others = words.where((w) => w != word);
  final shown = [word, ...others];
  final objectView = ImageVisual(object.$1);
  return DragQuestion(
    key: sentence,
    text: sentence,
    say: sentence,
    solution: sentence.replaceFirst('Mets le chat', 'Le chat est'),
    single: true,
    visual: SceneVisual([
      if (words.contains('entre')) ...[
        PlacedVisual(objectView, .02, .34, .32, .34),
        PlacedVisual(objectView, .66, .34, .32, .34),
      ] else
        PlacedVisual(objectView, .34, .33, .32, .34),
    ], name: 'scène'),
    items: const [DragItem(ImageVisual('chat'), 0, speech: 'le chat')],
    zones: [
      for (final w in shown)
        DragZone(
          '',
          // Avec « entre », les autres places entourent l'objet de gauche.
          rect: words.contains('entre') && w != 'entre'
              ? (.04, zones[w]!.$2, .28, .28)
              : zones[w],
        ),
    ],
  );
}

Question _ownName(GenContext c) {
  final name = _capital(c.childName)
      .split('')
      .where((l) => l.trim().isNotEmpty)
      .toList();
  return LettersQuestion(
    // Le même mot revient à chaque question : seules les tuiles changent.
    key: '${c.index}',
    say: '',
    solution: name.join(),
    answer: name,
    tiles: c.shuffled([...name, ...extraLetters(c, name, c.i('en_trop'))]),
    model: switch (c.s('modele')) {
      'visible' => WordModel.visible,
      'bref' => WordModel.brief,
      _ => WordModel.hidden,
    },
  );
}

const _pronounsWithNoun = {
  2: ['il', 'elle', 'Léo', 'ma sœur'],
  5: ['ils', 'elles', 'les enfants', 'mes amis'],
};

Question _conjugate(GenContext c) {
  final verb = c.pick(c.strings('verbes'));
  final tenses = c.strings('temps');
  final tense = Tense.values.byName(c.pick(tenses));
  final persons = c.ints('personnes').isEmpty
      ? const [0, 1, 2, 3, 4, 5]
      : c.ints('personnes');
  final person = c.pick(persons);
  // Le genre compte pour l'accord avec être.
  final feminine = c.flip && person % 3 == 2;
  final right = conjugate(verb, tense, person, feminine: feminine);
  final pronoun = switch (person) {
    0 => 'je',
    1 => 'tu',
    3 => 'nous',
    4 => 'vous',
    _ =>
      c.b('groupes')
          ? c.pick(
              _pronounsWithNoun[person]!.where((p) {
                final isFeminine =
                    p == 'elle' || p == 'elles' || p == 'ma sœur';
                return isFeminine == feminine;
              }).toList(),
            )
          : (person == 2
                ? (feminine ? 'elle' : 'il')
                : (feminine ? 'elles' : 'ils')),
  };
  final wrong = <String>{
    for (final p in c.shuffled([0, 1, 2, 3, 4, 5]).take(4))
      conjugate(verb, tense, p, feminine: feminine),
    for (final t in tenses)
      if (t != tense.name)
        conjugate(verb, Tense.values.byName(t), person, feminine: feminine),
    if (c.strings('verbes').length == 2 && c.b('autre_verbe'))
      for (final v in c.strings('verbes'))
        if (v != verb) conjugate(v, tense, person, feminine: feminine),
    if (c.b('fautes')) ...commonMistakes(verb, tense, person),
  }..remove(right);
  final elide = person == 0 && 'aeiouéèêhy'.contains(right[0]);
  final marker = c.b('reperes') || tenses.length > 1
      ? '${c.pick(timeMarkers[tense]!)}, '
      : '';
  final start = '$marker${elide ? 'j’' : '$pronoun '}';
  final sentence = '${start[0].toUpperCase()}${start.substring(1)}_';
  return c.textChoice(
    key: '$verb$tense$pronoun',
    text: '$sentence\n($verb, ${tense.label})',
    say:
        '$verb, ${tense == Tense.imparfait ? 'à l’' : 'au '}${tense.label}.'
        '<pause:250>${sentence.replaceFirst('_', '<pause:500>')}',
    right: right,
    wrong: c.shuffled(wrong).take(2),
    solution: sentence.replaceFirst('_', right),
    stacked: right.length > 10,
  );
}

Question _trace(GenContext c) {
  final text = c.pick(c.strings('signes'));
  final cursive = c.b('attache');
  final glyph = cursive ? cursiveGlyph(text) : printGlyph(text);
  return TraceQuestion(
    key: text,
    say: c.b('chemins') ? '' : (text.length == 1 ? letterName(text) : text),
    solution: c.b('chemins') ? 'le chemin est suivi' : text,
    strokes: glyph.strokes,
    width: glyph.width,
    height: glyph.height,
    corridor: c.i('couloir', 48).toDouble(),
    showModel: !c.b('sans_modele'),
    lines: cursive,
  );
}
