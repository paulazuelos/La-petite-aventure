import 'package:material_ui/material_ui.dart';

import '../../domain/family/companion.dart';
import 'companion_view.dart';
import 'game_button.dart';
import 'page_frame.dart';
import 'texts.dart';

/// Écran provisoire : tient la place d'un écran de la spécification jusqu'au
/// lot qui le réalise, pour que la navigation soit déjà complète.
class PendingScreen extends StatelessWidget {
  const PendingScreen({
    super.key,
    required this.title,
    this.onBack,
    this.background,
    this.links = const {},
  });

  final String title;
  final VoidCallback? onBack;
  final Color? background;

  /// Écrans accessibles depuis celui-ci.
  final Map<String, VoidCallback> links;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: title,
    onBack: onBack,
    background: background,
    child: FillingColumn(
      children: [
        const Spacer(),
        const Center(
          child: CompanionView(
            companion: Companion.hulotte,
            mood: CompanionMood.encouragement,
            width: 200,
          ),
        ),
        Text(
          context.texts.pendingMessage,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Spacer(),
        for (final MapEntry(key: label, value: open) in links.entries)
          GameButton.white(label: label, onPressed: open),
      ],
    ),
  );
}
