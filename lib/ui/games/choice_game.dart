import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../../domain/games/visual.dart';
import '../shared/texts.dart';
import '../theme/app_theme.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'statement_text.dart';
import 'visual_view.dart';

/// Choisir une ou plusieurs réponses.
class ChoiceGame extends StatefulWidget {
  const ChoiceGame(this.question, this.host, {super.key});

  final ChoiceQuestion question;
  final GameHost host;

  @override
  State<ChoiceGame> createState() => _ChoiceGameState();
}

class _ChoiceGameState extends State<ChoiceGame> {
  final _wrong = <int>{};
  final _chosen = <int>{};

  ChoiceQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  void _tap(int index) {
    if (_question.multiple) {
      setState(() {
        if (!_chosen.remove(index)) _chosen.add(index);
      });
      if (_question.choiceSpeech?[index] case final speech?) {
        _host.speak(speech);
      } else {
        _host.effect(.tap);
      }
      return;
    }
    final correct = _question.answers.contains(index);
    setState(() => (correct ? _chosen : _wrong).add(index));
    _host.submit(correct: correct, given: _question.choices[index].label);
  }

  void _validate() {
    final given = [for (final i in _chosen) _question.choices[i].label];
    final correct =
        _chosen.length == _question.answers.length &&
        _chosen.containsAll(_question.answers);
    _host.submit(correct: correct, given: given.join(', '));
    // Les bons choix restent, l'enfant ne recommence pas tout.
    if (!correct) setState(() => _chosen.retainAll(_question.answers));
  }

  TileLook _look(int index) {
    final right = _question.answers.contains(index);
    if (_host.solved && right) return TileLook.right;
    if (_wrong.contains(index)) return TileLook.faded;
    if (_chosen.contains(index)) return TileLook.chosen;
    if (_host.reveal) return right ? TileLook.hinted : TileLook.faded;
    return TileLook.normal;
  }

  @override
  Widget build(BuildContext context) {
    final question = _question;
    final hasStatement =
        question.text.isNotEmpty ||
        question.visual != null ||
        question.passage != null;
    final choices = _Choices(
      choices: question.choices,
      stacked: question.stacked,
      touch: _host.touch,
      look: _look,
      large: !hasStatement,
      onTap: (index) {
        final blocked =
            _host.solved ||
            _wrong.contains(index) ||
            (_host.reveal && !question.answers.contains(index));
        return blocked ? null : () => _tap(index);
      },
    );
    final answers = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        choices,
        if (question.multiple)
          ValidateButton(
            onPressed: _chosen.isEmpty || _host.solved ? null : _validate,
          ),
      ],
    );
    if (!hasStatement) {
      // Tout tient dans les réponses : elles prennent la place de l'énoncé.
      return LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(child: answers),
          ),
        ),
      );
    }
    final statement = Statement(
      passage: question.passage,
      text: question.text,
      visual: question.visual,
      // Des réponses en images ont besoin de place.
      maxVisualHeight: question.choices.first is TextVisual ? 230 : 170,
    );
    return GameLayout(
      statement: BriefView(
        delay: question.hideAfter,
        forceVisible: _host.solved || _host.reveal,
        child: statement,
      ),
      answers: answers,
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.choices,
    required this.stacked,
    required this.touch,
    required this.look,
    required this.onTap,
    required this.large,
  });

  final List<Visual> choices;
  final bool stacked;
  final double touch;
  final TileLook Function(int index) look;
  final VoidCallback? Function(int index) onTap;
  final bool large;

  static const _gap = 10.0;

  /// Largeur du plus long texte, ou `null` si un choix est un dessin.
  double? _textWidth(BuildContext context) {
    var widest = 0.0;
    for (final choice in choices) {
      if (choice is! TextVisual || choice.cursive) return null;
      final painter = TextPainter(
        text: TextSpan(
          text: choice.text,
          style: DefaultTextStyle.of(context).style
              .merge(readingStyle)
              .copyWith(fontSize: 26),
        ),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: TextDirection.ltr,
      )..layout();
      widest = max(widest, painter.width);
      painter.dispose();
    }
    return widest;
  }

  int _columns(double width, double? text) {
    final n = choices.length;
    if (choices.first is SnailVisual) return min(n, 6);
    if (stacked) return 1;
    if (text == null) {
      if (large) return n <= 1 ? 1 : (n == 3 || n > 4 ? 3 : 2);
      return n <= 4 ? n : 3;
    }
    // Rangées pleines : 4 choix en 4, 2 ou 1 colonnes, jamais 3 et 1.
    for (final columns in [6, 5, 4, 3, 2]) {
      final full = n == columns || (n > columns && n % columns == 0);
      final five = n == 5 && columns == 3;
      if (!full && !five) continue;
      if (columns > 4 && text > 30) continue;
      if (text + 32 <= (width - _gap * (columns - 1)) / columns) return columns;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final text = _textWidth(context);
    return LayoutBuilder(
      builder: (context, box) {
        final columns = _columns(box.maxWidth, text);
        final width = (box.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: _gap,
          runSpacing: 8,
          children: [
            for (final (index, choice) in choices.indexed)
              SizedBox(
                width: width,
                child: GameTile(
                  look: look(index),
                  onTap: onTap(index),
                  minHeight: touch,
                  semanticLabel: context.texts.choice(choice.label),
                  padding: text == null
                      ? const EdgeInsets.all(6)
                      : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: _content(choice, width, box.maxWidth),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _content(Visual choice, double width, double total) =>
      switch (choice) {
        TextVisual(cursive: false, :final text) => ExcludeSemantics(
          child: StatementText(text, fontSize: 26),
        ),
        LengthVisual() => SizedBox(
          width: double.infinity,
          child: FittedBox(child: VisualView(choice)),
        ),
        SnailVisual() => SizedBox(
          height: min(width - 14, 90),
          child: FittedBox(child: VisualView(choice)),
        ),
        _ => SizedBox(
          height: min(width - 18, large ? 170 : 130),
          child: FittedBox(child: VisualView(choice, fontSize: 40)),
        ),
      };
}
