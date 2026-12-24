import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/review/report_repository.dart';
import '../../domain/content/game_node.dart';
import '../../domain/family/companion.dart';
import '../../domain/games/exercise_controller.dart';
import '../../domain/games/question.dart';
import '../../domain/games/visual.dart';
import '../../domain/review/report.dart';
import '../../state/family/settings_state.dart';
import '../../state/session/adventure_state.dart';
import '../../state/session/sound_state.dart';
import '../games/game_host.dart';
import '../games/game_view.dart';
import '../shared/game_button.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'help_sheet.dart';
import 'speech_bubble.dart';

/// Exercice (ECR-07) : une série de questions à un palier.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({
    super.key,
    required this.node,
    this.level,
    this.seed,
    required this.onClose,
    required this.onFinished,
  });

  final GameNode node;

  /// Palier choisi ; à défaut, celui de l'enfant.
  final int? level;

  /// Graine d'une série à rejouer.
  final int? seed;
  final VoidCallback onClose;
  final VoidCallback onFinished;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

/// Consigne d'une question.
String instructionOf(GameNode node, int level, Question question) =>
    question.instruction ??
    node.levels[level - 1].params['consigne'] as String? ??
    node.instruction;

/// Ce que dit le compagnon : la consigne, puis l'énoncé. Pour un enfant qui ne
/// lit pas, les choix écrits en toutes lettres sont dits aussi.
String speechFor(
  Question question, {
  String instruction = '',
  bool readChoices = false,
}) => [
  instruction,
  question.say,
  if (readChoices && question is ChoiceQuestion)
    if (question.choices.every(
      (c) =>
          c is TextVisual &&
          RegExp(r'^\p{Ll}{2,}', unicode: true).hasMatch(c.text),
    ))
      question.choices.map((c) => c.label).join('<pause:350>'),
].where((part) => part.isNotEmpty).join('<pause:300>');

class _ExerciseScreenState extends State<ExerciseScreen> {
  late final AdventureState _adventure = context.read<AdventureState>();
  late final SoundState _sound = context.read<SoundState>();

  ActivePlay? _play;
  String? _feedback;
  CompanionMood _mood = CompanionMood.welcome;
  Timer? _feedbackTimer;
  Timer? _advance;
  bool _finishing = false;

  ExerciseController get _controller => _play!.controller;
  bool get _young => widget.node.grade.isKindergarten;
  String get _instruction =>
      instructionOf(widget.node, _play!.level, _controller.current);

  @override
  void initState() {
    super.initState();
    // L'état prévient ses écrans : on attend la fin de la construction.
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final play = await _adventure.start(
      widget.node,
      level: widget.level,
      seed: widget.seed,
    );
    if (!mounted) return;
    setState(() => _play = play);
    _announce(withInstruction: true);
  }

  void _announce({required bool withInstruction}) {
    if (!context.read<SettingsState>()[.readAloud]) return;
    unawaited(_sound.speak(_line(withInstruction: withInstruction)));
  }

  String _line({bool withInstruction = true}) => speechFor(
    _controller.current,
    instruction: withInstruction ? _instruction : '',
    readChoices: _young,
  );

  void _say(String text, CompanionMood mood, Duration shown) {
    _feedbackTimer?.cancel();
    setState(() {
      _feedback = text;
      _mood = mood;
    });
    _feedbackTimer = Timer(shown, () {
      if (!mounted) return;
      setState(() {
        _feedback = null;
        _mood = CompanionMood.welcome;
      });
    });
  }

  void _answer({required bool correct, required String given}) {
    if (_controller.solved) return;
    final texts = context.texts;
    final outcome = _controller.answer(correct: correct, given: given);
    final turn = _controller.results.length + _controller.errors;
    switch (outcome) {
      case Outcome.right:
        final first = _controller.results.last.firstTry;
        _sound.play(.right);
        // Après une erreur, la bonne réponse reste écrite un peu plus
        // longtemps.
        _say(
          first
              ? texts.feedbackRight('${turn % 5}')
              : '${texts.feedbackLate}\n${_controller.current.solution}',
          CompanionMood.joy,
          const Duration(seconds: 6),
        );
        unawaited(_sound.stop());
        unawaited(_adventure.recordAnswer(_play!));
        _advance = Timer(Duration(milliseconds: first ? 1100 : 2400), _next);
      case Outcome.retry:
        final text = texts.feedbackRetry('${turn % 3}');
        _sound.play(.retry);
        _say(text, CompanionMood.encouragement, const Duration(seconds: 4));
        unawaited(_sound.speak(text));
      case Outcome.showAnswer:
        _sound.play(.retry);
        _say(
          widget.node.tip,
          CompanionMood.encouragement,
          const Duration(seconds: 9),
        );
        _play!.helpOpened = true;
        unawaited(_sound.speak(widget.node.tip));
    }
  }

