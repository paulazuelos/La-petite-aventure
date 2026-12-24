/// Un mot illustré, avec ses sons, pour les jeux de sons et de lecture.
class LexWord {
  LexWord({
    required this.word,
    required this.syllables,
    required this.frequency,
    this.image,
    this.ambiguous = false,
    this.regular = false,
  });

  /// `PAPA|p.a/p.a|1|r|img` : mot, syllabes, fréquence, options, image.
  factory LexWord.parse(String line) {
    final [word, sounds, frequency, options, image] = line.split('|');
    return LexWord(
      word: word,
      syllables: [for (final s in sounds.split('/')) s.split('.')],
      frequency: int.parse(frequency),
      ambiguous: options.contains('~'),
      regular: options.contains('r'),
      image: image.isEmpty ? null : image,
    );
  }

  static const vowels = {
    'a', 'i', 'o', 'u', 'é', 'è', 'e', 'eu', 'ou', 'on', 'an', 'in', //
  };

  final String word;
  final List<List<String>> syllables;

  /// De 1, très courant, à 3, plus rare.
  final int frequency;
  final String? image;

  /// Nombre de syllabes discutable à l'oral : exclu des jeux de syllabes.
  final bool ambiguous;

  /// Une lettre par son : l'enfant peut l'écrire seul.
  final bool regular;

  late final List<String> sounds = [for (final s in syllables) ...s];

  /// Dernière voyelle et ce qui suit.
  late final String rhyme = () {
    final last = syllables.last;
    var i = last.length - 1;
    while (i > 0 && !vowels.contains(last[i])) {
      i--;
    }
    return last.sublist(i).join('.');
  }();

  String get firstSyllable => syllables.first.join('.');
}

class Lexicon {
  Lexicon(this.words, this.categories);

  factory Lexicon.fromJson(Map<String, Object?> json) => Lexicon(
    [for (final line in json['mots']! as List) LexWord.parse(line as String)],
    {
      for (final MapEntry(:key, :value) in (json['categories']! as Map).entries)
        key as String: (value as List).cast<String>(),
    },
  );

  final List<LexWord> words;

  /// Images rangées par famille : `animaux`, `fruits`…
  final Map<String, List<String>> categories;

  late final List<LexWord> illustrated = words
      .where((word) => word.image != null)
      .toList();
}
