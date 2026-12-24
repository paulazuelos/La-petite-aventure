/// Un morceau d'une phrase à dire.
sealed class SpeechPart {
  const SpeechPart();
}

class SpokenText extends SpeechPart {
  const SpokenText(this.text);
  final String text;
  @override
  bool operator ==(Object other) => other is SpokenText && other.text == text;
  @override
  int get hashCode => text.hashCode;
  @override
  String toString() => text;
}

/// Son isolé enregistré : « ch », « ou »…
class SoundPart extends SpeechPart {
  const SoundPart(this.sound);
  final String sound;

  /// Le nom de fichier est le son, sauf pour « é ».
  String get asset =>
      'assets/sounds/phonemes/${sound == 'é' ? 'e-aigu' : sound}.ogg';
  @override
  bool operator ==(Object other) => other is SoundPart && other.sound == sound;
  @override
  int get hashCode => sound.hashCode;
  @override
  String toString() => '<$sound>';
}

class PausePart extends SpeechPart {
  const PausePart(this.duration);
  final Duration duration;
  @override
  bool operator ==(Object other) =>
      other is PausePart && other.duration == duration;
  @override
  int get hashCode => duration.hashCode;
  @override
  String toString() => '<${duration.inMilliseconds} ms>';
}

/// Sons isolés enregistrés. Un autre son est dit par la voix.
const recordedSounds = {
  'a', 'an', 'b', 'ch', 'd', 'é', 'f', 'g', 'i', 'in', 'j', 'k', 'l', 'm', //
  'n', 'o', 'on', 'ou', 'p', 'r', 's', 't', 'u', 'v', 'z',
};

/// Lit `<son:ch>` et `<pause:600>` dans une phrase, et réécrit le reste pour la
/// voix.
List<SpeechPart> parseSpeech(String line) {
  final parts = <SpeechPart>[];
  void add(String text) {
    final spoken = toSpoken(text);
    if (RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(spoken)) {
      parts.add(SpokenText(spoken));
    }
  }

  var start = 0;
  for (final match in RegExp('<(son|pause):([^>]+)>').allMatches(line)) {
    add(line.substring(start, match.start));
    final value = match[2]!;
    if (match[1] == 'pause') {
      parts.add(PausePart(Duration(milliseconds: int.parse(value))));
    } else if (recordedSounds.contains(value)) {
      parts.add(SoundPart(value));
    } else {
      parts.add(SpokenText(value));
    }
    start = match.end;
  }
  add(line.substring(start));
  return parts;
}

const _units = {
  'km/h': 'kilomètres par heure', 'cm²': 'centimètres carrés', //
  'm²': 'mètres carrés', 'km': 'kilomètres', 'dam': 'décamètres',
  'hm': 'hectomètres', 'dm': 'décimètres', 'cm': 'centimètres',
  'mm': 'millimètres', 'kg': 'kilogrammes', 'cL': 'centilitres',
  'dL': 'décilitres', 'mL': 'millilitres', 'min': 'minutes', 'h': 'heures',
  'm': 'mètres', 'g': 'grammes', 'L': 'litres', 't': 'tonnes',
  's': 'secondes', 'c': 'centimes',
};

/// En lettres, comme dans les fractions enregistrées.
const _numerators = [
  'zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', //
  'neuf', 'dix',
];

/// Écrit les signes en toutes lettres : la voix les saute ou les lit mal.
String toSpoken(String text) {
  var t = text
      .replaceAll('*', '')
      .replaceAll(RegExp('[\u00A0\u202F]'), ' ')
      .replaceAll('\n', '. ')
      .replaceAll('« ? »', 'marqué d’un point d’interrogation')
      .replaceAll(RegExp('[«»]'), '');
  // Milliers : « 1 320 » se lit d'un bloc.
  t = t.replaceAllMapped(RegExp(r'(\d) (?=\d{3}(\D|$))'), (m) => m[1]!);
  t = t.replaceAllMapped(RegExp(r'(\d+)/(\d+)'), (m) {
    final (n, d) = (int.parse(m[1]!), int.parse(m[2]!));
    final part = switch (d) {
      2 => 'demi',
      3 => 'tiers',
      4 => 'quart',
      5 => 'cinquième',
      6 => 'sixième',
      7 => 'septième',
      8 => 'huitième',
      9 => 'neuvième',
      10 => 'dixième',
      12 => 'douzième',
      100 => 'centième',
      1000 => 'millième',
      _ => null,
    };
    if (part == null) return '$n sur $d';
    return '${_numerators.elementAtOrNull(n) ?? n} $part${n > 1 && d != 3 ? 's' : ''}';
  });
  t = t.replaceAllMapped(RegExp(r'(\d)[ ]?€'), (m) => '${m[1]} euros');
  final units =
      (_units.keys.toList()..sort((a, b) => b.length.compareTo(a.length)))
          .map(RegExp.escape)
          .join('|');
  t = t.replaceAllMapped(
    RegExp('(\\d) ($units)(?![\\p{L}²/])', unicode: true),
    (m) => '${m[1]} ${_units[m[2]]}',
  );
  for (final MapEntry(key: sign, value: word) in const {
    '×': 'fois',
    '÷': 'divisé par',
    '−': 'moins',
    '+': 'plus',
    '=': 'égale',
    '<': 'est plus petit que',
    '>': 'est plus grand que',
    '→': ', puis',
    '%': 'pour cent',
  }.entries) {
    t = t.replaceAll(sign, ' $word ');
  }
  // Un trou s'entend comme un silence.
  t = t.replaceAll('_', ', ,').replaceAll('…', '...');
  return t.replaceAll(RegExp(' +'), ' ').trim();
}
