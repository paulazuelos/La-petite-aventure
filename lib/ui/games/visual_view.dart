import 'dart:math';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/games/glyphs.dart';
import '../../domain/games/visual.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'shape_painters.dart';
import 'statement_text.dart';
import 'svg_path.dart';

/// Dessine un [Visual] à sa taille naturelle. L'appelant le réduit au besoin
/// avec un [FittedBox].
class VisualView extends StatelessWidget {
  const VisualView(this.visual, {super.key, this.fontSize = 28});

  final Visual visual;

  /// Taille des textes à lire.
  final double fontSize;

  static Widget image(String name, double size) =>
      SvgPicture.asset('assets/images/$name.svg', width: size, height: size);

  @override
  Widget build(BuildContext context) => Semantics(
    label: visual is TextVisual ? null : visual.label,
    image: visual is! TextVisual,
    child: ExcludeSemantics(
      excluding: visual is! TextVisual,
      child: _build(context),
    ),
  );

  Widget _paint(double w, double h, void Function(Canvas, Size) draw) =>
      CustomPaint(size: Size(w, h), painter: DrawPainter(draw));

  Widget _build(BuildContext context) => switch (visual) {
    TextVisual(:final text, cursive: true) => _cursive(text),
    TextVisual(:final text) => StatementText(text, fontSize: fontSize),
    ImageVisual(:final name, :final caption) =>
      caption == null
          ? image(name, 120)
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                image(name, 120),
                Text(
                  caption,
                  style: readingStyle.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    final ObjectsVisual v => _objects(v),
    final DiceVisual v => _dice(v),
    FingersVisual(:final count) => _paint(count > 5 ? 230 : 110, 130, (
      canvas,
      _,
    ) {
      _hand(canvas, Offset.zero, min(count, 5), mirrored: false);
      if (count > 5) {
        _hand(canvas, const Offset(120, 0), count - 5, mirrored: true);
      }
    }),
    final ShapeVisual v => _paint(110, 110, (canvas, size) {
      canvas.translate(55, 55);
      canvas.rotate(v.angle * pi / 180);
      // Une figure tournée doit tenir dans le même cadre.
      final side = v.angle == 0 ? 104.0 : 80.0;
      canvas.scale(v.scale);
      drawShape(
        canvas,
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        v.kind,
        v.color,
      );
    }),
    SolidVisual(:final kind) => SvgPicture.asset(
      'assets/solids/$kind.svg',
      width: 116,
      height: 116,
    ),
    final NetVisual v => _net(v),
    SolidNetVisual(:final kind) => _paint(
      150,
      130,
      (canvas, size) => _solidNet(canvas, kind),
    ),
    final FractionVisual v =>
      v.pie
          ? _paint(120, 120, (canvas, size) => _pie(canvas, size, v))
          : _paint(
              max(240, v.denominator * 26),
              64,
              (canvas, size) => _bar(canvas, size, v),
            ),
    final AngleVisual v => _paint(130, 130, (canvas, _) => _angle(canvas, v)),
    final LinesVisual v => _paint(180, 150, (canvas, size) {
      canvas.clipRect(Offset.zero & size);
      for (final (i, angle) in [v.angleA, v.angleB].indexed) {
        final direction = Offset(cos(angle * pi / 180), sin(angle * pi / 180));
        final normal = Offset(-direction.dy, direction.dx);
        final shift = normal * (i == 0 ? -1 : 1) * v.gap * 60;
        final center = size.center(Offset.zero) + shift;
        canvas.drawLine(
          center - direction * 68,
          center + direction * 68,
          strokePaint(4.5, shapeColors[i]),
        );
      }
    }),
    CircleVisual(:final segment) => _paint(120, 120, (canvas, size) {
      final center = size.center(Offset.zero);
      canvas.drawCircle(center, 52, fillPaint(const Color(0xFFEDF3FA)));
      canvas.drawCircle(center, 52, strokePaint(3));
      canvas.drawCircle(center, 4, fillPaint(shapeInk));
      Offset at(double a) => center + Offset(cos(a), sin(a)) * 52;
      final (a, b) = switch (segment) {
        'rayon' => (center, at(-.6)),
        'diametre' => (at(-.5), at(pi - .5)),
        _ => (at(-2.6), at(.5)),
      };
      canvas.drawLine(a, b, strokePaint(5, shapeColors[0]));
    }),
    ClockVisual(:final hour, :final minute) => _paint(
      200,
      200,
      (canvas, size) => drawClock(
        canvas,
        size,
        hour: hour + minute / 60,
        minute: minute.toDouble(),
      ),
    ),
    final ChartVisual v => _paint(
      320,
      240,
      (canvas, size) => _chart(canvas, size, v),
    ),
    final TableVisual v => _table(v),
    RowVisual(:final children) => _row(children),
    ColumnVisual(:final children) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        for (final child in children) VisualView(child, fontSize: fontSize),
      ],
    ),
    MoneyVisual(:final cents) => SizedBox(
      width: 300,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [for (final value in cents) MoneyPiece(value)],
      ),
    ),
    final BlocksVisual v => _blocks(v),
    final GridFigureVisual v => _gridFigure(v),
    final SnailVisual v => _snail(v),
    final MarblesVisual v => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _paint(130, 130, (canvas, size) => _marbles(canvas, size, v)),
        if (v.name.isNotEmpty)
          Text(v.name, style: readingStyle.copyWith(fontSize: 22)),
      ],
    ),
    final CalendarVisual v => _calendar(v),
    FaceVisual(:final emotion) => _paint(
      120,
      120,
      (canvas, size) => _face(canvas, emotion),
    ),
    final LengthVisual v => _paint(
      260,
      v.snake ? 40 : 30,
      (canvas, size) => _length(canvas, size, v),
    ),
    HiddenVisual(image: final name, :final visible) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        SizedBox(
          width: 160,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (var i = 0; i < visible; i++) image(name, 48)],
          ),
        ),
        _paint(110, 96, (canvas, size) {
          final box = RRect.fromRectAndRadius(
            Offset.zero & size,
            const Radius.circular(16),
          );
          canvas.drawRRect(box, fillPaint(shapeColors[4]));
          canvas.drawRRect(box.deflate(1.5), strokePaint(3));
          drawText(
            canvas,
            '?',
            size.center(Offset.zero),
            size: 54,
            color: Colors.white,
          );
        }),
      ],
    ),
    final ScaleVisual v => SizedBox(
      width: 280,
      height: 170,
      child: Stack(
        children: [
          CustomPaint(
            size: const Size(280, 170),
            painter: DrawPainter((canvas, size) {
              final (dl, dr) = (-v.tilt * 16.0, v.tilt * 16.0);
              canvas.drawLine(
                Offset(60, 96 + dl),
                Offset(220, 96 + dr),
                strokePaint(7, shapeColors[4]),
              );
              canvas.drawPath(
                Path()..addPolygon(const [
                  Offset(140, 98), Offset(168, 166), Offset(112, 166), //
                ], true),
                fillPaint(shapeColors[4]),
              );
              for (final (x, dy) in [(60.0, dl), (220.0, dr)]) {
                canvas.drawLine(
                  Offset(x - 50, 92 + dy),
                  Offset(x + 50, 92 + dy),
                  strokePaint(6),
                );
              }
            }),
          ),
          for (final (child, x, dy) in [
            (v.left, 10.0, -v.tilt * 16.0),
            (v.right, 170.0, v.tilt * 16.0),
          ])
            Positioned(
              left: x,
              top: 14 + dy,
              width: 100,
              height: 74,
              child: FittedBox(
                alignment: Alignment.bottomCenter,
                child: VisualView(child),
              ),
            ),
        ],
      ),
    ),
    final SceneVisual v => SceneView(v, side: 220),
  };

  /// Une lettre ou un mot en écriture attachée.
  Widget _cursive(String text) {
    if (!canTrace(text, cursive: true)) {
      return Text(text, style: readingStyle.copyWith(fontSize: fontSize));
    }
    final glyph = cursiveGlyph(text);
    final scale = fontSize * 2 / glyph.height;
    return _paint(glyph.width * scale, glyph.height * scale, (canvas, _) {
      canvas.scale(scale);
      for (final stroke in glyph.strokes) {
        canvas.drawPath(parseSvgPath(stroke), strokePaint(6));
      }
    });
  }

  Widget _objects(ObjectsVisual v) {
    if (!v.scattered) {
      return SizedBox(
        width: min(v.count, v.perRow) * 58.0,
        child: Wrap(
          spacing: 6,
          runSpacing: 8,
          children: [for (var i = 0; i < v.count; i++) image(v.image, 52)],
        ),
      );
    }
    final places = scatter(v.count, v.seed, 240, 180, 44);
    return SizedBox(
      width: 240,
      height: 180,
      child: Stack(
        children: [
          for (final place in places)
            Positioned(
              left: place.dx,
              top: place.dy,
              child: image(v.image, 44),
            ),
        ],
      ),
    );
  }

  Widget _dice(DiceVisual v) {
    if (v.scattered) {
      final places = scatter(v.count, v.seed, 180, 140, 26);
      return _paint(180, 140, (canvas, _) {
        for (final place in places) {
          canvas.drawCircle(
            place + const Offset(13, 13),
            13,
            fillPaint(shapeColors[1]),
          );
        }
      });
    }
    // Au-delà de 6, le nombre s'écrit sur plusieurs dés : 5 et le reste.
    final faces = <int>[];
    var rest = v.count;
    while (rest > 6) {
      faces.add(5);
      rest -= 5;
    }
    faces.add(rest);
    return _paint(faces.length * 114.0 - 10, 104, (canvas, _) {
      for (final (i, face) in faces.indexed) {
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(i * 114.0 + 2, 2, 100, 100),
          const Radius.circular(20),
        );
        canvas.drawRRect(box, fillPaint(Colors.white));
        canvas.drawRRect(box, strokePaint(3));
        for (final (x, y) in _pips[face]!) {
          canvas.drawCircle(
            Offset(i * 114.0 + 52 + x * 27, 52 + y * 27),
            10,
            fillPaint(shapeInk),
          );
        }
      }
    });
  }

  Widget _net(NetVisual v) {
    const side = 44.0;
    final columns = v.cells.map((c) => c.$1).reduce(max) + 1;
    final rows = v.cells.map((c) => c.$2).reduce(max) + 1;
    return _paint(columns * side + 4, rows * side + 4, (canvas, _) {
      for (final (i, (x, y)) in v.cells.indexed) {
        final cell = Rect.fromLTWH(x * side + 2, y * side + 2, side, side);
        canvas.drawRect(cell, fillPaint(const Color(0xFFA9CCF6)));
        canvas.drawRect(cell, strokePaint(2.5));
        if (v.marks[i] case final mark?) {
          if (mark == '★') {
            drawStar(canvas, cell.center, 15, shapeColors[0]);
          } else {
            drawText(canvas, mark, cell.center, size: 26, font: 'Andika');
          }
        }
      }
    });
  }

  Widget _table(TableVisual v) {
    Widget cell(String text, {bool strong = false}) => Container(
      constraints: const BoxConstraints(minWidth: 52, minHeight: 46),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: text == '_'
            ? const Color(0xFFFFF3D6)
            : strong
            ? const Color(0xFFE3EEFB)
            : Colors.white,
        border: Border.all(color: const Color(0xFF8193AD), width: 1.5),
        borderRadius: v.pyramid ? BorderRadius.circular(8) : null,
      ),
      child: Text(
        text == '_' ? '?' : text,
        style: readingStyle.copyWith(
          fontSize: 22,
          fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
    if (v.pyramid) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (final row in v.rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                for (final text in row) SizedBox(width: 78, child: cell(text)),
              ],
            ),
        ],
      );
    }
    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.fill,
      children: [
        for (final (y, row) in v.rows.indexed)
          TableRow(
            children: [
              for (final (x, text) in row.indexed)
                TableCell(
                  verticalAlignment: x == 0
                      ? TableCellVerticalAlignment.middle
                      : TableCellVerticalAlignment.fill,
                  child: cell(text, strong: v.header && (y == 0 || x == 0)),
                ),
            ],
          ),
      ],
    );
  }

  Widget _row(List<Visual> children) {
    // Un motif long passe à la ligne ; un calcul illustré reste d'un bloc.
    final small = children.every(
      (c) => c is ShapeVisual || c is ImageVisual || c is TextVisual,
    );
    if (small && children.length > 3) {
      return SizedBox(
        width: 320,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final child in children)
              if (child is TextVisual)
                Text(
                  child.text == '_' ? '?' : child.text,
                  style: readingStyle.copyWith(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                SizedBox.square(
                  dimension: 48,
                  child: FittedBox(child: VisualView(child)),
                ),
          ],
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        for (final child in children)
          if (child is SnailVisual)
            SizedBox(width: 64, child: FittedBox(child: VisualView(child)))
          else
            VisualView(child, fontSize: max(fontSize, 32)),
      ],
    );
  }

  Widget _blocks(BlocksVisual v) => SizedBox(
    width: 320,
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < v.hundreds; i++) _cubes(10, 10, shapeColors[2]),
        for (var i = 0; i < v.tens; i++) _cubes(1, 10, shapeColors[1]),
        if (v.units > 0)
          SizedBox(
            width: 50,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < v.units; i++)
                  _cubes(1, 1, shapeColors[0], side: 13),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _cubes(int columns, int rows, Color color, {double side = 9}) =>
      _paint(columns * side + 1, rows * side + 1, (canvas, _) {
        for (var x = 0; x < columns; x++) {
          for (var y = 0; y < rows; y++) {
            final cell = Rect.fromLTWH(x * side, y * side, side, side);
            canvas.drawRect(cell, fillPaint(color));
            canvas.drawRect(cell, strokePaint(1, Colors.white));
          }
        }
      });

  Widget _gridFigure(GridFigureVisual v) {
    final side = min(40.0, 260 / max(v.columns, v.rows));
    final margin = v.sides.isEmpty ? 4.0 : 44.0;
    return _paint(v.columns * side + margin * 2, v.rows * side + margin * 2, (
      canvas,
      size,
    ) {
      canvas.translate(margin, margin);
      Rect cell(int x, int y) => Rect.fromLTWH(x * side, y * side, side, side);
      for (final (x, y) in v.cells) {
        canvas.drawRect(cell(x, y), fillPaint(const Color(0xFFA9D6C6)));
      }
      // Des longueurs écrites remplacent les carreaux.
      if (v.sides.isEmpty) {
        for (var x = 0; x < v.columns; x++) {
          for (var y = 0; y < v.rows; y++) {
            canvas.drawRect(
              cell(x, y),
              strokePaint(1, const Color(0xFF8193AD)),
            );
          }
        }
      }
      for (final (x, y) in v.cells) {
        final r = cell(x, y);
        for (final (nx, ny, a, b) in [
          (x, y - 1, r.topLeft, r.topRight),
          (x + 1, y, r.topRight, r.bottomRight),
          (x, y + 1, r.bottomLeft, r.bottomRight),
          (x - 1, y, r.topLeft, r.bottomLeft),
        ]) {
          if (!v.cells.contains((nx, ny))) {
            canvas.drawLine(a, b, strokePaint(4, shapeColors[2]));
          }
        }
      }
      final (w, h) = (v.columns * side, v.rows * side);
      final at = [
        Offset(w / 2, -20),
        Offset(w + 4, h / 2),
        Offset(w / 2, h + 20),
        Offset(-4, h / 2),
      ];
      for (final (i, text) in v.sides.indexed) {
        drawText(
          canvas,
          text,
          at[i],
          size: 17,
          alignment: switch (i) {
            1 => Alignment.centerLeft,
            3 => Alignment.centerRight,
            _ => Alignment.center,
          },
        );
      }
    });
  }

  Widget _snail(SnailVisual v) {
    final snail = Transform.flip(
      flipX: v.toRight,
      child: image('escargot', 76),
    );
    // Le drapeau d'arrivée se dresse devant le premier.
    final flag = _paint(26, 76, (canvas, _) {
      canvas.drawLine(const Offset(5, 6), const Offset(5, 74), strokePaint(4));
      for (var x = 0; x < 3; x++) {
        for (var y = 0; y < 3; y++) {
          canvas.drawRect(
            Rect.fromLTWH(6 + x * 6, 6 + y * 6, 6, 6),
            fillPaint((x + y).isEven ? shapeInk : Colors.white),
          );
        }
      }
      canvas.drawRect(const Rect.fromLTWH(6, 6, 18, 18), strokePaint(1.5));
    });
    if (v.rank != 1) return snail;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: v.toRight ? [snail, flag] : [flag, snail],
    );
  }

  Widget _calendar(CalendarVisual v) {
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', //
      'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    final first = DateTime(v.year, v.month).weekday;
    final days = DateTime(v.year, v.month + 1, 0).day;
    final cells = [
      for (final d in ['L', 'M', 'M', 'J', 'V', 'S', 'D']) d,
      for (var i = 1; i < first; i++) '',
      for (var d = 1; d <= days; d++) '$d',
    ];
    return SizedBox(
      width: 7 * 40,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Text(
            '${months[v.month - 1]} ${v.year}',
            style: readingStyle.copyWith(fontWeight: FontWeight.w700),
          ),
          Wrap(
            children: [
              for (final (i, text) in cells.indexed)
                Container(
                  width: 40,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i > 6 && text == '${v.day}' ? AppColors.star : null,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    text,
                    style: readingStyle.copyWith(
                      fontSize: 18,
                      fontWeight: i < 7 ? FontWeight.w700 : FontWeight.w400,
                      color: i < 7 ? AppColors.softGrey : AppColors.ink,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

const _pips = <int, List<(int, int)>>{
  0: [],
  1: [(0, 0)],
  2: [(-1, -1), (1, 1)],
  3: [(-1, -1), (0, 0), (1, 1)],
  4: [(-1, -1), (1, -1), (-1, 1), (1, 1)],
  5: [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)],
  6: [(-1, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (1, 1)],
};

/// Places en désordre, sans superposition : une par case d'une grille, avec un
/// léger décalage. La même [seed] redonne les mêmes places.
List<Offset> scatter(int count, int seed, double w, double h, double side) {
  final random = Random(seed);
  var columns = max(1, (w / (side * 1.25)).floor());
  var rows = max(1, (h / (side * 1.2)).floor());
  while (columns * rows < count) {
    columns++;
    if (columns * rows < count) rows++;
  }
  final cells = [
    for (var x = 0; x < columns; x++)
      for (var y = 0; y < rows; y++) (x, y),
  ]..shuffle(random);
  final (cw, ch) = (w / columns, h / rows);
  return [
    for (final (x, y) in cells.take(count))
      Offset(
        x * cw + random.nextDouble() * max(0, cw - side),
        y * ch + random.nextDouble() * max(0, ch - side),
      ),
  ];
}

void _hand(Canvas canvas, Offset at, int raised, {required bool mirrored}) {
  const skin = Color(0xFFFFD9A8);
  canvas.save();
  canvas.translate(at.dx, at.dy);
  if (mirrored) {
    canvas.translate(110, 0);
    canvas.scale(-1, 1);
  }
  void finger(RRect shape) {
    canvas.drawRRect(shape, fillPaint(skin));
    canvas.drawRRect(shape, strokePaint(2.5));
  }

  // Ordre des écoles françaises : le pouce d'abord, puis l'index.
  for (final (i, (x, height)) in const [
    (34.0, 52.0), (52.0, 58.0), (70.0, 52.0), (88.0, 40.0), //
  ].indexed) {
    final up = raised >= i + 2;
    final h = up ? height : 14.0;
    finger(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 8, 70 - h, 17, h + 14),
        const Radius.circular(9),
      ),
    );
  }
  if (raised >= 1) {
    canvas.save();
    canvas.translate(30, 98);
    canvas.rotate(-.75);
    finger(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -44, 18, 50),
        const Radius.circular(9),
      ),
    );
    canvas.restore();
  }
  finger(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 68, 74, 56),
      const Radius.circular(20),
    ),
  );
  if (raised < 1) {
    finger(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 86, 40, 17),
        const Radius.circular(9),
      ),
    );
  }
  canvas.restore();
}

