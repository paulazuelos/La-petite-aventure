import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'statement_text.dart';
import 'visual_view.dart';

/// Toucher chaque objet, puis choisir combien il y en a.
class CountGame extends StatefulWidget {
  const CountGame(this.question, this.host, {super.key});

  final CountQuestion question;
  final GameHost host;

  @override
  State<CountGame> createState() => _CountGameState();
}

class _CountGameState extends State<CountGame> {
  /// Objets touchés, dans l'ordre : le rang est écrit dessous.
  final _touched = <int>[];
  final _wrong = <int>{};
  int? _chosen;
  Timer? _demo;

  CountQuestion get _question => widget.question;

  void _touch(int index) {
    if (_touched.contains(index) || widget.host.solved) return;
    setState(() => _touched.add(index));
    widget.host.effect(.tap);
    if (_question.countAloud) widget.host.speak('${_touched.length}');
  }

  @override
  void didUpdateWidget(CountGame old) {
    super.didUpdateWidget(old);
    // Deuxième erreur : les objets se comptent un à un.
    if (widget.host.reveal && !old.host.reveal) {
      _touched.clear();
      _demo = Timer.periodic(const Duration(milliseconds: 900), (timer) {
        if (!mounted || _touched.length == _question.objects.count) {
          timer.cancel();
          return;
        }
        final next = [
          for (var i = 0; i < _question.objects.count; i++)
            if (!_touched.contains(i)) i,
        ].first;
        setState(() => _touched.add(next));
        widget.host.speak('${_touched.length}');
      });
    }
  }

  @override
  void dispose() {
    _demo?.cancel();
    super.dispose();
  }

  void _choose(int value) {
    final correct = value == _question.objects.count;
    _demo?.cancel();
    setState(() => correct ? _chosen = value : _wrong.add(value));
    widget.host.submit(correct: correct, given: '$value');
  }

  @override
  Widget build(BuildContext context) {
    final objects = _question.objects;
    final host = widget.host;
    return GameLayout(
      scrollable: false,
      statement: LayoutBuilder(
        builder: (context, box) {
          final fit = sqrt(box.maxWidth * box.maxHeight / objects.count) * .8;
          final size = fit.clamp(48.0, host.kindergarten ? 84.0 : 72.0);
          Widget object(int index) {
            final rank = _touched.indexOf(index);
            return Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _touch(index),
                child: AnimatedContainer(
                  duration: host.motion,
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: rank < 0 ? GameColors.tile : GameColors.rightFill,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    children: [
                      Center(child: VisualView.image(objects.image, size * .7)),
                      if (rank >= 0)
                        Positioned(
                          right: 5,
                          bottom: 0,
                          child: Text(
                            '${rank + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              color: GameColors.right,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }

          if (objects.scattered) {
            final places = scatter(
              objects.count,
              objects.seed,
              box.maxWidth,
              box.maxHeight,
              size,
            );
            return SizedBox.expand(
              child: Stack(
                children: [
                  for (final (index, place) in places.indexed)
                    Positioned(
                      left: place.dx,
                      top: place.dy,
                      child: object(index),
                    ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [for (var i = 0; i < objects.count; i++) object(i)],
            ),
          );
        },
      ),
      answers: Row(
        spacing: 10,
        children: [
          for (final value in _question.choices)
            Expanded(
              child: GameTile(
                minHeight: host.touch + 6,
                look: value == _chosen
                    ? TileLook.right
                    : _wrong.contains(value)
                    ? TileLook.faded
                    : host.reveal
                    ? (value == objects.count
                          ? TileLook.hinted
                          : TileLook.faded)
                    : TileLook.normal,
                onTap:
                    host.solved ||
                        _wrong.contains(value) ||
                        (host.reveal && value != objects.count)
                    ? null
                    : () => _choose(value),
                child: StatementText('$value', fontSize: 32),
              ),
            ),
        ],
      ),
    );
  }
}
