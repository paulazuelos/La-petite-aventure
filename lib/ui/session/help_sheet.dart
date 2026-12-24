import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/game_node.dart';
import '../../state/session/sound_state.dart';
import '../shared/game_button.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';
import 'speech_bubble.dart';

/// L'ampoule : la règle et l'astuce, sans pénalité.
Future<void> showHelpSheet(BuildContext context, GameNode node) {
  final sound = context.read<SoundState>();
  unawaited(sound.speak('${node.rule}<pause:400>${node.tip}'));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            RuleCard(title: context.texts.rule, text: node.rule),
            RuleCard(
              title: context.texts.tip,
              text: node.tip,
              icon: Icons.lightbulb_rounded,
              color: AppColors.sand,
            ),
            GameButton(
              label: context.texts.stopKeep,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  ).whenComplete(sound.stop);
}

/// Une règle ou une astuce, avec le bouton pour l'écouter.
class RuleCard extends StatelessWidget {
  const RuleCard({
    super.key,
    required this.title,
    required this.text,
    this.icon = Icons.menu_book_rounded,
    this.color = const Color(0xFFEDF3FA),
    this.spokenOnly = false,
  });

  final String title;
  final String text;
  final IconData icon;
  final Color color;

  /// En maternelle, l'enfant écoute : le texte n'est pas affiché.
  final bool spokenOnly;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Row(
                spacing: 8,
                children: [
                  Icon(icon, size: 22, color: const Color(0xFFA9500F)),
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              if (!spokenOnly)
                Text(
                  frenchSpaces(text),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
            ],
          ),
        ),
        SpeakButton(line: text),
      ],
    ),
  );
}
