import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/family/family_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'pin_pad.dart';

/// Affiche [child] seulement si l'espace parents est déverrouillé, et le pavé
/// de saisie du code sinon (ECR-11).
class ParentGate extends StatelessWidget {
  const ParentGate({super.key, required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final family = context.watch<FamilyState>();
    if (family.parentUnlocked) return child;
    final texts = context.texts;
    return PageFrame(
      title: texts.parentArea,
      onBack: onBack,
      background: AppColors.paleSea,
      child: PinPad(
        title: texts.pinEnter,
        onCompleted: (pin) async =>
            await family.unlock(pin) ? null : texts.pinWrong,
      ),
    );
  }
}
