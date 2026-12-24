/// Temps utilisés du CP au CM2.
enum Tense {
  present('présent'),
  imparfait('imparfait'),
  futur('futur'),
  passeCompose('passé composé'),
  passeSimple('passé simple'),
  plusQueParfait('plus-que-parfait');

  const Tense(this.label);
  final String label;
}

/// Mots qui lèvent le doute sur le temps.
const timeMarkers = {
  Tense.present: ['aujourd’hui', 'maintenant'],
  Tense.imparfait: ['avant', 'autrefois', 'chaque été'],
  Tense.futur: ['demain', 'bientôt', 'plus tard'],
  Tense.passeCompose: ['hier', 'ce matin'],
  Tense.passeSimple: ['soudain', 'ce jour-là'],
  Tense.plusQueParfait: ['la veille', 'ce jour-là, avant midi'],
};

class _Verb {
  const _Verb(
    this.present,
    this.imperfectStem,
    this.futureStem,
    this.participle,
    this.simplePast, {
    this.withEtre = false,
  });
  final List<String> present;
  final String imperfectStem;
  final String futureStem;
  final String participle;

  /// Troisièmes personnes, singulier et pluriel.
  final (String, String) simplePast;
  final bool withEtre;
}

const _irregular = {
  'être': _Verb(
    ['suis', 'es', 'est', 'sommes', 'êtes', 'sont'],
    'ét',
    'ser',
    'été',
    ('fut', 'furent'),
  ),
  'avoir': _Verb(
    ['ai', 'as', 'a', 'avons', 'avez', 'ont'],
    'av',
    'aur',
    'eu',
    ('eut', 'eurent'),
  ),
  'faire': _Verb(
    ['fais', 'fais', 'fait', 'faisons', 'faites', 'font'],
    'fais',
    'fer',
    'fait',
    ('fit', 'firent'),
  ),
  'aller': _Verb(
    ['vais', 'vas', 'va', 'allons', 'allez', 'vont'],
    'all',
    'ir',
    'allé',
    ('alla', 'allèrent'),
    withEtre: true,
  ),
  'dire': _Verb(
    ['dis', 'dis', 'dit', 'disons', 'dites', 'disent'],
    'dis',
    'dir',
    'dit',
    ('dit', 'dirent'),
  ),
  'venir': _Verb(
    ['viens', 'viens', 'vient', 'venons', 'venez', 'viennent'],
    'ven',
    'viendr',
    'venu',
    ('vint', 'vinrent'),
    withEtre: true,
  ),
  'voir': _Verb(
    ['vois', 'vois', 'voit', 'voyons', 'voyez', 'voient'],
    'voy',
    'verr',
    'vu',
    ('vit', 'virent'),
  ),
  'pouvoir': _Verb(
    ['peux', 'peux', 'peut', 'pouvons', 'pouvez', 'peuvent'],
    'pouv',
    'pourr',
    'pu',
    ('put', 'purent'),
  ),
  'vouloir': _Verb(
    ['veux', 'veux', 'veut', 'voulons', 'voulez', 'veulent'],
    'voul',
    'voudr',
    'voulu',
    ('voulut', 'voulurent'),
  ),
  'prendre': _Verb(
    ['prends', 'prends', 'prend', 'prenons', 'prenez', 'prennent'],
    'pren',
    'prendr',
    'pris',
    ('prit', 'prirent'),
  ),
  'partir': _Verb(
    ['pars', 'pars', 'part', 'partons', 'partez', 'partent'],
    'part',
    'partir',
    'parti',
    ('partit', 'partirent'),
    withEtre: true,
  ),
};

const _withEtre = {
  'arriver',
  'tomber',
  'rentrer',
  'rester',
  'entrer',
  'monter',
};

