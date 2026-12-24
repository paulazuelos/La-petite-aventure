/// Tracés des signes, dans l'ordre et le sens appris à l'école. Chaque trait
/// est écrit comme un tracé SVG.
class Glyph {
  const Glyph(this.strokes, this.width, this.height);
  final List<String> strokes;
  final double width;
  final double height;
}

/// Capitales et chiffres de Petite école, dans une boîte de 100 × 120, et
/// chemins de la petite section.
const _print = {
  'I': ['M50 10V110'], 'L': ['M30 10V110H76'], 'T': ['M20 10H80', 'M50 10V110'],
  'E': ['M30 10V110', 'M30 10H76', 'M30 60H68', 'M30 110H76'],
  'F': ['M30 10V110', 'M30 10H76', 'M30 60H68'],
  'H': ['M25 10V110', 'M75 10V110', 'M25 60H75'],
  'A': ['M50 10L18 110', 'M50 10L82 110', 'M31 74H69'],
  'V': ['M18 10L50 110L82 10'], 'N': ['M25 110V10L75 110V10'],
  'M': ['M16 110V10L50 72L84 10V110'],
  'K': ['M28 10V110', 'M76 10L28 66', 'M44 50L80 110'],
  'X': ['M20 10L80 110', 'M80 10L20 110'], 'Z': ['M22 10H78L22 110H78'],
  'Y': ['M20 10L50 60', 'M80 10L50 60V110'],
  'W': ['M8 10L29 110L50 42L71 110L92 10'],
  'O': ['M50 10C14 10 14 110 50 110C86 110 86 10 50 10'],
  'C': ['M80 26C66 4 20 6 20 60C20 114 66 116 80 94'],
  'D': ['M28 10V110', 'M28 10C96 10 96 110 28 110'],
  'P': ['M28 10V110', 'M28 10C86 10 86 62 28 62'],
  'B': ['M28 10V110', 'M28 10C80 10 80 58 28 58C88 58 88 110 28 110'],
  'R': ['M28 10V110', 'M28 10C86 10 86 62 28 62L78 110'],
  'G': ['M80 26C66 4 20 6 20 60C20 114 76 116 80 72H56'],
  'J': ['M70 10V84C70 116 24 116 24 88'],
  'Q': ['M50 10C14 10 14 110 50 110C86 110 86 10 50 10', 'M58 86L84 116'],
  'S': ['M78 24C66 4 22 6 22 32C22 58 78 54 78 84C78 116 30 116 20 96'],
  'U': ['M22 10V74C22 116 78 116 78 74V10'],
  '1': ['M34 36L58 10V110'],
  '2': ['M22 36C22 4 78 4 78 36C78 62 22 84 22 110H80'],
  '3': [
    'M24 24C40 2 80 8 76 34C73 54 46 58 46 58C86 58 86 110 50 110C34 110 26 102 22 94',
  ],
  '4': ['M58 10L20 76H84', 'M64 44V110'],
  '5': ['M32 10L28 52C50 40 80 50 80 78C80 112 38 116 22 98', 'M32 10H78'],
  '6': [
    'M72 14C50 4 22 24 22 70C22 104 46 112 52 112C80 112 80 68 52 66C34 64 24 76 22 84',
  ],
  '7': ['M22 10H78L40 110'],
  '8': [
    'M50 10C22 10 22 56 50 60C82 64 80 110 50 110C20 110 20 64 50 60C78 56 78 10 50 10',
  ],
  '9': ['M76 40C76 8 24 8 24 40C24 72 76 72 76 40', 'M76 40V110'],
  '0': ['M50 10C14 10 14 110 50 110C86 110 86 10 50 10'],
  // Chemins magiques.
  'descendre': ['M50 12V108'], 'descendre-gauche': ['M28 12V108'],
  'traverser': ['M12 60H88'], 'traverser-haut': ['M12 34H88'],
  'deux-traits': ['M30 12V108', 'M70 12V108'],
  'deux-routes': ['M12 40H88', 'M12 80H88'],
  'rond': ['M50 14C14 14 14 106 50 106C86 106 86 14 50 14'],
  'petit-rond': ['M50 34C20 34 20 88 50 88C80 88 80 34 50 34'],
  'deux-ronds': [
    'M28 40C8 40 8 80 28 80C48 80 48 40 28 40',
    'M74 40C54 40 54 80 74 80C94 80 94 40 74 40',
  ],
  'grand-rond': ['M50 6C4 6 4 114 50 114C96 114 96 6 50 6'],
  'rond-et-point': ['M50 24C20 24 20 96 50 96C80 96 80 24 50 24', 'M46 60H54'],
  'ponts': ['M8 84C8 30 36 30 36 84C36 30 64 30 64 84C64 30 92 30 92 84'],
  'deux-ponts': ['M10 84C10 20 50 20 50 84C50 20 90 20 90 84'],
  'boucles': [
    'M6 84C40 84 44 30 28 30C12 30 18 84 50 84C82 84 80 30 64 30C48 30 56 84 94 84',
  ],
  'vagues': ['M8 60C20 20 32 20 40 60C48 100 60 100 66 60C72 20 84 20 92 60'],
  'creux': ['M8 36C8 92 36 92 36 36C36 92 64 92 64 36C64 92 92 92 92 36'],
};

