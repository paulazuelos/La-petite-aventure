import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/family/child.dart';
import '../../domain/family/companion.dart';
import '../../state/session/sound_state.dart';
import '../session/speech_bubble.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';

/// Choix du compagnon (ECR-04) : chacun se présente à voix haute.
class CompanionScreen extends StatefulWidget {
  const CompanionScreen({
    super.key,
    required this.child,
    required this.onBack,
    required this.onChosen,
  });

  final Child child;
  final VoidCallback onBack;
  final ValueChanged<Companion> onChosen;

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  late Companion? _chosen = widget.child.companion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(
        context.read<SoundState>().speak(context.texts.companionTitle),
      ),
    );
  }

  void _choose(Companion companion) {
    setState(() => _chosen = companion);
    unawaited(
      context.read<SoundState>().speak(
        context.texts.companionIntro(companion.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final chosen = _chosen;
    return PageFrame(
      title: texts.companionTitle,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              spacing: 12,
              children: [
                for (final row in const [
                  [Companion.coco, Companion.hulotte],
                  [Companion.filou, Companion.nino],
                ])
                  Expanded(
                    child: Row(
                      spacing: 12,
                      children: [
                        for (final companion in row)
                          Expanded(child: _card(companion)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (chosen != null)
            SpeechBubble(
              companion: chosen,
              text: '« ${texts.companionIntro(chosen.name)} »',
              line: texts.companionIntro(chosen.name),
            ),
          GameButton(
            label: chosen == null
                ? texts.companionTitle
                : texts.companionChoose(texts.companionName(chosen.name)),
            onPressed: chosen == null ? null : () => widget.onChosen(chosen),
          ),
        ],
      ),
    );
  }

  Widget _card(Companion companion) {
    final selected = companion == _chosen;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(
            color: selected ? AppColors.action : Colors.transparent,
            width: 5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _choose(companion),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: FittedBox(
                    child: CompanionView(
                      companion: companion,
                      mood: selected
                          ? CompanionMood.joy
                          : CompanionMood.welcome,
                      width: 150,
                    ),
                  ),
                ),
                Text(
                  context.texts.companionName(companion.name),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
