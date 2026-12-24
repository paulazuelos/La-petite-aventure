import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_theme.dart';
import 'game_host.dart';
import 'game_parts.dart';

/// Écrire un mot avec des tuiles.
class LettersGame extends StatefulWidget {
  const LettersGame(this.question, this.host, {super.key});

  final LettersQuestion question;
  final GameHost host;

  @override
  State<LettersGame> createState() => _LettersGameState();
}

class _LettersGameState extends State<LettersGame> {
  late final List<int?> _slots = List.filled(
    widget.question.answer.length,
    null,
  );

  /// Lettres reconnues justes après un essai : elles ne bougent plus.
  final _fixed = <int>{};

  LettersQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  void _take(int tile) {
    final free = _slots.indexOf(null);
    if (free < 0 || _host.solved) return;
    setState(() => _slots[free] = tile);
    if (_slots.contains(null)) {
      _host.effect(.tap);
      return;
    }
    final given = [for (final i in _slots) _question.tiles[i!]];
    final right = [
      for (final (place, letter) in given.indexed)
        letter == _question.answer[place],
    ];
    final correct = right.every((r) => r);
    _host.submit(correct: correct, given: given.join());
    if (correct) return;
    setState(() {
      for (final (place, ok) in right.indexed) {
        if (ok) {
          _fixed.add(place);
        } else {
          _slots[place] = null;
        }
      }
    });
  }

  int? get _hinted {
    final free = _slots.indexOf(null);
    if (!_host.reveal || free < 0) return null;
    for (var i = 0; i < _question.tiles.length; i++) {
      if (!_slots.contains(i) && _question.tiles[i] == _question.answer[free]) {
        return i;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final model = Text(
      _question.answer.join(),
      style: readingStyle.copyWith(fontSize: 36, letterSpacing: 2),
    );
    final hinted = _hinted;
    return GameLayout(
      statement: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Statement(
            text: _question.text,
            visual: _question.visual,
            maxVisualHeight: 150,
          ),
          switch (_question.model) {
            WordModel.visible => model,
            WordModel.brief => BriefView(
              delay: const Duration(seconds: 3),
              forceVisible: _host.reveal,
              child: model,
            ),
            WordModel.hidden => _host.reveal ? model : const SizedBox.shrink(),
          },
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: [
              for (final (place, tile) in _slots.indexed)
                Semantics(
                  label: tile == null
                      ? context.texts.emptySlot(place + 1)
                      : _question.tiles[tile],
                  child: GestureDetector(
                    onTap:
                        tile == null || _host.solved || _fixed.contains(place)
                        ? null
                        : () => setState(() => _slots[place] = null),
                    child: _slot(place, tile),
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
          for (final (index, letters) in _question.tiles.indexed)
            GameTile(
              minHeight: 60,
              minWidth: 60,
              look: _slots.contains(index)
                  ? TileLook.faded
                  : index == hinted
                  ? TileLook.hinted
                  : TileLook.normal,
              onTap: _slots.contains(index) || _host.solved
                  ? null
                  : () => _take(index),
              child: Text(letters, style: readingStyle.copyWith(fontSize: 28)),
            ),
        ],
      ),
    );
  }

  Widget _slot(int place, int? tile) {
    final right = _host.solved || _fixed.contains(place);
    return Container(
      constraints: BoxConstraints(
        minWidth: _slots.length > 7 ? 36 : 46,
        minHeight: 54,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: right ? GameColors.rightFill : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 2.5,
          color: right
              ? GameColors.right
              : tile == null
              ? GameColors.slot
              : GameColors.chosen,
        ),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tile == null ? '' : _question.tiles[tile],
              style: readingStyle.copyWith(fontSize: 28, height: 1.1),
            ),
            // La coche double la couleur.
            if (right)
              const Icon(
                Icons.check_rounded,
                size: 14,
                color: GameColors.right,
              ),
          ],
        ),
      ),
    );
  }
}