Glyph printGlyph(String sign) => Glyph(_print[sign]!, 100, 120);

/// Écriture attachée, tracée pour l'application en attendant le choix d'une
/// police scolaire. Ligne de base à 80, interligne de 35 ; chaque lettre entre
/// et sort à la même hauteur, pour s'attacher à la suivante.
const _cursive = <String, (double, String, List<String>)>{
  'a': (
    56,
    'C8 62 20 46 34 46 C10 42 6 80 22 80 C34 80 38 62 38 46 L38 66 C38 80 48 82 56 72',
    [],
  ),
  'b': (
    52,
    'C20 60 34 20 26 6 C20 -2 13 10 13 40 L13 62 C13 82 36 84 36 62 C36 52 34 48 32 46 C36 56 44 62 52 72',
    [],
  ),
  'c': (42, 'C10 58 22 44 34 50 C18 38 8 56 12 68 C16 84 32 82 42 72', []),
  'd': (
    56,
    'C8 62 20 46 34 46 C10 42 6 80 22 80 C34 80 38 60 38 4 L38 66 C38 80 48 82 56 72',
    [],
  ),
  'e': (40, 'C16 68 30 58 28 50 C26 42 13 44 13 60 C13 78 28 84 40 72', []),
  'f': (
    40,
    'C20 60 34 20 26 6 C20 -2 15 10 15 40 L15 110 C15 128 28 124 26 108 C24 92 20 84 15 78 C24 80 32 78 40 72',
    [],
  ),
  'g': (
    54,
    'C8 62 20 46 34 46 C10 42 6 80 22 80 C34 80 38 62 38 46 L38 108 C38 128 20 126 20 114 C22 98 40 84 54 72',
    [],
  ),
  'h': (
    56,
    'C20 60 34 20 26 6 C20 -2 13 10 13 40 L13 80 C13 56 22 44 32 46 C40 48 38 58 38 68 C38 80 48 82 56 72',
    [],
  ),
  'i': (34, 'L16 46 L16 66 C16 80 26 82 34 72', ['M16 28L17 31']),
  'j': (
    34,
    'L16 46 L16 108 C16 128 0 126 2 112 C6 96 20 84 34 72',
    ['M16 28L17 31'],
  ),
  'k': (
    54,
    'C20 60 34 20 26 6 C20 -2 13 10 13 40 L13 80 C13 60 24 44 32 48 C38 54 26 62 16 62 C28 62 32 82 40 80 C46 80 50 76 54 72',
    [],
  ),
  'l': (
    38,
    'C20 60 34 20 26 6 C20 -2 13 10 13 40 L13 60 C13 80 28 84 38 72',
    [],
  ),
  'm': (
    74,
    'C6 50 14 40 16 52 L16 80 C16 56 22 44 30 46 C36 48 36 56 36 80 C36 56 42 44 50 46 C58 48 56 58 56 68 C56 80 66 82 74 72',
    [],
  ),
  'n': (
    56,
    'C6 50 14 40 16 52 L16 80 C16 56 22 44 32 46 C40 48 38 58 38 68 C38 80 48 82 56 72',
    [],
  ),
  'o': (
    54,
    'C8 60 16 46 26 46 C8 46 8 80 26 80 C44 80 44 46 26 46 C32 58 44 60 54 72',
    [],
  ),
  'p': (54, 'L16 44 L16 124 L16 62 C18 44 38 42 38 62 C38 80 44 82 54 72', []),
  'q': (
    54,
    'C8 62 20 46 34 46 C10 42 6 80 22 80 C34 80 38 62 38 46 L38 124 L38 78 C44 80 50 76 54 72',
    [],
  ),
  'r': (
    46,
    'L14 44 C18 52 26 50 32 48 C30 58 28 66 30 72 C32 80 40 80 46 72',
    [],
  ),
  's': (
    42,
    'L20 44 C18 58 34 64 28 76 C24 82 12 82 8 76 C16 82 30 82 42 72',
    [],
  ),
  't': (36, 'L18 18 L18 64 C18 80 28 82 36 72', ['M8 38L30 38']),
  'u': (
    56,
    'L14 46 L14 64 C14 82 36 82 38 62 L38 46 L38 66 C38 80 48 82 56 72',
    [],
  ),
  'v': (
    54,
    'C6 50 14 40 16 52 C18 70 20 80 26 80 C36 80 40 56 36 46 C42 56 48 64 54 72',
    [],
  ),
  'w': (
    66,
    'L12 46 L12 64 C12 82 30 82 32 62 L32 46 L32 64 C32 82 54 82 52 46 C56 56 62 64 66 72',
    [],
  ),
  'x': (44, 'C10 44 20 44 22 62 C24 82 34 82 44 72', ['M38 46L8 80']),
  'y': (
    54,
    'L14 46 L14 64 C14 82 36 82 38 62 L38 46 L38 108 C38 128 20 126 20 114 C22 98 40 84 54 72',
    [],
  ),
  'z': (44, 'C8 46 18 44 26 50 C34 56 20 72 12 80 C26 74 34 84 44 72', []),
  'é': (
    40,
    'C16 68 30 58 28 50 C26 42 13 44 13 60 C13 78 28 84 40 72',
    ['M18 36L28 24'],
  ),
};