  Future<void> _next() async {
    if (!mounted || _finishing) return;
    if (_controller.finished) {
      _finishing = true;
      await _adventure.finish(_play!);
      if (mounted) widget.onFinished();
      return;
    }
    final before = _instruction;
    _feedbackTimer?.cancel();
    setState(() {
      _controller.next();
      _feedback = null;
      _mood = CompanionMood.welcome;
    });
    _announce(withInstruction: _instruction != before);
  }

  Future<void> _help() async {
    _play!.helpOpened = true;
    await showHelpSheet(context, widget.node);
  }

  Future<void> _close() async {
    final texts = context.texts;
    unawaited(_sound.stop());
    if (_controller.results.isEmpty && _controller.errors == 0) {
      return widget.onClose();
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.stopTitle),
        content: Text(texts.stopText),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              GameButton(
                label: texts.stopKeep,
                onPressed: () => Navigator.pop(context, false),
              ),
              GameButton.white(
                label: texts.stopLeave,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) widget.onClose();
  }

  Future<void> _report() async {
    final play = _play!;
    final question = _controller.current;
    final report = await showDialog<(ReportKind, String)>(
      context: context,
      builder: (_) => const _ReportDialog(),
    );
    if (report == null || !mounted) return;
    await context.read<ReportRepository>().add(
      Report(
        createdAt: DateTime.now(),
        node: play.node.code,
        level: play.level,
        seed: play.seed,
        position: _controller.index,
        question: AdventureState.questionLabel(play.node, question),
        kind: report.$1,
        comment: report.$2,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.texts.reportSaved)));
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _advance?.cancel();
    unawaited(_sound.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final play = _play;
    if (play == null) return const Scaffold(body: SizedBox.expand());
    final settings = context.watch<SettingsState>();
    final question = _controller.current;
    final companion = _adventure.child?.companion ?? Companion.hulotte;
    final chrono = widget.node.levels[play.level - 1].params['chrono'] as int?;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  spacing: 10,
                  children: [
                    _Header(
                      done: _controller.results.length,
                      total: _controller.questions.length,
                      onClose: _close,
                      onHelp: _help,
                      onReport: settings[.review] ? _report : null,
                    ),
                    if (chrono != null) _SandTimer(seconds: chrono),
                    SpeechBubble(
                      companion: companion,
                      mood: _mood,
                      text: _feedback ?? _instruction,
                      line: _line(),
                    ),
                    Expanded(
                      child: GameView(
                        key: ValueKey(_controller.index),
                        question,
                        GameHost(
                          submit: _answer,
                          speak: _sound.speak,
                          effect: _sound.play,
                          errors: _controller.errors,
                          solved: _controller.solved,
                          kindergarten: _young,
                          readAloud: _young,
                          color: AppColors.archipelago(widget.node.archipelago),
                          animate:
                              settings[.animations] &&
                              !MediaQuery.disableAnimationsOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.done,
    required this.total,
    required this.onClose,
    required this.onHelp,
    required this.onReport,
  });

  final int done;
  final int total;
  final VoidCallback onClose;
  final VoidCallback onHelp;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      SquareButton(
        icon: Icons.close_rounded,
        label: context.texts.close,
        onPressed: onClose,
      ),
      Expanded(
        child: Semantics(
          label: context.texts.progressLabel(
            done < total ? done + 1 : total,
            total,
          ),
          child: Row(
            spacing: total > 8 ? 3 : 6,
            children: [
              for (var i = 0; i < total; i++)
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: i < done
                          ? GameColors.right
                          : i == done
                          ? GameColors.chosen
                          : Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      if (onReport != null)
        SquareButton(
          icon: Icons.flag_rounded,
          label: context.texts.report,
          onPressed: onReport!,
        ),
      SquareButton(
        icon: Icons.lightbulb_rounded,
        label: context.texts.help,
        color: const Color(0xFFA9500F),
        onPressed: onHelp,
      ),
    ],
  );
}

/// Bouton carré blanc de l'en-tête.
class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: label,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: color,
      fixedSize: const Size.square(56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    icon: Icon(icon, size: 28),
  );
}

/// Sablier : le temps file, mais rien n'est perdu quand il est écoulé.
class _SandTimer extends StatelessWidget {
  const _SandTimer({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      const Icon(Icons.hourglass_bottom_rounded, size: 22),
      Expanded(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: 0),
          duration: Duration(seconds: seconds),
          builder: (_, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 8,
            color: AppColors.star,
            backgroundColor: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    ],
  );
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _comment = TextEditingController();
  ReportKind _kind = ReportKind.mistake;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.texts.reportTitle),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final kind in ReportKind.values)
                ChoiceChip(
                  label: Text(context.texts.reportKind(kind.name)),
                  selected: kind == _kind,
                  onSelected: (_) => setState(() => _kind = kind),
                ),
            ],
          ),
          TextField(
            controller: _comment,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: context.texts.reportComment,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.texts.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, (_kind, _comment.text.trim())),
        child: Text(context.texts.reportSend),
      ),
    ],
  );
}
