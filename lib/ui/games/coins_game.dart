import 'package:material_ui/material_ui.dart';

import '../../domain/games/french_numbers.dart';
import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'visual_view.dart';

/// Donner une somme avec des pièces et des billets.
class CoinsGame extends StatefulWidget {
  const CoinsGame(this.question, this.host, {super.key});

  final CoinsQuestion question;
  final GameHost host;

  @override
  State<CoinsGame> createState() => _CoinsGameState();
}

class _CoinsGameState extends State<CoinsGame> {
  final _paid = <int>[];

  CoinsQuestion get _question => widget.question;
  GameHost get _host => widget.host;
  int get _total => _paid.fold(0, (sum, value) => sum + value);

  void _validate() => _host.submit(
    correct:
        _total == _question.target &&
        (_question.exactCount == null || _paid.length == _question.exactCount),
    given: '${formatEuros(_total)} (${_paid.map(MoneyPiece.name).join(', ')})',
  );

  /// Une façon de compléter la somme à partir de ce qui est posé.
  List<int>? _complete(int rest, int? count, int from, List<int> sorted) {
    if (rest == 0 && (count == null || count == 0)) return [];
    if (rest <= 0 || count == 0) return null;
    for (var i = from; i < sorted.length; i++) {
      if (sorted[i] > rest) continue;
      // Au-delà de ce nombre de pièces, la somme ne peut plus être atteinte.
      if (count != null && sorted[i] * count < rest) return null;
      final next = _complete(
        rest - sorted[i],
        count == null ? null : count - 1,
        i,
        sorted,
      );
      if (next != null) return [sorted[i], ...next];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [..._question.offered]..sort((a, b) => b - a);
    final next = !_host.reveal || _host.solved
        ? null
        : _complete(
            _question.target - _total,
            _question.exactCount == null
                ? null
                : _question.exactCount! - _paid.length,
            0,
            sorted,
          )?.firstOrNull;
    return GameLayout(
      statement: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          Statement(text: _question.text),
          CustomPaint(
            foregroundPainter: DrawPainter(
              (canvas, size) => drawDashed(
                canvas,
                Path()..addRRect(
                  RRect.fromRectAndRadius(
                    (Offset.zero & size).deflate(2),
                    const Radius.circular(20),
                  ),
                ),
                strokePaint(
                  3,
                  _host.solved ? GameColors.right : GameColors.slot,
                ),
              ),
            ),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 130),
              padding: const EdgeInsets.all(14),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, value) in _paid.indexed)
                    Semantics(
                      button: true,
                      label: context.texts.removePiece(MoneyPiece.name(value)),
                      child: GestureDetector(
                        onTap: _host.solved
                            ? null
                            : () => setState(() => _paid.removeAt(index)),
                        child: MoneyPiece(value),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Text(
            context.texts.paidSoFar(formatEuros(_total)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
      answers: Column(
        spacing: 10,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final value in _question.offered)
                Semantics(
                  button: true,
                  label: MoneyPiece.name(value),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _host.solved || _paid.length >= 20
                        ? null
                        : () {
                            _host.effect(.tap);
                            setState(() => _paid.add(value));
                          },
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: value == next ? AppColors.star : null,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: MoneyPiece(value),
                    ),
                  ),
                ),
            ],
          ),
          ValidateButton(
            label: context.texts.pay,
            onPressed: _paid.isEmpty || _host.solved ? null : _validate,
          ),
        ],
      ),
    );
  }
}
