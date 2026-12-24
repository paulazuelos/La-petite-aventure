import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'svg_path.dart';

/// Suivre les traits d'une lettre, d'un chiffre ou d'un chemin, au doigt et
/// dans le bon sens.
class TraceGame extends StatefulWidget {
  const TraceGame(this.question, this.host, {super.key});

  final TraceQuestion question;
  final GameHost host;

  @override
  State<TraceGame> createState() => _TraceGameState();
}

class _TraceGameState extends State<TraceGame>
    with SingleTickerProviderStateMixin {
  late final _paths = [
    for (final stroke in widget.question.strokes) parseSvgPath(stroke),
  ];
  late final _points = [for (final path in _paths) samplePath(path, step: 3)];

  /// La main qui montre le tracé après deux erreurs.
  late final _demo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  int _stroke = 0;

  /// Rang du dernier point atteint sur le trait en cours.
  int _reached = 0;
  bool _drawing = false;
  bool _left = false;

  TraceQuestion get _question => widget.question;

  @override
  void didUpdateWidget(TraceGame old) {
    super.didUpdateWidget(old);
    if (widget.host.reveal && !old.host.reveal) _demo.forward(from: 0);
  }

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  void _start(Offset point, double corridor) {
    if (widget.host.solved || _stroke >= _points.length) return;
    final first = _points[_stroke][_reached];
    _drawing = (point - first).distance <= corridor;
    _left = false;
  }

  void _move(Offset point, double corridor) {
    if (!_drawing) return;
    final points = _points[_stroke];
    // On avance point par point, sans sauter une boucle.
    var next = _reached;
    var best = double.infinity;
    for (var i = _reached; i < min(points.length, _reached + 14); i++) {
      final distance = (points[i] - point).distance;
      if (distance <= best) {
        best = distance;
        next = i;
      }
    }
    if (best > corridor) {
      _left = true;
      return;
    }
    if (next == _reached) return;
    setState(() => _reached = next);
    if (_reached >= points.length - 2) _finishStroke();
  }

  void _finishStroke() {
    _drawing = false;
    setState(() {
      _stroke++;
      _reached = 0;
    });
    if (_stroke == _points.length) {
      widget.host.submit(correct: true, given: _question.solution);
    } else {
      widget.host.effect(.tap);
    }
  }

  void _end() {
    if (!_drawing) return;
    _drawing = false;
    final done = _reached / _points[_stroke].length;
    // Lever le doigt n'est pas une erreur : le tracé reprend là où il s'est
    // arrêté. En sortir franchement en est une.
    if (_left && done < .9) {
      setState(() => _reached = 0);
      widget.host.submit(correct: false, given: context.texts.traceLeft);
    }
  }

  @override
  Widget build(BuildContext context) => GameLayout(
    scrollable: false,
    padding: const EdgeInsets.all(8),
    statement: LayoutBuilder(
      builder: (context, box) {
        const margin = 26.0;
        final scale = min(
          (box.maxWidth - margin * 2) / _question.width,
          (box.maxHeight - margin * 2) / _question.height,
        ).clamp(.1, 3.6);
        final size = Size(
          _question.width * scale + margin * 2,
          _question.height * scale + margin * 2,
        );
        // Le couloir est donné en dp : on le ramène à l'échelle du tracé.
        final width =
            (_question.corridor * (widget.host.reveal ? 1.3 : 1)) / scale;
        final reach = width * .75;
        Offset local(Offset point) =>
            (point - const Offset(margin, margin)) / scale;
        return Semantics(
          label: context.texts.traceArea,
          child: GestureDetector(
            onPanDown: (d) => _start(local(d.localPosition), reach),
            onPanUpdate: (d) => _move(local(d.localPosition), reach),
            onPanEnd: (_) => _end(),
            onPanCancel: _end,
            child: AnimatedBuilder(
              animation: _demo,
              builder: (context, _) => CustomPaint(
                size: size,
                painter: DrawPainter((canvas, _) {
                  canvas.translate(margin, margin);
                  canvas.scale(scale);
                  _paint(canvas, width, scale);
                }),
              ),
            ),
          ),
        );
      },
    ),
  );

  void _paint(Canvas canvas, double corridor, double scale) {
    if (_question.lines) {
      // Une capitale d'imprimerie repose plus bas que l'écriture attachée.
      final base = _question.height == 120 ? 110.0 : 80.0;
      for (final y in [base - 70, base - 35, base, base + 35]) {
        canvas.drawLine(
          Offset(0, y),
          Offset(_question.width, y),
          strokePaint(
            1.2 / scale,
            y == base ? shapeColors[0] : const Color(0xFFA9CCF6),
          ),
        );
      }
    }
    final visible = _question.showModel || widget.host.errors > 0;
    // La largeur dessinée reste fine sur les petits tracés, pour garder la
    // forme de la lettre ; la tolérance, elle, ne change pas.
    final shown = min(corridor, _question.height * .17);
    if (visible) {
      for (final path in _paths) {
        canvas.drawPath(path, strokePaint(shown, const Color(0xFFD6E2EE)));
      }
      for (final path in _paths) {
        drawDashed(
          canvas,
          path,
          strokePaint(2.2 / scale, Colors.white),
          dash: 8 / scale,
        );
      }
    }
    final done = strokePaint(shown * .7, GameColors.chosen);
    for (var i = 0; i < _stroke; i++) {
      canvas.drawPath(
        _paths[i],
        widget.host.solved ? strokePaint(shown * .7, GameColors.right) : done,
      );
    }
    if (_stroke >= _paths.length) return;
    final points = _points[_stroke];
    canvas.drawPath(
      Path()..addPolygon(points.sublist(0, _reached + 1), false),
      done,
    );
    final radius = max(shown * .55, 13 / scale);
    final first = points.first;
    if (!visible) {
      canvas.drawCircle(
        first,
        radius,
        strokePaint(3 / scale, GameColors.right),
      );
    }
    canvas.drawCircle(first, radius * .9, fillPaint(GameColors.right));
    drawText(
      canvas,
      '${_stroke + 1}',
      first,
      size: radius * 1.1,
      color: Colors.white,
    );
    // Une flèche donne le sens de départ.
    if (_reached == 0 && points.length > 8) {
      final ahead = points[min(points.length - 1, 9)];
      final angle = (ahead - first).direction;
      final tip = first + Offset.fromDirection(angle, radius * 2.5);
      final path = Path()
        ..addPolygon([
          tip,
          // Pointe longue et étroite : son sens se voit d'un coup d'œil.
          tip + Offset.fromDirection(angle + 2.72, radius * 1.4),
          tip + Offset.fromDirection(angle - 2.72, radius * 1.4),
        ], true);
      canvas.drawPath(path, fillPaint(GameColors.right));
    }
    if (_reached > 0) {
      canvas.drawCircle(points[_reached], radius, fillPaint(AppColors.star));
      canvas.drawCircle(points[_reached], radius, strokePaint(3 / scale));
    }
    if (_demo.isAnimating) {
      final at = points[((points.length - 1) * _demo.value).round()];
      canvas.drawCircle(at, radius * 1.2, fillPaint(const Color(0xCCFFC53D)));
      canvas.drawCircle(at, radius * 1.2, strokePaint(3 / scale));
    }
  }
}