void _pie(Canvas canvas, Size size, FractionVisual v) {
  final center = size.center(Offset.zero);
  const r = 54.0;
  final box = Rect.fromCircle(center: center, radius: r);
  final slice = 2 * pi / v.denominator;
  canvas.drawCircle(center, r, fillPaint(Colors.white));
  for (var i = 0; i < v.denominator; i++) {
    final start = -pi / 2 + i * slice;
    if (i < v.numerator) {
      canvas.drawArc(
        box,
        start,
        slice,
        true,
        fillPaint(const Color(0xFFF28C28)),
      );
    }
    if (v.denominator > 1) {
      canvas.drawLine(
        center,
        center + Offset(cos(start), sin(start)) * r,
        strokePaint(2.5),
      );
    }
  }
  canvas.drawCircle(center, r, strokePaint(3));
}

void _bar(Canvas canvas, Size size, FractionVisual v) {
  // Une fraction plus grande que 1 occupe plusieurs barres.
  final bars = max(1, (v.numerator / v.denominator).ceil());
  final h = (size.height - 4) / bars;
  final w = (size.width - 4) / v.denominator;
  for (var i = 0; i < v.denominator * bars; i++) {
    final cell = Rect.fromLTWH(
      2 + (i % v.denominator) * w,
      2 + (i ~/ v.denominator) * h,
      w,
      h - (bars > 1 ? 4 : 0),
    );
    canvas.drawRect(
      cell,
      fillPaint(i < v.numerator ? const Color(0xFFF28C28) : Colors.white),
    );
    canvas.drawRect(cell, strokePaint(2));
  }
}

