import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'number_pad.dart';
import 'shape_painters.dart';

/// Opération posée, remplie chiffre par chiffre. Une seule case est active.
class ColumnsGame extends StatefulWidget {
  const ColumnsGame(this.question, this.host, {super.key});

  final ColumnsQuestion question;
  final GameHost host;

  @override
  State<ColumnsGame> createState() => _ColumnsGameState();
}

class _ColumnsGameState extends State<ColumnsGame> {
  int _step = 0;

  /// Erreurs sur la case en cours : l'aide ne montre que celle-là.
  int _errors = 0;
  String _typed = '';

  ColumnsQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  void _type(String key) {
    if (_step >= _question.steps.length) return;
    final step = _question.steps[_step];
    final expected = step.digit.replaceAll(',', '');
    final typed = _typed + key;
    if (typed.length < expected.length && expected.startsWith(typed)) {
      setState(() => _typed = typed);
      return;
    }
    if (typed != expected) {
      setState(() {
        _typed = '';
        _errors++;
      });
      _host.submit(correct: false, given: '${step.hint} : $typed');
      return;
    }
    setState(() {
      _typed = '';
      _errors = 0;
      _step++;
    });
    if (_step == _question.steps.length) {
      _host.submit(correct: true, given: _question.solution);
    } else {
      _host.effect(.tap);
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = _question.steps;
    final current = _step < steps.length ? steps[_step] : null;
    return GameLayout(
      statement: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          Statement(text: _question.text),
          LayoutBuilder(
            builder: (context, box) {
              final columns = _question.grid
                  .map((row) => row.length)
                  .reduce(max);
              final side = min(46.0, box.maxWidth / columns);
              return SizedBox(
                width: side * columns,
                child: _grid(side, columns, current),
              );
            },
          ),
          if (current != null && _errors > 0)
            HintBox(
              _errors > 1 ? '${current.hint} → ${current.digit}' : current.hint,
            ),
        ],
      ),
      answers: NumberPad(
        enabled: !_host.solved,
        onKey: _type,
        onErase: _typed.isEmpty ? null : () => setState(() => _typed = ''),
      ),
    );
  }

  Widget _grid(double side, int columns, ColumnStep? current) {
    final heights = [
      for (var row = 0; row < _question.grid.length; row++)
        _question.smallRows.contains(row) ? side * .72 : side,
    ];
    final tops = [0.0];
    for (final h in heights) {
      tops.add(tops.last + h);
    }
    return SizedBox(
      height: tops.last,
      child: Stack(
        children: [
          for (final (y, row) in _question.grid.indexed)
            for (final (x, text) in row.indexed)
              if (text.isNotEmpty)
                Positioned(
                  left: x * side,
                  top: tops[y],
                  width: side,
                  height: heights[y],
                  child: _digit(text, small: _question.smallRows.contains(y)),
                ),
          for (final (i, step) in _question.steps.indexed)
            Positioned(
              left: step.column * side,
              top: tops[step.row],
              width: side,
              height: heights[step.row],
              child: i < _step
                  ? _digit(
                      step.digit,
                      small: _question.smallRows.contains(step.row),
                      color: _question.smallRows.contains(step.row)
                          ? shapeColors[0]
                          : GameColors.right,
                    )
                  : step == current
                  ? Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3D6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: GameColors.chosen, width: 3),
                      ),
                      child: _digit(_typed, small: false),
                    )
                  // Les retenues à venir ne se montrent pas : elles
                  // donneraient la réponse.
                  : _question.smallRows.contains(step.row)
                  ? const SizedBox()
                  : Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFC3CFDF)),
                      ),
                    ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: DrawPainter((canvas, size) {
                  for (final row in _question.lines) {
                    canvas.drawLine(
                      Offset(0, tops[row + 1]),
                      Offset(size.width, tops[row + 1]),
                      strokePaint(3),
                    );
                  }
                  if (_question.divider case final divider?) {
                    final x = divider * side - side * .3;
                    canvas.drawLine(
                      Offset(x, 0),
                      Offset(x, size.height),
                      strokePaint(3),
                    );
                    canvas.drawLine(
                      Offset(x, tops[1]),
                      Offset(size.width, tops[1]),
                      strokePaint(3),
                    );
                  }
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _digit(String text, {required bool small, Color? color}) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: readingStyle.copyWith(
          fontSize: small ? 20 : 32,
          height: 1.1,
          color: color ?? AppColors.ink,
          fontWeight: color == null ? FontWeight.w400 : FontWeight.w700,
        ),
      ),
    ),
  );
}