/// Une lettre, une syllabe ou un mot : un seul trait continu, puis les points,
/// accents et barres.
Glyph cursiveGlyph(String text) {
  final first = text[0];
  if (first == first.toUpperCase() && _print.containsKey(first)) {
    // Les grandes lettres attachées attendent le choix de la police : le tracé
    // est celui de la capitale d'imprimerie.
    return printGlyph(text);
  }
  const margin = 10.0;
  var x = margin;
  final body = StringBuffer('M$x 72');
  final marks = <String>[];
  for (final letter in text.split('')) {
    final (width, path, extra) = _cursive[letter]!;
    body.write(' ${_shift(path, x)}');
    marks.addAll(extra.map((mark) => _shift(mark, x)));
    x += width;
  }
  return Glyph(['$body', ...marks], x + margin, 130);
}

/// Décale les abscisses d'un tracé fait de commandes M, L et C.
String _shift(String path, double dx) {
  var isX = true;
  return path.replaceAllMapped(RegExp(r'[MLC]|-?\d+(\.\d+)?'), (match) {
    final token = match[0]!;
    if ('MLC'.contains(token)) {
      isX = true;
      return token;
    }
    final value = isX ? '${double.parse(token) + dx}' : token;
    isX = !isX;
    return value;
  });
}

bool canTrace(String text, {required bool cursive}) => cursive
    ? text.split('').every(_cursive.containsKey) || _print.containsKey(text)
    : _print.containsKey(text);
