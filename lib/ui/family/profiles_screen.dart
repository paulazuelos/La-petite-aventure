import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/family/child.dart';
import '../../domain/family/companion.dart';
import '../../state/family/family_state.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/muted_warning.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';

/// « Qui joue ? » (ECR-03) : un portrait par enfant et l'accès des parents.
class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({
    super.key,
    required this.onChild,
    required this.onParents,
  });

  final ValueChanged<Child> onChild;
  final VoidCallback onParents;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final children = context.watch<FamilyState>().children;
    return PageFrame(
      child: FillingColumn(
        children: [
          Semantics(
            header: true,
            child: Text(
              texts.profilesTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          const MutedWarning(),
          if (children.isEmpty) ...[
            const Spacer(),
            const Center(
              child: CompanionView(companion: Companion.hulotte, width: 200),
            ),
            Text(texts.profilesEmpty, textAlign: TextAlign.center),
          ],
          for (final child in children)
            _ChildCard(child: child, onTap: () => onChild(child)),
          const Spacer(),
          GameButton.white(label: texts.parentArea, onPressed: onParents),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child, required this.onTap});

  final Child child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            spacing: 16,
            children: [
              CompanionView(
                companion: child.companion ?? Companion.hulotte,
                width: 130,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(child.name, style: textTheme.headlineSmall),
                    Text(
                      context.texts.profileDetails(
                        child.grade.code,
                        child.dailyMinutes,
                      ),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
