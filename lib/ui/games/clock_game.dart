import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';

/// Placer les aiguilles, en les tournant ou avec les flèches.
class ClockGame extends StatefulWidget {
  const ClockGame(this.question, this.host, {super.key});

  final ClockQuestion question;
  final GameHost host;

  @override
  State<ClockGame> createState() => _ClockGameState();
}

class _ClockGameState extends State<ClockGame> {
  int _hour = 12;
  late int _minute = widget.question.lockMinute ? widget.question.minute : 0;
  bool _movesHour = true;

  ClockQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  double get _hourTurn => (_hour % 12 + _minute / 60) / 12;

  /// Tour complet, entre 0 et 1, depuis le haut.
  double _turn(Offset point, double side) {
    final v = point - Offset(side / 2, side / 2);
    return (atan2(v.dx, -v.dy) / (2 * pi)) % 1;
  }

  double _gap(double a, double b) {
    final d = (a - b).abs() % 1;
    return min(d, 1 - d);
  }

  void _start(Offset point, double side) {
    final turn = _turn(point, side);
    final radius = (point - Offset(side / 2, side / 2)).distance / (side / 2);
    // Près du centre, seule la petite aiguille peut être visée.
    _movesHour =
        _question.lockMinute ||
        _gap(turn, _hourTurn) + (radius > .55 ? .08 : 0) <
            _gap(turn, _minute / 60);
    _drag(point, side);
  }

  void _drag(Offset point, double side) {
    if (_host.solved) return;
    final turn = _turn(point, side);
    setState(() {
      if (_movesHour) {
        final hour = (turn * 12 - _minute / 60).round() % 12;
        _hour = hour == 0 ? 12 : hour;
      } else {
        final steps = 60 ~/ _question.minuteStep;
        _minute = (turn * steps).round() % steps * _question.minuteStep;
      }
    });
  }

  void _validate() => _host.submit(
    correct: _hour % 12 == _question.hour % 12 && _minute == _question.minute,
    given: '$_hour h ${_minute.toString().padLeft(2, '0')}',
  );

  @override
  Widget build(BuildContext context) => GameLayout(
    scrollable: false,
    padding: const EdgeInsets.all(12),
    statement: Column(
      spacing: 10,
      children: [
        Statement(text: _question.text),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final side = min(box.maxWidth, box.maxHeight);
              return Semantics(
                label: context.texts.clock,
                value: '$_hour h $_minute',
                child: GestureDetector(
                  onPanDown: (d) => _start(d.localPosition, side),
                  onPanUpdate: (d) => _drag(d.localPosition, side),
                  child: CustomPaint(
                    size: Size.square(side),
                    painter: DrawPainter((canvas, size) {
                      drawClock(
                        canvas,
                        size,
                        hour: _hour + _minute / 60,
                        minute: _minute.toDouble(),
                      );
                      if (_host.reveal && !_host.solved) _hint(canvas, size);
                    }),
                  ),
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            _arrows(
              context.texts.hourHand,
              shapeColors[0],
              (step) => setState(() {
                final hour = (_hour + step) % 12;
                _hour = hour == 0 ? 12 : hour;
              }),
            ),
            if (!_question.lockMinute)
              _arrows(
                context.texts.minuteHand,
                shapeColors[1],
                (step) => setState(
                  () => _minute = (_minute + step * _question.minuteStep) % 60,
                ),
              ),
          ],
        ),
      ],
    ),
    answers: ValidateButton(onPressed: _host.solved ? null : _validate),
  );

  /// Places attendues, et le compte de 5 en 5 jusqu'à la grande aiguille.
  void _hint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    Offset at(double turn, double radius) =>
        center + Offset(sin(turn * 2 * pi), -cos(turn * 2 * pi)) * radius;
    canvas.drawCircle(
      at((_question.hour % 12 + _question.minute / 60) / 12, r * .5),
      13,
      fillPaint(const Color(0xCCFFC53D)),
    );
    if (_question.lockMinute) return;
    for (var m = 5; m <= _question.minute; m += 5) {
      drawText(
        canvas,
        '$m',
        at(m / 60, r * .52),
        size: r * .1,
        color: shapeColors[1],
      );
    }
    canvas.drawCircle(
      at(_question.minute / 60, r * .9),
      11,
      strokePaint(4, AppColors.star),
    );
  }

  Widget _arrows(String label, Color color, ValueChanged<int> move) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: 17,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (final (icon, step) in [
            (Icons.rotate_left_rounded, -1),
            (Icons.rotate_right_rounded, 1),
          ])
            GameTile(
              onCard: true,
              minHeight: 54,
              minWidth: 58,
              semanticLabel: '$label, ${step > 0 ? '+' : '−'}',
              onTap: _host.solved ? null : () => move(step),
              child: Icon(icon, size: 28, color: color),
            ),
        ],
      ),
    ],
  );
}
