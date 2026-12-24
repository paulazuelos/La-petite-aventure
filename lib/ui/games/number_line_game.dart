import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'visual_view.dart';

/// Placer la grenouille sur une droite graduée, en la glissant ou avec les
/// flèches.
class NumberLineGame extends StatefulWidget {
  const NumberLineGame(this.question, this.host, {super.key});

  final NumberLineQuestion question;
  final GameHost host;

  @override
  State<NumberLineGame> createState() => _NumberLineGameState();
}

class _NumberLineGameState extends State<NumberLineGame> {
  /// Rang du trait où se trouve la grenouille.
  int _tick = 0;

  NumberLineQuestion get _question => widget.question;
  GameHost get _host => widget.host;
  int get _last => ((_question.max - _question.min) / _question.step).round();

  static const _margin = 22.0;

  void _moveTo(int tick) {
    if (_host.solved) return;
    setState(() => _tick = tick.clamp(0, _last));
  }

  void _validate() {
    final value = _question.min + _tick * _question.step;
    final correct =
        (value - _question.target).abs() <= _question.step / 2 + 1e-9;
    _host.submit(correct: correct, given: context.texts.placedAt(_read(value)));
  }

  /// Position lisible : « 3 », « 2,45 ».
  String _read(double value) => value
      .toStringAsFixed(2)
      .replaceAll(RegExp(r'\.?0+$'), '')
      .replaceAll('.', ',');

  @override
  Widget build(BuildContext context) => GameLayout(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
    statement: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 26,
      children: [
        Statement(text: _question.text),
        LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth - _margin * 2;
            void drag(Offset at) =>
                _moveTo(((at.dx - _margin) / width * _last).round());
            return Semantics(
              label: context.texts.numberLine,
              value: '$_tick',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => drag(d.localPosition),
                onHorizontalDragUpdate: (d) => drag(d.localPosition),
                child: SizedBox(
                  height: 124,
                  width: box.maxWidth,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: DrawPainter(
                            (canvas, size) => _paint(canvas, width),
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: _host.motion ~/ 2,
                        left: _margin + width * _tick / _last - 25,
                        top: 6,
                        child: VisualView.image('grenouille', 50),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            for (final (icon, move, label) in [
              (Icons.arrow_back_rounded, -1, context.texts.moveLeft),
              (Icons.arrow_forward_rounded, 1, context.texts.moveRight),
            ])
              GameTile(
                onCard: true,
                minHeight: 60,
                minWidth: 76,
                semanticLabel: label,
                onTap: _host.solved ? null : () => _moveTo(_tick + move),
                child: Icon(icon, size: 30, color: AppColors.ink),
              ),
          ],
        ),
      ],
    ),
    answers: ValidateButton(onPressed: _host.solved ? null : _validate),
  );

  void _paint(Canvas canvas, double width) {
    const y = 78.0;
    double x(double value) =>
        _margin +
        width * (value - _question.min) / (_question.max - _question.min);
    canvas.drawLine(
      const Offset(_margin, y),
      Offset(_margin + width, y),
      strokePaint(4),
    );
    final dense = _last > 40;
    for (var i = 0; i <= _last; i++) {
      final value = _question.min + i * _question.step;
      final numbered = _question.labels.keys.any(
        (key) => (key - value).abs() < 1e-6,
      );
      // Au-delà de 40 traits, un repère sur cinq ressort.
      final half = dense && i % 5 == 0;
      final h = numbered ? 13.0 : (half ? 10.0 : 7.0);
      canvas.drawLine(
        Offset(x(value), y - h),
        Offset(x(value), y + h),
        strokePaint(numbered ? 3.5 : (dense ? 1.2 : 2)),
      );
    }
    // Les nombres trop serrés s'écrivent une fois sur deux.
    final labels = _question.labels.entries.toList();
    final every = labels.length * 30 > width ? 2 : 1;
    for (final (i, MapEntry(key: value, value: text)) in labels.indexed) {
      if (i % every != 0) continue;
      drawText(canvas, text, Offset(x(value), y + 28), size: 17);
    }
    if (_host.reveal) {
      final at = Offset(x(_question.target), y);
      canvas.drawCircle(at, 11, fillPaint(const Color(0xB3FFC53D)));
      canvas.drawCircle(at, 11, strokePaint(3, GameColors.right));
    }
  }
}
