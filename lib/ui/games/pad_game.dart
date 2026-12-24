import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_theme.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'number_pad.dart';

/// Taper un ou plusieurs nombres, puis valider.
class PadGame extends StatefulWidget {
  const PadGame(this.question, this.host, {super.key});

  final PadQuestion question;
  final GameHost host;

  @override
  State<PadGame> createState() => _PadGameState();
}

class _PadGameState extends State<PadGame> {
  late final _values = List.filled(widget.question.answers.length, '');
  int _active = 0;

  PadQuestion get _question => widget.question;
  GameHost get _host => widget.host;

  /// La réponse s'écrit dans l'énoncé quand il a un seul trou.
  bool get _inText =>
      _values.length == 1 && '_'.allMatches(_question.text).length == 1;

  void _type(String key) {
    final value = _values[_active];
    if (value.length >= 11 || (key == ',' && value.contains(','))) return;
    setState(
      () => _values[_active] = switch ((value, key)) {
        ('', ',') => '0,',
        ('0', != ',') => key,
        _ => value + key,
      },
    );
    _host.effect(.tap);
  }

  double? _read(String value) => double.tryParse(value.replaceAll(',', '.'));

  bool _isRight(int index) {
    final value = _read(_values[index]);
    return value != null && (value - _question.answers[index]).abs() < 1e-6;
  }

  void _validate() {
    // Une case encore vide : le bouton y conduit.
    final empty = _values.indexOf('');
    if (empty >= 0) {
      setState(() => _active = empty);
      return;
    }
    final right = [for (var i = 0; i < _values.length; i++) _isRight(i)];
    final correct = right.every((r) => r);
    _host.submit(correct: correct, given: _values.join(' ; '));
    if (correct) return;
    setState(() {
      for (final (i, ok) in right.indexed) {
        if (!ok) _values[i] = '';
      }
      _active = right.indexOf(false);
    });
  }

  @override
  Widget build(BuildContext context) => GameLayout(
    answersShare: .7,
    statement: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        Statement(
          passage: _question.passage,
          text: _question.text,
          visual: _question.visual,
          filled: _inText ? _values.single : null,
          maxVisualHeight: 190,
        ),
        if (!_inText)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _values.length; i++) _field(context, i),
            ],
          )
        else if (_question.unit.isNotEmpty &&
            !_question.text.contains(_question.unit))
          Text(_question.unit, style: readingStyle),
        if (_host.reveal && !_host.solved)
          HintBox(
            _question.help.isEmpty
                ? context.texts.answerIs(_question.solution)
                : '${_question.help}\n'
                      '${context.texts.answerIs(_question.solution)}',
          ),
      ],
    ),
    answers: Column(
      spacing: 8,
      children: [
        NumberPad(
          decimal: _question.decimal,
          enabled: !_host.solved,
          onKey: _type,
          onErase: () {
            final value = _values[_active];
            if (value.isEmpty) return;
            setState(
              () => _values[_active] = value.substring(0, value.length - 1),
            );
          },
        ),
        ValidateButton(
          onPressed: _values.every((v) => v.isEmpty) || _host.solved
              ? null
              : _validate,
        ),
      ],
    ),
  );

  Widget _field(BuildContext context, int index) {
    final label = index < _question.labels.length
        ? _question.labels[index]
        : '';
    // « h », « min » suivent le nombre ; « A » ou « 20 × 4 » le précèdent.
    final after = const {
      'h', 'min', 's', 'heures', 'minutes', 'm', 'cm', //
    }.contains(label);
    final active = index == _active && !_host.solved;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (!after && label.isNotEmpty)
          Text('$label :', style: readingStyle.copyWith(fontSize: 22)),
        Semantics(
          label: context.texts.answerField,
          value: _values[index],
          child: GestureDetector(
            onTap: () => setState(() => _active = index),
            child: Container(
              constraints: const BoxConstraints(minWidth: 78, minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _host.solved ? GameColors.rightFill : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  width: 3,
                  color: _host.solved
                      ? GameColors.right
                      : active
                      ? GameColors.chosen
                      : GameColors.slot,
                ),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  _values[index],
                  style: readingStyle.copyWith(
                    fontSize: 32,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (after)
          Text(label, style: readingStyle.copyWith(fontSize: 22))
        else if (_question.unit.isNotEmpty)
          Text(_question.unit, style: readingStyle),
      ],
    );
  }
}
