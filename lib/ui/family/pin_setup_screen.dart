import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/family/family_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'pin_pad.dart';

/// Choix du code parent, tapé deux fois. Une fois le code enregistré, c'est la
/// navigation qui quitte cet écran.
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key, required this.onBack, this.onDefined});

  final VoidCallback onBack;

  /// Remplace l'enregistrement habituel quand un code existe déjà.
  final Future<void> Function(String pin)? onDefined;

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String? _firstEntry;

  Future<String?> _onCompleted(String pin) async {
    if (_firstEntry == null) {
      setState(() => _firstEntry = pin);
      return null;
    }
    if (_firstEntry != pin) {
      setState(() => _firstEntry = null);
      return context.texts.pinMismatch;
    }
    await (widget.onDefined ?? context.read<FamilyState>().definePin)(pin);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return PageFrame(
      title: texts.pinCreateTitle,
      onBack: widget.onBack,
      background: AppColors.paleSea,
      child: PinPad(
        title: _firstEntry == null
            ? texts.pinCreateFirst
            : texts.pinCreateSecond,
        help: texts.pinCreateHelp,
        onCompleted: _onCompleted,
      ),
    );
  }
}
