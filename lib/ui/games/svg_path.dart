import 'dart:ui';

/// Convertit un tracé SVG en chemin Flutter. Seules les commandes absolues
/// employées par `glyphs.dart` sont lues : M, L, H, V, C et Z.
Path parseSvgPath(String source) {
  final tokens = RegExp(r'[A-Za-z]|-?\d*\.?\d+')
      .allMatches(source)
      .map((match) => match[0]!)
      .toList();
  final path = Path();
  var i = 0;
  var command = '';
  var (x, y) = (0.0, 0.0);
  double number() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    switch (command) {
      case 'M':
        (x, y) = (number(), number());
        path.moveTo(x, y);
        command = 'L';
      case 'L':
        (x, y) = (number(), number());
        path.lineTo(x, y);
      case 'H':
        x = number();
        path.lineTo(x, y);
      case 'V':
        y = number();
        path.lineTo(x, y);
      case 'C':
        final (x1, y1, x2, y2) = (number(), number(), number(), number());
        (x, y) = (number(), number());
        path.cubicTo(x1, y1, x2, y2, x, y);
      case 'Z':
        path.close();
      default:
        throw FormatException('Commande de tracé inconnue', source);
    }
  }
  return path;
}

/// Points réguliers le long d'un tracé, un tous les [step].
List<Offset> samplePath(Path path, {double step = 4}) {
  final points = <Offset>[];
  for (final metric in path.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += step) {
      points.add(metric.getTangentForOffset(d)!.position);
    }
    points.add(metric.getTangentForOffset(metric.length)!.position);
  }
  return points;
}
