import 'package:material_ui/material_ui.dart';

import '../../domain/family/companion.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';

/// Première ouverture (ECR-01). La restauration d'une sauvegarde s'ajoutera
/// avec le LOT-07.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onCreatePin});

  final VoidCallback onCreatePin;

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
        ],
      ),
    );
  }
}
