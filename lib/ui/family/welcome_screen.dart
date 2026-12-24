import 'package:material_ui/material_ui.dart';

import '../../domain/family/companion.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import 'settings_screen.dart' show restoreBackup;

/// Première ouverture (ECR-01).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onCreatePin,
    required this.onRestored,
  });

  final VoidCallback onCreatePin;

  /// Une sauvegarde vient d'être restaurée : tout est à relire.
  final Future<void> Function() onRestored;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final textTheme = Theme.of(context).textTheme;
    return PageFrame(
      child: FillingColumn(
        children: [
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              texts.welcomeTitle,
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium,
            ),
          ),
          Text(texts.welcomeSubtitle, textAlign: TextAlign.center),
          const Spacer(),
          const Center(
            child: SizedBox(
              width: 320,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 10,
                children: [
                  CompanionView(companion: Companion.coco, width: 150),
                  CompanionView(companion: Companion.hulotte, width: 150),
                  CompanionView(companion: Companion.filou, width: 150),
                  CompanionView(companion: Companion.nino, width: 150),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(texts.welcomePin, textAlign: TextAlign.center),
          GameButton(label: texts.welcomeCreatePin, onPressed: onCreatePin),
          TextButton(
            onPressed: () => restoreBackup(context, onRestored),
            style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
            child: Text(texts.welcomeRestore),
          ),
        ],
      ),
    );
  }
}
