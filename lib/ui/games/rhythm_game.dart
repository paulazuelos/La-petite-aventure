import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'visual_view.dart';

/// Frapper le tambour une fois par syllabe. La réponse est contrôlée après un
/// silence.
class RhythmGame extends StatefulWidget {
  const RhythmGame(this.question, this.host, {super.key});

  final RhythmQuestion question;
  final GameHost host;

  static const silence = Duration(milliseconds: 1500);
  static const _demoDelay = Duration(milliseconds: 2600);
  static const _beat = Duration(milliseconds: 550);

  @override
  State<RhythmGame> createState() => _RhythmGameState();
}

class _RhythmGameState extends State<RhythmGame> {
  int _beats = 0;
  bool _down = false;
  bool _demo = false;
  Timer? _silence;
  Timer? _demoTimer;

  @override
  void initState() {
    super.initState();
    // Le compagnon frappe d'abord, une fois le mot dit.
    if (widget.question.demo) {
      _demo = true;
      _demoTimer = Timer(RhythmGame._demoDelay, _playDemo);
    }
  }

  @override
  void didUpdateWidget(RhythmGame old) {
    super.didUpdateWidget(old);
    if (widget.host.reveal && !old.host.reveal) {
      _silence?.cancel();
      _demo = true;
      _beats = 0;
      _demoTimer = Timer(RhythmGame._beat, _playDemo);
    }
  }

  void _playDemo() {
    _demoTimer = Timer.periodic(RhythmGame._beat, (timer) {
      if (!mounted) return timer.cancel();
      if (_beats == widget.question.beats) {
        timer.cancel();
        setState(() {
          _demo = false;
          _beats = 0;
        });
        return;
      }
      setState(() => _beats++);
      widget.host.effect(.drum);
    });
  }

  void _hit() {
    if (_demo || widget.host.solved) return;
    setState(() => _beats++);
    widget.host.effect(.drum);
    HapticFeedback.lightImpact();
    _silence?.cancel();
    _silence = Timer(RhythmGame.silence, _check);
  }

  void _check() {
    if (!mounted) return;
    final correct = _beats == widget.question.beats;
    final given = '$_beats';
    if (!correct) setState(() => _beats = 0);
    widget.host.submit(correct: correct, given: given);
  }

  @override
  void dispose() {
    _silence?.cancel();
    _demoTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final color = widget.host.solved ? GameColors.right : shapeColors[0];
    // Le nombre attendu n'est montré qu'une fois la réponse donnée.
    final circles = widget.host.reveal || _demo ? question.beats : _beats;
    return GameLayout(
      statement: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 18,
        children: [
          Statement(visual: question.visual),
          SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                for (var i = 0; i < (circles > 8 ? 8 : circles); i++)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _beats ? color : Colors.white,
                      border: Border.all(color: color, width: 3),
                    ),
                  ),
              ],
            ),
          ),
          Visibility(
            visible: _demo,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              context.texts.listenFirst,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
      answers: Semantics(
        button: true,
        label: context.texts.drum,
        child: GestureDetector(
          onTapDown: (_) {
            setState(() => _down = true);
            _hit();
          },
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          child: AnimatedScale(
            scale: _down ? .96 : 1,
            duration: const Duration(milliseconds: 60),
            child: Container(
              height: 170,
              decoration: BoxDecoration(
                color: AppColors.sand,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(color: Color(0xFFD9B766), offset: Offset(0, 5)),
                ],
              ),
              child: Center(child: VisualView.image('tambour', 120)),
            ),
          ),
        ),
      ),
    );
  }
}
