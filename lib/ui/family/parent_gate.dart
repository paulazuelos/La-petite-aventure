import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/family/family_state.dart';
import '../../state/family/parent_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'pin_dialog.dart';
import 'pin_pad.dart';
import 'pin_setup_screen.dart';

/// Affiche [child] seulement si l'espace parents est déverrouillé, et le pavé
/// de saisie du code sinon (ECR-11).
class ParentGate extends StatefulWidget {
  const ParentGate({super.key, required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate> {
  /// Le propriétaire du téléphone est reconnu : il choisit un nouveau code.
  bool _resetting = false;

  Future<void> _forgotten() async {
    final texts = context.texts;
    final family = context.read<FamilyState>();
    final parent = context.read<ParentState>();
    final confirmed = await family.withoutLock(
      () => parent.confirmOwner(texts.pinForgottenConfirm),
    );
    if (!mounted) return;
    if (confirmed ?? false) {
      setState(() => _resetting = true);
    } else if (confirmed == null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(texts.pinForgotten),
          content: Text(texts.pinForgottenImpossible),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(texts.close),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watch<FamilyState>();
    if (family.parentUnlocked) return widget.child;
    final texts = context.texts;
    if (_resetting) {
      return PinSetupScreen(
        onBack: () => setState(() => _resetting = false),
        onDefined: family.resetPin,
      );
    }
    return PageFrame(
      title: texts.parentArea,
      onBack: widget.onBack,
      background: AppColors.paleSea,
      child: Column(
        children: [
          Expanded(
            child: PinPad(
              title: texts.pinEnter,
              onCompleted: (pin) async {
                if (await family.unlock(pin)) return null;
                return context.mounted ? pinError(context, family) : null;
              },
            ),
          ),
          TextButton(
            onPressed: _forgotten,
            style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
            child: Text(texts.pinForgotten),
          ),
        ],
      ),
    );
  }
}
