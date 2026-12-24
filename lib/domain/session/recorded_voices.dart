/// Voix enregistrées, rangées par texte dit (voir `docs/CONTENU.md`).
///
/// Un nombre a deux tons : `21` finit la phrase, `21,` annonce une suite.
class RecordedVoices {
  const RecordedVoices(this._files);

  static const none = RecordedVoices({});

  final Map<String, String> _files;

  /// Les sons à enchaîner pour dire [text], ou `null` : la voix du téléphone
  /// dit alors toute la phrase, pour ne pas mélanger deux voix.
  List<String>? find(String text) {
    if (_files[text] case final file?) return [file];
    return _calculation(text);
  }

  /// Mots qu'on peut enchaîner avec des nombres : « 7 fois 8 égale 56 ».
  static const _words = [
    'Combien font', 'divisé par', 'plus', 'moins', 'fois', 'égale', //
    'virgule', 'euros', 'euro', 'centimes', 'heures', 'heure', 'minutes',
    'secondes',
  ];

  static final _feminine = RegExp('^(heure|minute|seconde)');
  static final _endsWithOne = RegExp(r'^[234568]?1,$');

  static final _token = RegExp(
    r'\s*(?:(\d+)(?:,(\d+))?(?!\d)|(' + _words.join('|') + r')(?![\p{L}]))',
    unicode: true,
  );

  List<String>? _calculation(String text) {
    final line = text.replaceFirst(RegExp(r'\s*[?.!]$'), '');
    final pieces = <String>[];
    var start = 0;
    while (start < line.length) {
      final match = _token.matchAsPrefix(line, start);
      if (match == null) return null;
      final last = match.end == line.length;
      if (match[3] case final word?) {
        // « Vingt et une heures » : le féminin n'est pas enregistré.
        if (_feminine.hasMatch(word) &&
            _endsWithOne.hasMatch('${pieces.lastOrNull}')) {
          return null;
        }
        pieces.add(word);
      } else {
        final (whole, decimals) = (match[1]!, match[2]);
        if (whole.length > 9 || (decimals?.length ?? 0) > 9) return null;
        pieces.addAll(numberPieces(int.parse(whole), decimals == null && last));
        if (decimals != null) {
          pieces.add('virgule');
          // « 3,05 » : trois virgule zéro cinq.
          final rest = decimals.replaceFirst(RegExp('^0+(?=.)'), '');
          for (var i = rest.length; i < decimals.length; i++) {
            pieces.add('0,');
          }
          pieces.addAll(numberPieces(int.parse(rest), last));
        }
      }
      start = match.end;
    }
    final files = [for (final piece in pieces) ?_files[piece]];
    return files.isEmpty || files.length < pieces.length ? null : files;
  }

  /// Les morceaux de [number], jusqu'à 999 999 999. [last] : rien ne suit.
  static List<String> numberPieces(int number, bool last) {
    final (millions, below) = (number ~/ 1000000, number % 1000000);
    final (thousands, units) = (below ~/ 1000, below % 1000);
    return [
      if (millions > 0) ...[
        ..._hundreds(millions, false),
        millions == 1 ? 'million' : 'millions',
      ],
      if (thousands > 0) ...[
        if (thousands > 1) ..._hundreds(thousands, false),
        'mille',
      ],
      if (units > 0 || number == 0) ..._hundreds(units, last),
    ];
  }

  static List<String> _hundreds(int number, bool last) {
    final (hundreds, rest) = (number ~/ 100, number % 100);
    final end = last ? '' : ',';
    return [
      if (hundreds > 0) '${hundreds * 100}${rest > 0 ? ',' : end}',
      if (rest > 0 || hundreds == 0) '$rest$end',
    ];
  }
}
