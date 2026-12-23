import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/session/sound_state.dart';
import '../theme/app_colors.dart';
import 'game_button.dart';
import 'texts.dart';

/// Prévient que le volume multimédia est à zéro, et propose de le remonter.
class MutedWarning extends StatelessWidget {
  const MutedWarning({super.key});

  @override
  Widget build(BuildContext context) {
    final sound = context.watch<SoundState>();
    if (!sound.muted) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sand,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                const Icon(Icons.volume_off_rounded, size: 28),
                Flexible(
                  child: Text(
                    context.texts.mutedTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            GameButton(
              label: context.texts.mutedAction,
              onPressed: sound.raiseVolume,
            ),
          ],
        ),
      ),
    );
  }
}
