import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/grid_check.dart';
import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'visual_view.dart';

/// Jeux sur quadrillage : colorier, viser, relier, programmer.
class GridGame extends StatefulWidget {
  const GridGame(this.question, this.host, {super.key});

  final GridQuestion question;
  final GameHost host;

  @override
  State<GridGame> createState() => _GridGameState();
}

class _GridGameState extends State<GridGame> {
  final _cells = <(int, int)>{};
  final _wrong = <(int, int)>{};
  final _segments = <GridSegment>[];
  final _program = <RobotMove>[];
  (int, int)? _from;

  /// Place du robot pendant qu'il suit le programme.
  ((int, int), int)? _robot;
  Timer? _run;

  GridQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  /// Les questions de points et de segments se jouent sur les nœuds.
  bool get _onNodes =>
      _question.mode == GridMode.segments || _question.points.isNotEmpty;

  @override
  void dispose() {
    _run?.cancel();
    super.dispose();
  }

  void _tap((int, int) place) {
    if (_host.solved || _run != null) return;
    switch (_question.mode) {
      case GridMode.cells:
        if (_question.given.contains(place)) return;
        if (_onNodes && !_question.points.contains(place)) return;
        setState(() {
          if (!_cells.remove(place)) _cells.add(place);
        });
        _host.effect(.tap);
      case GridMode.pick:
        if (_wrong.contains(place) || _question.obstacles.contains(place)) {
          return;
        }
        if (_onNodes && !_question.points.contains(place)) return;
        final correct = _question.expected.contains(place);
        setState(() => (correct ? _cells : _wrong).add(place));
        _host.submit(correct: correct, given: _name(place));
      case GridMode.segments:
        final from = _from;
        if (from == null || from == place) {
          setState(() => _from = from == place ? null : place);
          return;
        }
        final segment = GridSegment(from, place);
        setState(() {
          // Retracer un segment l'efface.
          if (!_segments.remove(segment)) _segments.add(segment);
          _from = null;
        });
        _host.effect(.tap);
      case GridMode.program:
        break;
    }
  }

  String _name((int, int) place) =>
      '${String.fromCharCode(65 + place.$1)}${place.$2 + 1}';

  void _validate() {
    switch (_question.mode) {
      case GridMode.cells:
        final correct =
            _cells.length == _question.expected.length &&
            _cells.containsAll(_question.expected);
        _host.submit(correct: correct, given: _cells.map(_name).join(', '));
        if (!correct) setState(() => _cells.retainAll(_question.expected));
      case GridMode.segments:
        _host.submit(
          correct: matchesModel(_question, _segments.toSet()),
          given: context.texts.segmentCount(_segments.length),
        );
      case GridMode.program:
        _runProgram();
      case GridMode.pick:
        break;
    }
  }

  void _runProgram() {
    final run = runProgram(_question, _program);
    final arrived = !run.crashed && run.path.last.$1 == _question.goal;
    final given = _program.map((move) => _signs[move]).join(' ');
    var step = 0;
    void finish() {
      _run?.cancel();
      _run = null;
      if (!mounted) return;
      _host.submit(correct: arrived, given: given);
      if (!arrived) setState(() => _robot = null);
    }

    _run = Timer.periodic(const Duration(milliseconds: 320), (_) {
      if (!mounted) return _run?.cancel();
      if (step == run.path.length) return finish();
      setState(() => _robot = run.path[step++]);
    });
  }

  static const _signs = {
    RobotMove.up: '↑',
    RobotMove.right: '→',
    RobotMove.down: '↓',
    RobotMove.left: '←',
    RobotMove.forward: 'avance',
    RobotMove.turnLeft: 'tourne à gauche',
    RobotMove.turnRight: 'tourne à droite',
  };

  static const _icons = {
    RobotMove.up: Icons.arrow_upward_rounded,
    RobotMove.right: Icons.arrow_forward_rounded,
    RobotMove.down: Icons.arrow_downward_rounded,
    RobotMove.left: Icons.arrow_back_rounded,
    RobotMove.forward: Icons.arrow_upward_rounded,
    RobotMove.turnLeft: Icons.turn_left_rounded,
    RobotMove.turnRight: Icons.turn_right_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final showModel =
        _question.mode == GridMode.segments && _question.axis == null;
    final program = _question.mode == GridMode.program;
    return GameLayout(
      scrollable: false,
      padding: const EdgeInsets.all(12),
      statement: Column(
        spacing: 10,
        children: [
          if (_question.text.isNotEmpty)
            Flexible(
              child: SingleChildScrollView(
                child: Statement(text: _question.text),
              ),
            ),
          if (showModel)
            Expanded(
              flex: 2,
              child: AspectRatio(
                aspectRatio: 1,
                child: CustomPaint(
                  painter: DrawPainter((canvas, size) {
                    final side = size.width / (_question.columns + 1);
                    canvas.translate(side / 2, side / 2);
                    _nodes(canvas, side, small: true);
                    _lines(canvas, side, _question.model, GameColors.chosen);
                  }),
                ),
              ),
            ),
          Expanded(flex: 4, child: Center(child: _board())),
          if (program) _programView(context),
        ],
      ),
      answers: _question.mode == GridMode.pick
          ? null
          : Column(
              spacing: 8,
              children: [
                if (program) _keys(),
                ValidateButton(
                  label: program ? context.texts.runProgram : null,
                  onPressed:
                      _host.solved ||
                          _run != null ||
                          (_cells.isEmpty &&
                              _segments.isEmpty &&
                              _program.isEmpty)
                      ? null
                      : _validate,
                ),
              ],
            ),
    );
  }

