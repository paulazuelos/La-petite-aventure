import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/family/companion.dart';
import '../../state/session/sound_state.dart';
import '../shared/companion_view.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Bouton rond jaune qui lit ou relit un texte. Quand le son est coupé, il le
/// remet d'abord.
class SpeakButton extends StatelessWidget {
  const SpeakButton({super.key, required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    final sound = context.watch<SoundState>();
    return IconButton.filled(
      tooltip: sound.muted ? context.texts.mutedAction : context.texts.listen,
      onPressed: () async {
        if (sound.muted) await sound.raiseVolume();
        await sound.speak(line);
      },
      style: IconButton.styleFrom(
        backgroundColor: AppColors.star,
        foregroundColor: AppColors.ink,
        fixedSize: const Size.square(TouchSize.standard),
      ),
      icon: Icon(
        sound.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
        size: 28,
      ),
    );
  }
}

/// Le compagnon et ce qu'il dit.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.companion,
    required this.text,
    required this.line,
    this.mood = CompanionMood.welcome,
    this.background = Colors.white,
  });

  final Companion companion;
  final CompanionMood mood;

  /// Texte affiché ; [line] est ce que lit le bouton.
  final String text;
  final String line;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      spacing: 10,
      children: [
        CompanionView(companion: companion, mood: mood, width: 68),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              frenchSpaces(text),
              style: Theme.of(context).textTheme.titleMedium!
                  .copyWith(fontSize: 19, height: 1.2),
            ),
          ),
        ),
        SpeakButton(line: line),
      ],
    ),
  );
}
