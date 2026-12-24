import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/game_node.dart';
import '../../domain/family/companion.dart';
import '../../domain/games/question.dart';
import '../../domain/games/series.dart';
import '../../domain/games/visual.dart';
import '../../state/family/settings_state.dart';
import '../../state/session/adventure_state.dart';
import '../../state/session/sound_state.dart';
import '../games/game_host.dart';
import '../games/game_parts.dart';
import '../games/game_view.dart';
import '../games/visual_view.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'exercise_screen.dart';
import 'help_sheet.dart';
import 'speech_bubble.dart';

/// Explication (ECR-15) : la règle, un exemple, une question à deux, l'astuce.
/// « Je joue » est toujours visible.
class ExplanationScreen extends StatefulWidget {
  const ExplanationScreen({
    super.key,
    required this.node,
    required this.onClose,
    required this.onPlay,
  });

  final GameNode node;
  final VoidCallback onClose;
  final VoidCallback onPlay;

  @override
  State<ExplanationScreen> createState() => _ExplanationScreenState();
}

class _ExplanationScreenState extends State<ExplanationScreen> {
  /// Toujours le même exemple pour un nœud.
  static const _exampleSeed = 7;

  late final AdventureState _adventure = context.read<AdventureState>();
  late final SoundState _sound = context.read<SoundState>();
  late final List<Question> _questions = drawSeries(
    widget.node,
    1,
    seed: _exampleSeed,
    lexicon: _adventure.catalogue.lexicon,
    childName: _adventure.child!.name,
    length: 2,
  );

  /// La question se fait à deux : la bonne réponse brille.
  bool _together = false;
  bool _solved = false;

  Question get _example => _questions.first;
  Question get _guided => _questions.last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_adventure.markExplained(widget.node));
      if (context.read<SettingsState>()[.readAloud]) {
        unawaited(
          _sound.speak('${widget.node.rule}<pause:500>${widget.node.tip}'),
        );
      }
    });
  }

  void _tryTogether() {
    setState(() => _together = true);
    unawaited(
      _sound.speak(
        speechFor(
          _guided,
          instruction: instructionOf(widget.node, 1, _guided),
          readChoices: widget.node.grade.isKindergarten,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final node = widget.node;
    final companion = _adventure.child?.companion ?? Companion.hulotte;
    return PageFrame(
      title: _together ? texts.explanationTogetherTitle : node.notion,
      onBack: widget.onClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: _together
                ? Column(
                    spacing: 10,
                    children: [
                      SpeechBubble(
                        companion: companion,
                        mood: _solved
                            ? CompanionMood.joy
                            : CompanionMood.welcome,
                        text: _solved
                            ? texts.feedbackRight('0')
                            : instructionOf(node, 1, _guided),
                        line: speechFor(
                          _guided,
                          instruction: instructionOf(node, 1, _guided),
                          readChoices: node.grade.isKindergarten,
                        ),
                      ),
                      Expanded(
                        child: GameView(
                          _guided,
                          GameHost(
                            submit: ({required correct, required given}) {
                              if (!correct) return;
                              _sound.play(.right);
                              setState(() => _solved = true);
                            },
                            speak: _sound.speak,
                            effect: _sound.play,
                            errors: 2,
                            solved: _solved,
                            kindergarten: node.grade.isKindergarten,
                            readAloud: node.grade.isKindergarten,
                            color: AppColors.archipelago(node.archipelago),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView(
                    children: [
                      Center(
                        child: CompanionView(companion: companion, width: 130),
                      ),
                      const SizedBox(height: 8),
                      RuleCard(
                        title: texts.rule,
                        text: node.rule,
                        spokenOnly: node.grade.isKindergarten,
                      ),
                      const SizedBox(height: 12),
                      _ExampleCard(node: node, question: _example),
                      const SizedBox(height: 12),
                      RuleCard(
                        title: texts.tip,
                        text: node.tip,
                        icon: Icons.lightbulb_rounded,
                        color: AppColors.sand,
                        spokenOnly: node.grade.isKindergarten,
                      ),
                    ],
                  ),
          ),
          if (!_together)
            GameButton.white(
              label: texts.explanationTogether,
              onPressed: _tryTogether,
            ),
          GameButton(label: texts.explanationPlay, onPressed: widget.onPlay),
        ],
      ),
    );
  }
}

/// Une vraie question du nœud, avec sa réponse.
class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.node, required this.question});

  final GameNode node;
  final Question question;

  @override
  Widget build(BuildContext context) {
    final q = question;
    // Le mot à écouter ou à lire tient lieu d'énoncé quand il n'y en a pas.
    final visual = q is CountQuestion ? q.objects : q.visual;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        spacing: 12,
        children: [
          Text(
            context.texts.example,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            instructionOf(node, 1, q),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Statement(
            passage: q is TextQuestion ? q.words.join(' ') : q.passage,
            text: q.text,
            visual: visual,
            maxVisualHeight: 130,
          ),
          // Une réponse dessinée se comprend sans savoir lire.
          if (q case ChoiceQuestion(:final choices, :final answers))
            for (final answer in answers)
              if (choices[answer] is ImageVisual)
                SizedBox(height: 84, child: VisualView(choices[answer])),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Icon(Icons.check_circle_rounded, color: GameColors.right),
              Flexible(
                child: Text(
                  q.solution,
                  style: Theme.of(context).textTheme.titleLarge!
                      .copyWith(color: GameColors.right),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