  Widget _keys() {
    final moves = _question.turtle
        ? [RobotMove.turnLeft, RobotMove.forward, RobotMove.turnRight]
        : [RobotMove.left, RobotMove.up, RobotMove.down, RobotMove.right];
    final locked = _host.solved || _run != null;
    return Row(
      spacing: 8,
      children: [
        for (final move in moves)
          Expanded(
            child: GameTile(
              minHeight: 60,
              semanticLabel: _signs[move],
              onTap: locked || _program.length >= _question.maxSteps
                  ? null
                  : () => setState(() => _program.add(move)),
              child: Icon(_icons[move], size: 32, color: AppColors.ink),
            ),
          ),
        Expanded(
          child: GameTile(
            minHeight: 60,
            semanticLabel: context.texts.erase,
            onTap: locked || _program.isEmpty
                ? null
                : () => setState(_program.removeLast),
            child: const Icon(
              Icons.backspace_outlined,
              size: 26,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _programView(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 44),
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: GameColors.tile,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final move in _program)
          Icon(_icons[move], size: 28, color: AppColors.ink),
      ],
    ),
  );

  Widget _board() => LayoutBuilder(
    builder: (context, box) {
      final (columns, rows) = (_question.columns, _question.rows);
      // Sur les nœuds, une demi-case de marge les garde dans le cadre.
      final extra = _onNodes ? 1 : 0;
      final side = min(
        box.maxWidth / (columns + extra),
        box.maxHeight / (rows + extra),
      );
      final size = Size(side * (columns + extra), side * (rows + extra));
      (int, int) placeOf(Offset at) => (
        (at.dx / side).floor().clamp(0, columns - 1 + extra),
        (at.dy / side).floor().clamp(0, rows - 1 + extra),
      );
      final robot =
          _robot ??
          (_question.start == null
              ? null
              : (_question.start!, _question.heading));
      return SizedBox.fromSize(
        size: size,
        child: Semantics(
          label: context.texts.grid(columns, rows),
          child: GestureDetector(
            onTapUp: (d) => _tap(placeOf(d.localPosition)),
            // Glisser d'un nœud à l'autre trace aussi un segment.
            onPanStart: _question.mode == GridMode.segments
                ? (d) => setState(() => _from = placeOf(d.localPosition))
                : null,
            onPanUpdate: _question.mode == GridMode.segments
                ? (d) => _dragTo = placeOf(d.localPosition)
                : null,
            onPanEnd: _question.mode == GridMode.segments
                ? (_) {
                    if (_dragTo case final to? when to != _from) _tap(to);
                    _dragTo = null;
                  }
                : null,
            child: Stack(
              children: [
                CustomPaint(
                  size: size,
                  painter: DrawPainter((canvas, _) => _paint(canvas, side)),
                ),
                for (final (x, y) in _question.obstacles)
                  _piece(
                    side,
                    (x, y),
                    CustomPaint(
                      painter: DrawPainter(_rock),
                      size: Size.square(side * .7),
                    ),
                  ),
                if (_question.goal case final goal?)
                  _piece(side, goal, VisualView.image('fleur', side * .7)),
                if (robot != null) ...[
                  _piece(side, robot.$1, VisualView.image('robot', side * .66)),
                  if (_question.turtle)
                    Positioned(
                      left: robot.$1.$1 * side,
                      top: robot.$1.$2 * side,
                      width: side,
                      height: side,
                      child: IgnorePointer(
                        child: Transform.rotate(
                          angle: robot.$2 * pi / 2,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Icon(
                              Icons.arrow_drop_up_rounded,
                              size: side * .55,
                              color: shapeColors[0],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  (int, int)? _dragTo;

  Widget _piece(double side, (int, int) place, Widget child) => Positioned(
    left: place.$1 * side,
    top: place.$2 * side,
    width: side,
    height: side,
    child: IgnorePointer(child: Center(child: child)),
  );

  static void _rock(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .05, size.height * .85)
      ..quadraticBezierTo(
        0,
        size.height * .3,
        size.width * .4,
        size.height * .15,
      )
      ..quadraticBezierTo(
        size.width * .9,
        size.height * .1,
        size.width * .95,
        size.height * .85,
      )
      ..close();
    canvas.drawPath(path, fillPaint(const Color(0xFF9AA5B4)));
    canvas.drawPath(path, strokePaint(2.5));
  }

  void _paint(Canvas canvas, double side) {
    if (_onNodes) {
      canvas.translate(side / 2, side / 2);
      _paintNodes(canvas, side);
    } else {
      _paintCells(canvas, side);
    }
    _paintAxis(canvas, side);
  }

  void _paintCells(Canvas canvas, double side) {
    final reveal = _host.reveal && !_host.solved;
    for (var x = 0; x < _question.columns; x++) {
      for (var y = 0; y < _question.rows; y++) {
        final place = (x, y);
        final cell = RRect.fromRectAndRadius(
          Rect.fromLTWH(x * side, y * side, side, side).deflate(1.5),
          Radius.circular(side * .14),
        );
        final color = _question.given.contains(place)
            ? GameColors.right
            : _cells.contains(place)
            ? const Color(0xFF8CC9B2)
            : _wrong.contains(place)
            ? const Color(0xFFCBD5E1)
            : const Color(0xFFE1ECF6);
        canvas.drawRRect(cell, fillPaint(color));
        if (reveal && _question.expected.contains(place)) {
          canvas.drawRRect(cell.deflate(2), strokePaint(4, AppColors.star));
        }
      }
    }
  }

  void _nodes(Canvas canvas, double side, {bool small = false}) {
    for (var x = 0; x <= _question.columns; x++) {
      for (var y = 0; y <= _question.rows; y++) {
        canvas.drawCircle(
          Offset(x * side, y * side),
          small ? 2 : 3.5,
          fillPaint(const Color(0xFF8193AD)),
        );
      }
    }
  }

  void _lines(
    Canvas canvas,
    double side,
    Iterable<GridSegment> segments,
    Color color, [
    double width = 4,
  ]) {
    for (final segment in segments) {
      canvas.drawLine(
        Offset(segment.a.$1 * side, segment.a.$2 * side),
        Offset(segment.b.$1 * side, segment.b.$2 * side),
        strokePaint(width, color),
      );
    }
  }

  void _paintNodes(Canvas canvas, double side) {
    Offset at((int, int) p) => Offset(p.$1 * side, p.$2 * side);
    if (_question.points.isNotEmpty) {
      final grid = strokePaint(1, const Color(0xFFD5E0EC));
      for (var i = 0; i <= _question.columns; i++) {
        canvas.drawLine(at((i, 0)), at((i, _question.rows)), grid);
      }
      for (var i = 0; i <= _question.rows; i++) {
        canvas.drawLine(at((0, i)), at((_question.columns, i)), grid);
      }
      for (final point in _question.points) {
        final chosen = _cells.contains(point);
        final color = _host.solved && _question.expected.contains(point)
            ? GameColors.right
            : _wrong.contains(point)
            ? const Color(0xFFAFBCCB)
            : chosen
            ? AppColors.star
            : GameColors.chosen;
        canvas.drawCircle(at(point), side * .24, fillPaint(color));
        if (chosen) canvas.drawCircle(at(point), side * .24, strokePaint(3));
        if (_host.reveal &&
            !_host.solved &&
            _question.expected.contains(point)) {
          canvas.drawCircle(
            at(point),
            side * .34,
            strokePaint(4, AppColors.star),
          );
        }
      }
      return;
    }
    _nodes(canvas, side);
    // La moitié donnée d'une figure à compléter.
    if (_question.given.length > 1) {
      canvas.drawPath(
        Path()..addPolygon([for (final p in _question.given) at(p)], false),
        strokePaint(5, GameColors.right),
      );
    }
    if (_host.reveal && !_host.solved) {
      _lines(canvas, side, _question.model, const Color(0x99FFC53D), 9);
    }
    _lines(
      canvas,
      side,
      _segments,
      _host.solved ? GameColors.right : GameColors.chosen,
      5,
    );
    if (_from case final from?) {
      canvas.drawCircle(at(from), 11, fillPaint(AppColors.star));
      canvas.drawCircle(at(from), 11, strokePaint(2.5));
    }
  }

  void _paintAxis(Canvas canvas, double side) {
    final (w, h) = (_question.columns * side, _question.rows * side);
    final paint = strokePaint(4, shapeColors[0]);
    switch (_question.axis) {
      case 'v':
        canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), paint);
      case 'h':
        canvas.drawLine(Offset(0, h / 2), Offset(w, h / 2), paint);
      case 'd':
        canvas.drawLine(Offset.zero, Offset(w, h), paint);
    }
  }
}
