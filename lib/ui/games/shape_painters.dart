import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Couleurs des figures, dans l'ordre des indices du contenu : rouge, bleu,
/// vert, jaune, marron, violet.
const shapeColors = [
  Color(0xFFC23B22),
  Color(0xFF1F6FD1),
  Color(0xFF14785A),
  Color(0xFFFFC53D),
  Color(0xFF8A5A2B),
  Color(0xFF7A3FC4),
];

const shapeInk = AppColors.ink;

Paint strokePaint([double width = 3, Color color = shapeInk]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round
  ..color = color;

Paint fillPaint(Color color) => Paint()..color = color;

/// Peintre fait d'une simple fonction.
class DrawPainter extends CustomPainter {
  const DrawPainter(this.draw);
  final void Function(Canvas canvas, Size size) draw;
  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);
  @override
  bool shouldRepaint(DrawPainter oldDelegate) => true;
}

/// Contour d'une figure plane qui remplit [box].
Path shapePath(String kind, Rect box) {
  Path poly(List<(double, double)> points) => Path()
    ..addPolygon([
      for (final (x, y) in points)
        Offset(box.left + x * box.width, box.top + y * box.height),
    ], true);
  Path regular(int sides, {double turn = -pi / 2}) => poly([
    for (var i = 0; i < sides; i++)
      (
        .5 + .5 * cos(turn + i * 2 * pi / sides),
        .5 + .5 * sin(turn + i * 2 * pi / sides),
      ),
  ]);
  return switch (kind) {
    'disque' || 'tache' => Path()..addOval(box),
    'ovale' => Path()..addOval(_inside(box, 1, .62)),
    'carre' => Path()..addRect(box),
    'rectangle' => Path()..addRect(_inside(box, 1, .58)),
    'rectangle-haut' => Path()..addRect(box),
    'triangle' || 'isocele' => poly([(.5, 0), (1, 1), (0, 1)]),
    'equilateral' => poly([(.5, .067), (1, .933), (0, .933)]),
    'triangle-bas' => poly([(0, 0), (1, 0), (.5, 1)]),
    'triangle-rectangle' => poly([(0, 0), (1, 1), (0, 1)]),
    'rectangle-isocele' => poly([(0, 0), (1, 1), (0, 1)]),
    'quelconque' => poly([(.28, .1), (1, .75), (0, .95)]),
    'losange' => poly([(.5, 0), (.86, .5), (.5, 1), (.14, .5)]),
    'trapeze' => poly([(.25, .2), (.75, .2), (1, .8), (0, .8)]),
    'trapeze-bas' => poly([(0, 0), (1, 0), (.75, 1), (.25, 1)]),
    'trapeze-rectangle' => poly([(0, .2), (.6, .2), (1, .8), (0, .8)]),
    'parallelogramme' => poly([(.28, .22), (1, .22), (.72, .78), (0, .78)]),
    'pentagone' => regular(5),
    'hexagone' => regular(6, turn: 0),
    'octogone' => regular(8, turn: pi / 8),
    'demi-disque' =>
      Path()
        ..moveTo(box.left, box.bottom)
        ..arcTo(
          Rect.fromLTWH(box.left, box.top, box.width, box.height * 2),
          pi,
          pi,
          false,
        )
        ..close(),
    'maison' => poly([(0, .45), (.5, 0), (1, .45), (1, 1), (0, 1)]),
    'fleche' => poly([
      (0, .33), (.55, .33), (.55, .08), (1, .5), //
      (.55, .92), (.55, .67), (0, .67),
    ]),
    _ => throw ArgumentError('Figure inconnue : $kind'),
  };
}

Rect _inside(Rect box, double w, double h) => Rect.fromCenter(
  center: box.center,
  width: box.width * w,
  height: box.height * h,
);

/// Figures dessinées en respectant leur cadre, même étiré : pièces de puzzle.
const stretchedShapes = {
  'rectangle-haut', 'demi-disque', 'triangle-bas', 'trapeze-bas', 'tache', //
};

void drawShape(Canvas canvas, Rect box, String kind, int color) {
  final path = shapePath(kind, box.deflate(2));
  if (color >= 0) {
    canvas.drawPath(path, fillPaint(shapeColors[color % shapeColors.length]));
    canvas.drawPath(path, strokePaint(2.5));
  } else {
    canvas.drawPath(
      path,
      fillPaint(color == -1 ? const Color(0xFFEDF3FA) : Colors.white),
    );
    if (color == -1) {
      drawDashed(canvas, path, strokePaint(2.5, const Color(0xFF8193AD)));
    } else {
      canvas.drawPath(path, strokePaint(3));
    }
  }
}

void drawDashed(Canvas canvas, Path path, Paint paint, {double dash = 7}) {
  for (final metric in path.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += dash * 1.8) {
      canvas.drawPath(metric.extractPath(d, d + dash), paint);
    }
  }
}

void drawText(
  Canvas canvas,
  String text,
  Offset center, {
  double size = 18,
  Color color = shapeInk,
  FontWeight weight = FontWeight.w600,
  String font = 'Fredoka',
  Alignment alignment = Alignment.center,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: font,
        fontSize: size,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    center -
        Offset(
          painter.width * (alignment.x + 1) / 2,
          painter.height * (alignment.y + 1) / 2,
        ),
  );
}

/// Cadran avec ses 12 nombres, et les aiguilles si [hour] est donnée. La petite
/// aiguille, rouge et épaisse, avance avec les minutes.
void drawClock(
  Canvas canvas,
  Size size, {
  double? hour,
  double? minute,
  bool ticks = true,
}) {
  final center = size.center(Offset.zero);
  final r = size.shortestSide / 2 - 4;
  canvas.drawCircle(center, r, fillPaint(Colors.white));
  canvas.drawCircle(center, r, strokePaint(r * .05));
  Offset at(double turn, double radius) =>
      center + Offset(sin(turn * 2 * pi), -cos(turn * 2 * pi)) * radius;
  for (var m = 0; m < 60; m++) {
    if (!ticks && m % 5 != 0) continue;
    canvas.drawLine(
      at(m / 60, r * .95),
      at(m / 60, r * (m % 5 == 0 ? .86 : .91)),
      strokePaint(m % 5 == 0 ? r * .03 : r * .012),
    );
  }
  for (var h = 1; h <= 12; h++) {
    drawText(canvas, '$h', at(h / 12, r * .72), size: r * .2);
  }
  if (hour != null) {
    canvas.drawLine(
      center,
      at(hour / 12, r * .42),
      strokePaint(r * .085, shapeColors[0]),
    );
  }
  if (minute != null) {
    canvas.drawLine(
      center,
      at(minute / 60, r * .62),
      strokePaint(r * .055, shapeColors[1]),
    );
  }
  canvas.drawCircle(center, r * .065, fillPaint(shapeInk));
}

/// Étoile à cinq branches, de rayon [radius].
void drawStar(Canvas canvas, Offset center, double radius, Color color) {
  final path = Path()
    ..addPolygon([
      for (var i = 0; i < 10; i++)
        center +
            Offset.fromDirection(
              -pi / 2 + i * pi / 5,
              i.isEven ? radius : radius * .45,
            ),
    ], true);
  canvas.drawPath(path, fillPaint(color));
}