void _angle(Canvas canvas, AngleVisual v) {
  final a = v.rotation * pi / 180;
  final b = a - v.degrees * pi / 180;
  Offset ray(double angle, double length) =>
      Offset(cos(angle), sin(angle)) * 58 * length;
  // Le sommet est décalé pour que l'angle soit au milieu du cadre.
  final middle = Offset(cos((a + b) / 2), sin((a + b) / 2));
  final vertex = const Offset(65, 65) - middle * 24;
  canvas.drawPath(
    Path()
      ..moveTo(vertex.dx, vertex.dy)
      ..arcTo(Rect.fromCircle(center: vertex, radius: 22), a, b - a, false)
      ..close(),
    fillPaint(const Color(0xFFBFD8F6)),
  );
  canvas.drawPath(
    Path()
      ..moveTo((vertex + ray(a, v.lengthA)).dx, (vertex + ray(a, v.lengthA)).dy)
      ..lineTo(vertex.dx, vertex.dy)
      ..lineTo(
        (vertex + ray(b, v.lengthB)).dx,
        (vertex + ray(b, v.lengthB)).dy,
      ),
    strokePaint(5, shapeColors[1]),
  );
}

void _solidNet(Canvas canvas, String kind) {
  final fill = fillPaint(const Color(0xFFA9CCF6));
  final stroke = strokePaint(2.5);
  void poly(List<(double, double)> points) {
    final path = Path()
      ..addPolygon([for (final (x, y) in points) Offset(x, y)], true);
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  void rect(double x, double y, double w, double h) => poly([
    (x, y), (x + w, y), (x + w, y + h), (x, y + h), //
  ]);
  void disc(double x, double y, double r) {
    canvas.drawCircle(Offset(x, y), r, fill);
    canvas.drawCircle(Offset(x, y), r, stroke);
  }

  switch (kind) {
    case 'cube':
      for (var i = 0; i < 4; i++) {
        rect(15 + i * 30, 50, 30, 30);
      }
      rect(45, 20, 30, 30);
      rect(45, 80, 30, 30);
    case 'pave':
      rect(5, 45, 48, 32);
      rect(53, 45, 22, 32);
      rect(75, 45, 48, 32);
      rect(123, 45, 22, 32);
      rect(5, 23, 48, 22);
      rect(5, 77, 48, 22);
    case 'cylindre':
      rect(20, 45, 110, 42);
      disc(75, 27, 17);
      disc(75, 105, 17);
    case 'cone':
      final sector = Path()
        ..moveTo(75, 6)
        ..arcTo(
          Rect.fromCircle(center: const Offset(75, 6), radius: 78),
          pi / 2 - .75,
          1.5,
          false,
        )
        ..close();
      canvas.drawPath(sector, fill);
      canvas.drawPath(sector, stroke);
      disc(75, 105, 20);
    case 'pyramide':
      rect(55, 45, 40, 40);
      poly([(55, 45), (95, 45), (75, 8)]);
      poly([(55, 85), (95, 85), (75, 122)]);
      poly([(55, 45), (55, 85), (18, 65)]);
      poly([(95, 45), (95, 85), (132, 65)]);
    case 'prisme':
      for (var i = 0; i < 3; i++) {
        rect(20 + i * 37, 42, 37, 46);
      }
      poly([(57, 42), (94, 42), (75.5, 11)]);
      poly([(57, 88), (94, 88), (75.5, 119)]);
    default:
      disc(75, 65, 50);
  }
}

void _chart(Canvas canvas, Size size, ChartVisual v) {
  const left = 40.0, top = 34.0, bottom = 34.0;
  final highest = v.values.reduce(max);
  final steps = max(1, (highest / v.step).ceil());
  // Trop de lignes seraient illisibles : on n'écrit qu'un nombre sur deux.
  final every = steps > 10 ? 2 : 1;
  final plot = Rect.fromLTRB(left, top, size.width - 6, size.height - bottom);
  double y(num value) => plot.bottom - plot.height * value / (steps * v.step);
  drawText(canvas, v.title, Offset(size.width / 2, 14), size: 16);
  for (var i = 0; i <= steps; i++) {
    final value = i * v.step;
    canvas.drawLine(
      Offset(plot.left, y(value)),
      Offset(plot.right, y(value)),
      strokePaint(1, const Color(0xFFC3CFDF)),
    );
    if (i % every == 0) {
      drawText(
        canvas,
        '$value',
        Offset(left - 8, y(value)),
        size: 15,
        alignment: Alignment.centerRight,
      );
    }
  }
  final slot = plot.width / v.labels.length;
  final points = <Offset>[];
  for (final (i, value) in v.values.indexed) {
    final x = plot.left + slot * (i + .5);
    points.add(Offset(x, y(value)));
    if (!v.curve) {
      final bar = Rect.fromLTRB(
        x - slot * .3,
        y(value),
        x + slot * .3,
        plot.bottom,
      );
      canvas.drawRect(bar, fillPaint(shapeColors[1]));
    }
    drawText(
      canvas,
      v.labels[i],
      Offset(x, plot.bottom + 16),
      size: v.labels.length > 5 ? 13 : 15,
    );
  }
  if (v.curve) {
    canvas.drawPath(
      Path()..addPolygon(points, false),
      strokePaint(3.5, shapeColors[0]),
    );
    for (final point in points) {
      canvas.drawCircle(point, 5.5, fillPaint(shapeColors[0]));
    }
  }
  canvas.drawLine(plot.bottomLeft, plot.bottomRight, strokePaint(2.5));
  canvas.drawLine(plot.topLeft, plot.bottomLeft, strokePaint(2.5));
}

void _marbles(Canvas canvas, Size size, MarblesVisual v) {
  final bag = Path()
    ..moveTo(42, 14)
    ..lineTo(88, 14)
    ..cubicTo(84, 30, 124, 60, 118, 98)
    ..cubicTo(114, 130, 16, 130, 12, 98)
    ..cubicTo(6, 60, 46, 30, 42, 14);
  canvas.drawPath(bag, fillPaint(const Color(0xFFF7E7CD)));
  canvas.drawPath(bag, strokePaint(3));
  final total = v.red + v.blue;
  final radius = total <= 6 ? 10.0 : 8.0;
  final perRow = total <= 6 ? 3 : 5;
  // Couleurs mêlées, toujours dans le même ordre pour le même sac.
  final colors = [
    for (var i = 0; i < v.red; i++) 0,
    for (var i = 0; i < v.blue; i++) 1,
  ]..shuffle(Random(v.red * 31 + v.blue));
  for (final (i, color) in colors.indexed) {
    final row = i ~/ perRow;
    final inRow = min(perRow, total - row * perRow);
    final x = 65 + (i % perRow - (inRow - 1) / 2) * radius * 2.25;
    final at = Offset(x, 108 - row * radius * 2.2);
    canvas.drawCircle(at, radius, fillPaint(shapeColors[color]));
    canvas.drawCircle(at, radius, strokePaint(1.5));
    // Une marque blanche distingue les bleues sans la couleur.
    if (color == 1) {
      canvas.drawCircle(at, radius * .35, fillPaint(Colors.white));
    }
  }
}

void _face(Canvas canvas, String emotion) {
  const center = Offset(60, 60);
  final color = switch (emotion) {
    'colere' => const Color(0xFFF2906B),
    'peur' => const Color(0xFFC9D7F2),
    'tristesse' => const Color(0xFFA9CCF6),
    'honte' => const Color(0xFFF7B7B2),
    _ => const Color(0xFFFFD35C),
  };
  canvas.drawCircle(center, 54, fillPaint(color));
  canvas.drawCircle(center, 54, strokePaint(3));
  final line = strokePaint(4.5);
  void mouth(double y, double height) => canvas.drawPath(
    Path()
      ..moveTo(38, y)
      ..quadraticBezierTo(60, y + height, 82, y),
    line,
  );
  void brows(double inner, double outer) {
    canvas.drawLine(Offset(30, outer), Offset(50, inner), line);
    canvas.drawLine(Offset(90, outer), Offset(70, inner), line);
  }

  void eyes([double r = 5.5]) {
    canvas.drawCircle(const Offset(41, 50), r, fillPaint(shapeInk));
    canvas.drawCircle(const Offset(79, 50), r, fillPaint(shapeInk));
  }

  switch (emotion) {
    case 'joie':
      eyes();
      mouth(70, 28);
    case 'tristesse':
      eyes();
      brows(32, 38);
      mouth(88, -20);
      canvas.drawOval(
        const Rect.fromLTWH(34, 60, 9, 14),
        fillPaint(shapeColors[1]),
      );
    case 'colere':
      eyes();
      brows(42, 30);
      mouth(86, -14);
    case 'peur':
      for (final x in [41.0, 79.0]) {
        canvas.drawCircle(Offset(x, 50), 11, fillPaint(Colors.white));
        canvas.drawCircle(Offset(x, 50), 11, strokePaint(2.5));
        canvas.drawCircle(Offset(x, 50), 4, fillPaint(shapeInk));
      }
      brows(28, 34);
      canvas.drawPath(
        Path()
          ..moveTo(38, 86)
          ..lineTo(46, 80)
          ..lineTo(54, 88)
          ..lineTo(62, 80)
          ..lineTo(70, 88)
          ..lineTo(80, 80),
        line,
      );
    case 'surprise':
      eyes(6.5);
      brows(30, 30);
      canvas.drawOval(const Rect.fromLTWH(49, 70, 22, 28), fillPaint(shapeInk));
    case 'fierte':
      canvas.drawArc(
        const Rect.fromLTWH(32, 44, 18, 14),
        pi,
        pi,
        false,
        line, //
      );
      canvas.drawArc(
        const Rect.fromLTWH(70, 44, 18, 14),
        pi,
        pi,
        false,
        line, //
      );
      mouth(72, 20);
      drawStar(canvas, const Offset(60, 25), 13, shapeColors[0]);
    case 'honte':
      canvas.drawLine(const Offset(33, 54), const Offset(49, 54), line);
      canvas.drawLine(const Offset(71, 54), const Offset(87, 54), line);
      for (final x in [30.0, 90.0]) {
        canvas.drawCircle(Offset(x, 70), 9, fillPaint(const Color(0xFFE2736B)));
      }
      canvas.drawLine(const Offset(50, 84), const Offset(70, 84), line);
    default:
      eyes();
      canvas.drawLine(const Offset(44, 82), const Offset(76, 82), line);
  }
}

void _length(Canvas canvas, Size size, LengthVisual v) {
  final y = size.height / 2;
  final end = 12 + (size.width - 26) * v.length;
  final color = shapeColors[v.color % shapeColors.length];
  if (!v.snake) {
    canvas.drawLine(Offset(12, y), Offset(end, y), strokePaint(12, color));
    return;
  }
  canvas.drawLine(Offset(12, y), Offset(end, y), strokePaint(18));
  canvas.drawLine(Offset(12, y), Offset(end, y), strokePaint(13, color));
  for (var x = 26.0; x < end - 20; x += 20) {
    canvas.drawCircle(Offset(x, y), 3, fillPaint(Colors.white70));
  }
  canvas.drawCircle(Offset(end - 2, y), 13, fillPaint(shapeInk));
  canvas.drawCircle(Offset(end - 2, y), 11, fillPaint(color));
  canvas.drawCircle(Offset(end + 1, y - 4), 3, fillPaint(Colors.white));
  canvas.drawCircle(Offset(end + 1, y - 4), 1.6, fillPaint(shapeInk));
}

/// Pièce ou billet de [cents] centimes, simplifié : la valeur est écrite.
class MoneyPiece extends StatelessWidget {
  const MoneyPiece(this.cents, {super.key});

  final int cents;

  static String name(int cents) =>
      cents < 100 ? '$cents centimes' : '${cents ~/ 100} euros';

  @override
  Widget build(BuildContext context) {
    if (cents >= 500) {
      final color = switch (cents) {
        500 => const Color(0xFFC9D3DC),
        1000 => const Color(0xFFF2B5A7),
        2000 => const Color(0xFFA9CCF6),
        5000 => const Color(0xFFFFD79A),
        _ => const Color(0xFFBFE3B4),
      };
      return Container(
        width: 78,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: AppColors.ink, width: 2.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: _label('${cents ~/ 100} €'),
      );
    }
    final (outer, inner) = switch (cents) {
      200 => (const Color(0xFFC9D3DC), const Color(0xFFE8BE4A)),
      100 => (const Color(0xFFE8BE4A), const Color(0xFFC9D3DC)),
      >= 10 => (const Color(0xFFE8BE4A), const Color(0xFFE8BE4A)),
      _ => (const Color(0xFFD69A6A), const Color(0xFFD69A6A)),
    };
    return Container(
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: outer,
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: inner),
        child: Center(
          child: _label(cents < 100 ? '$cents c' : '${cents ~/ 100} €'),
        ),
      ),
    );
  }

  Widget _label(String text) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: AppColors.ink,
      ),
    ),
  );
}

/// Assemblage de dessins placés dans un carré de côté [side].
class SceneView extends StatelessWidget {
  const SceneView(this.scene, {super.key, required this.side});

  final SceneVisual scene;
  final double side;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: side,
    child: Stack(
      children: [
        for (final piece in scene.pieces)
          Positioned(
            left: piece.x * side,
            top: piece.y * side,
            width: piece.width * side,
            height: piece.height * side,
            child: PieceView(piece.visual),
          ),
      ],
    ),
  );
}

/// Pièce de scène : une figure prend toute sa place, une image garde ses
/// proportions.
class PieceView extends StatelessWidget {
  const PieceView(this.visual, {super.key});

  final Visual visual;

  @override
  Widget build(BuildContext context) => switch (visual) {
    ShapeVisual(:final kind, :final color, angle: 0) => CustomPaint(
      painter: DrawPainter(
        (canvas, size) => drawShape(canvas, Offset.zero & size, kind, color),
      ),
      child: const SizedBox.expand(),
    ),
    _ => FittedBox(child: VisualView(visual)),
  };
}