/// Verbes en -er, avec -cer, -ger et -yer ; verbes en -ir comme finir ; et les
/// verbes irréguliers du programme.
_Verb _verb(String infinitive) {
  if (_irregular[infinitive] case final verb?) return verb;
  final stem = infinitive.substring(0, infinitive.length - 2);
  if (infinitive.endsWith('ir')) {
    return _Verb(
      [
        '${stem}is',
        '${stem}is',
        '${stem}it',
        '${stem}issons',
        '${stem}issez',
        '${stem}issent',
      ],
      '${stem}iss',
      infinitive,
      '${stem}i',
      ('${stem}it', '${stem}irent'),
    );
  }
  if (!infinitive.endsWith('er')) {
    throw ArgumentError('Verbe inconnu : $infinitive');
  }
  // « nous mangeons », « nous lançons » : la consonne garde son bruit.
  final soft = infinitive.endsWith('ger')
      ? '${stem}e'
      : infinitive.endsWith('cer')
      ? '${stem.substring(0, stem.length - 1)}ç'
      : stem;
  final light = infinitive.endsWith('yer')
      ? '${stem.substring(0, stem.length - 1)}i'
      : stem;
  return _Verb(
    [
      '${light}e',
      '${light}es',
      '${light}e',
      '${soft}ons',
      '${stem}ez',
      '${light}ent',
    ],
    soft,
    infinitive.endsWith('yer') ? '${light}er' : infinitive,
    '$stemé',
    ('${soft}a', '$stemèrent'),
    withEtre: _withEtre.contains(infinitive),
  );
}

bool usesEtre(String infinitive) => _verb(infinitive).withEtre;

/// Forme du verbe sans son pronom. [person] va de 0 (je) à 5 (ils, elles).
String conjugate(
  String infinitive,
  Tense tense,
  int person, {
  bool feminine = false,
}) {
  final verb = _verb(infinitive);
  String compound(Tense auxiliary) {
    final helper = conjugate(
      verb.withEtre ? 'être' : 'avoir',
      auxiliary,
      person,
    );
    return '$helper ${participle(infinitive, person, feminine: feminine)}';
  }

  switch (tense) {
    case Tense.present:
      return verb.present[person];
    case Tense.imparfait:
      const endings = ['ais', 'ais', 'ait', 'ions', 'iez', 'aient'];
      // « nous mangions », « nous lancions » : ni e ni ç devant i.
      final stem = person == 3 || person == 4
          ? _hardStem(infinitive, verb.imperfectStem)
          : verb.imperfectStem;
      return '$stem${endings[person]}';
    case Tense.futur:
      const endings = ['ai', 'as', 'a', 'ons', 'ez', 'ont'];
      return '${verb.futureStem}${endings[person]}';
    case Tense.passeCompose:
      return compound(Tense.present);
    case Tense.plusQueParfait:
      return compound(Tense.imparfait);
    case Tense.passeSimple:
      return person < 3 ? verb.simplePast.$1 : verb.simplePast.$2;
  }
}

String _hardStem(String infinitive, String stem) =>
    infinitive.endsWith('ger') || infinitive.endsWith('cer')
    ? infinitive.substring(0, infinitive.length - 2)
    : stem;

/// Participe passé, accordé avec le sujet quand l'auxiliaire est être.
String participle(String infinitive, int person, {bool feminine = false}) {
  final verb = _verb(infinitive);
  if (!verb.withEtre) return verb.participle;
  return '${verb.participle}${feminine ? 'e' : ''}${person >= 3 ? 's' : ''}';
}

/// Fautes courantes, proposées comme leurres à partir du palier 2.
List<String> commonMistakes(String infinitive, Tense tense, int person) => [
  if (tense == Tense.present && person == 4)
    ...switch (infinitive) {
      'faire' => ['faisez'],
      'dire' => ['disez'],
      _ => <String>[],
    },
  if (tense == Tense.futur && infinitive == 'aller')
    'aller${const ['ai', 'as', 'a', 'ons', 'ez', 'ont'][person]}',
  if (tense == Tense.present && person == 3 && infinitive.endsWith('ger'))
    '${infinitive.substring(0, infinitive.length - 2)}ons',
  if (tense == Tense.present && person == 3 && infinitive.endsWith('cer'))
    '${infinitive.substring(0, infinitive.length - 2)}ons',
  if ((tense == Tense.passeCompose || tense == Tense.plusQueParfait) &&
      infinitive == 'prendre')
    '${conjugate('avoir', tense == Tense.passeCompose ? Tense.present : Tense.imparfait, person)} prendu',
  if ((tense == Tense.passeCompose || tense == Tense.plusQueParfait) &&
      usesEtre(infinitive))
    '${conjugate('avoir', tense == Tense.passeCompose ? Tense.present : Tense.imparfait, person)} ${participle(infinitive, 0)}',
];
