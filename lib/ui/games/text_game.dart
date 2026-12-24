import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'statement_text.dart';

/// Toucher dans un texte les mots qui répondent à la question.
class TextGame extends StatefulWidget {
  const TextGame(this.question, this.host, {super.key});

  final TextQuestion question;
  final GameHost host;

  @override
  State<TextGame> createState() => _TextGameState();
}

class _TextGameState extends State<TextGame> {
  final _chosen = <int>{};

  TextQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  void _validate() {
    final correct =
        _chosen.containsAll(_question.target) &&
        _chosen.length <= _question.target.length + _question.tolerance;
    final given = _chosen.toList()..sort();
    _host.submit(
      correct: correct,
      given: given.map((i) => _question.words[i]).join(' '),
    );
    if (!correct) setState(() => _chosen.retainAll(_question.target));
  }

  @override
  Widget build(BuildContext context) => GameLayout(
    padding: const EdgeInsets.all(14),
    statement: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: GameColors.tile,
            borderRadius: BorderRadius.circular(16),
          ),
          child: StatementText(_question.text, fontSize: 22),
        ),
        Wrap(
          children: [
            for (final (index, word) in _question.words.indexed)
              Semantics(
                button: true,
                selected: _chosen.contains(index),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _host.solved
                      ? null
                      : () => setState(() {
                          if (!_chosen.remove(index)) _chosen.add(index);
                        }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 5,
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 1),
                    color: _color(index),
                    child: Text(frenchSpaces(word), style: readingStyle),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
    answers: ValidateButton(
      onPressed: _chosen.isEmpty || _host.solved ? null : _validate,
    ),
  );

  Color? _color(int index) {
    if (_host.solved && _question.target.contains(index)) {
      return const Color(0xFFA9D6C6);
    }
    if (_chosen.contains(index)) return const Color(0xFFFFDC85);
    if (_host.reveal && _question.target.contains(index)) return AppColors.sand;
    return null;
  }
}
