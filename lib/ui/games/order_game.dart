import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../../domain/games/visual.dart';
import '../shared/texts.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'statement_text.dart';
import 'visual_view.dart';

/// Remettre des éléments dans l'ordre. Toucher un élément le pose à la première
/// place libre ; toucher un élément posé le reprend.
class OrderGame extends StatefulWidget {
  const OrderGame(this.question, this.host, {super.key});

  final OrderQuestion question;
  final GameHost host;

  @override
  State<OrderGame> createState() => _OrderGameState();
}

class _OrderGameState extends State<OrderGame> {
  late final List<int?> _slots = List.filled(
    widget.question.orders.first.length,
    null,
  );

  OrderQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  String _label(int index) => _question.items[index].label;

  /// Les places justes selon l'ordre accepté le plus proche.
  List<bool> _rightPlaces() {
    var best = List.filled(_slots.length, false);
    for (final order in _question.orders) {
      final right = [
        for (final (place, index) in _slots.indexed)
          index != null &&
              place < order.length &&
              _label(order[place]) == _label(index),
      ];
      if (right.where((r) => r).length > best.where((r) => r).length) {
        best = right;
      }
    }
    return best;
  }

  void _take(int index) {
    final free = _slots.indexOf(null);
    if (free < 0 || _host.solved) return;
    setState(() => _slots[free] = index);
    final speech =
        _question.itemSpeech?[index] ??
        (_host.readAloud ? _label(index) : null);
    if (_slots.contains(null)) {
      if (speech != null && speech.isNotEmpty) {
        _host.speak(speech);
      } else {
        _host.effect(.tap);
      }
      return;
    }
    final right = _rightPlaces();
    final correct = right.every((r) => r);
    _host.submit(
      correct: correct,
      given: _slots.map((i) => _label(i!)).join(_words ? ' ' : ', '),
    );
    if (correct) return;
    // Les éléments bien placés restent, les autres reviennent.
    setState(() {
      for (final (place, ok) in right.indexed) {
        if (!ok) _slots[place] = null;
      }
    });
  }

  bool get _words => _question.items.every(
    (item) => item is TextVisual && !RegExp(r'\d').hasMatch(item.text),
  );
  bool get _lengths => _question.items.first is LengthVisual;

  /// Prochain élément attendu, éclairé après deux erreurs.
  int? get _hinted {
    final free = _slots.indexOf(null);
    if (!_host.reveal || free < 0) return null;
    // L'ordre accepté qui commence comme ce qui est déjà posé.
    final order = _question.orders.firstWhere(
      (order) => [
        for (final (place, index) in _slots.indexed)
          index == null || _label(order[place]) == _label(index),
      ].every((ok) => ok),
      orElse: () => _question.orders.first,
    );
    for (var i = 0; i < _question.items.length; i++) {
      if (!_slots.contains(i) && _label(i) == _label(order[free])) return i;
    }
    return null;
  }

  Widget _face(int index, {bool small = false}) {
    final visual = _question.items[index];
    return switch (visual) {
      TextVisual(cursive: false, :final text) => StatementText(
        text,
        fontSize: 25,
      ),
      LengthVisual() => SizedBox(
        height: 32,
        width: 230,
        child: FittedBox(child: VisualView(visual)),
      ),
      _ => SizedBox.square(
        dimension: small ? 62 : 84,
        child: FittedBox(child: VisualView(visual)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final hinted = _hinted;
    final images = _question.items.any((item) => item is! TextVisual);
    return GameLayout(
      statement: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          if (_question.passage case final passage?)
            BriefView(
              delay: _question.hideAfter,
              forceVisible: _host.solved || _host.reveal,
              child: PassageView(passage),
            ),
          Statement(
            text: _question.text,
            visual: _question.visual,
            maxVisualHeight: 120,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: [
              for (final (place, index) in _slots.indexed)
                Semantics(
                  button: index != null,
                  label: index == null
                      ? context.texts.emptySlot(place + 1)
                      : _label(index),
                  child: GestureDetector(
                    onTap: index == null || _host.solved
                        ? null
                        : () => setState(() => _slots[place] = null),
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: _lengths ? 250 : (images ? 78 : 58),
                        minHeight: images && !_lengths ? 78 : 50,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _host.solved
                            ? GameColors.rightFill
                            : index == null
                            ? Colors.white
                            : GameColors.chosenFill,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          width: 2.5,
                          color: _host.solved
                              ? GameColors.right
                              : index == null
                              ? GameColors.slot
                              : GameColors.chosen,
                        ),
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: index == null
                            ? Text(
                                '${place + 1}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: GameColors.slot,
                                ),
                              )
                            : _face(index, small: true),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      answers: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          for (var i = 0; i < _question.items.length; i++)
            if (!_slots.contains(i))
              GameTile(
                look: i == hinted ? TileLook.hinted : TileLook.normal,
                minHeight: _host.touch,
                minWidth: _host.touch,
                onTap: _host.solved ? null : () => _take(i),
                semanticLabel: _question.itemSpeech?[i],
                child: _face(i),
              ),
        ],
      ),
    );
  }
}
