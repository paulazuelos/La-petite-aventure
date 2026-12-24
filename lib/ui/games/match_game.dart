import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../../domain/games/visual.dart';
import '../shared/texts.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'statement_text.dart';
import 'visual_view.dart';

/// Relier des paires, en deux colonnes ou en cartes retournées.
class MatchGame extends StatelessWidget {
  const MatchGame(this.question, this.host, {super.key});

  final MatchQuestion question;
  final GameHost host;

  @override
  Widget build(BuildContext context) =>
      question.memory ? _Memory(question, host) : _Columns(question, host);
}

Widget _face(Visual visual, {double size = 60}) => switch (visual) {
  TextVisual(cursive: false, :final text) => StatementText(text, fontSize: 22),
  _ => SizedBox.square(
    dimension: size,
    child: FittedBox(child: VisualView(visual)),
  ),
};

class _Columns extends StatefulWidget {
  const _Columns(this.question, this.host);

  final MatchQuestion question;
  final GameHost host;

  @override
  State<_Columns> createState() => _ColumnsState();
}

class _ColumnsState extends State<_Columns> {
  final _done = <int>{};
  int? _left;
  int? _right;

  List<(Visual, Visual)> get _pairs => widget.question.pairs;
  late final _order = widget.question.rightOrder.isEmpty
      ? [for (var i = 0; i < _pairs.length; i++) i]
      : widget.question.rightOrder;

  bool _matches(int left, int right) =>
      left == right || _pairs[left].$2.label == _pairs[right].$2.label;

  void _tap({int? left, int? right}) {
    if (widget.host.solved) return;
    setState(() {
      _left = left ?? _left;
      _right = right ?? _right;
    });
    final (l, r) = (_left, _right);
    if (l == null || r == null) {
      final visual = left != null ? _pairs[left].$1 : _pairs[right!].$2;
      if (widget.host.readAloud) {
        widget.host.speak(visual.label);
      } else {
        widget.host.effect(.tap);
      }
      return;
    }
    _left = _right = null;
    if (!_matches(l, r)) {
      widget.host.submit(
        correct: false,
        given: '${_pairs[l].$1.label} → ${_pairs[r].$2.label}',
      );
      return;
    }
    setState(() => _done.add(l));
    if (_done.length == _pairs.length) {
      widget.host.submit(correct: true, given: widget.question.solution);
    } else {
      widget.host.effect(.tap);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Après deux erreurs, une paire est faite avec l'enfant.
    final hinted = !widget.host.reveal || widget.host.solved
        ? null
        : _left ??
              [
                for (var i = 0; i < _pairs.length; i++)
                  if (!_done.contains(i)) i,
              ].firstOrNull;
    TileLook look(int index, {required bool selected}) => _done.contains(index)
        ? TileLook.right
        : selected
        ? TileLook.chosen
        : index == hinted
        ? TileLook.hinted
        : TileLook.normal;
    Widget tile(int index, Visual visual, {required bool left}) {
      final done = _done.contains(index);
      return GameTile(
        onCard: true,
        minHeight: widget.host.touch,
        look: look(index, selected: index == (left ? _left : _right)),
        onTap: done
            ? null
            : () => left ? _tap(left: index) : _tap(right: index),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Flexible(child: _face(visual)),
            // Le même numéro des deux côtés double la couleur.
            if (done)
              CircleAvatar(
                radius: 11,
                backgroundColor: GameColors.right,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return GameLayout(
      padding: const EdgeInsets.all(12),
      statement: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          for (var row = 0; row < _pairs.length; row++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 34,
                children: [
                  Expanded(child: tile(row, _pairs[row].$1, left: true)),
                  Expanded(
                    child: tile(
                      _order[row],
                      _pairs[_order[row]].$2,
                      left: false,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Memory extends StatefulWidget {
  const _Memory(this.question, this.host);

  final MatchQuestion question;
  final GameHost host;

  @override
  State<_Memory> createState() => _MemoryState();
}

class _MemoryState extends State<_Memory> {
  late final _cards = [
    for (final (index, (a, b)) in widget.question.pairs.indexed) ...[
      (index, a),
      (index, b),
    ],
  ];
  late final _order = widget.question.rightOrder.length == _cards.length
      ? widget.question.rightOrder
      : [for (var i = 0; i < _cards.length; i++) i];

  final _open = <int>[];
  final _done = <int>{};
  Timer? _close;

  void _flip(int card) {
    if (_open.length == 2) {
      // Toucher une nouvelle carte referme aussitôt les deux précédentes.
      _close?.cancel();
      _open.clear();
    }
    setState(() => _open.add(card));
    widget.host.effect(.tap);
    if (_open.length < 2) return;
    final [a, b] = _open;
    if (_cards[a].$1 == _cards[b].$1) {
      setState(() {
        _done.add(_cards[a].$1);
        _open.clear();
      });
      if (_done.length == widget.question.pairs.length) {
        widget.host.submit(correct: true, given: widget.question.solution);
      } else {
        widget.host.effect(.right);
      }
      return;
    }
    // Retourner deux cartes différentes fait partie du jeu : ce n'est pas une
    // erreur.
    _close = Timer(const Duration(milliseconds: 1300), () {
      if (mounted) setState(_open.clear);
    });
  }

  @override
  void dispose() {
    _close?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GameLayout(
    padding: const EdgeInsets.all(12),
    statement: LayoutBuilder(
      builder: (context, box) {
        final columns = _cards.length <= 4 ? 2 : (_cards.length <= 9 ? 3 : 4);
        final size = ((box.maxWidth - 10 * (columns - 1)) / columns).clamp(
          56.0,
          130.0,
        );
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [for (final card in _order) _card(context, card, size)],
        );
      },
    ),
  );

  Widget _card(BuildContext context, int card, double size) {
    final (pair, visual) = _cards[card];
    final done = _done.contains(pair);
    final visible = done || _open.contains(card);
    return Semantics(
      button: true,
      label: visible ? visual.label : context.texts.hiddenCard,
      child: GestureDetector(
        onTap: visible || widget.host.solved ? null : () => _flip(card),
        child: AnimatedSwitcher(
          duration: widget.host.motion,
          child: Container(
            key: ValueKey(visible),
            width: size,
            height: size,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: done
                  ? GameColors.rightFill
                  : visible
                  ? GameColors.tile
                  : widget.host.color,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: done ? GameColors.right : Colors.white,
                width: 3,
              ),
            ),
            child: visible
                ? FittedBox(child: _face(visual, size: 100))
                : CustomPaint(
                    size: const Size.square(34),
                    painter: DrawPainter(
                      (canvas, size) => drawStar(
                        canvas,
                        size.center(Offset.zero),
                        16,
                        Colors.white70,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
