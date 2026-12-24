import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/family/family_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'pin_pad.dart';

/// Demande le code parent pour une seule action, sans ouvrir l'espace parents.
Future<bool> askPin(BuildContext context) async {
  final family = context.read<FamilyState>();
  final accepted = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => PageFrame(
        title: context.texts.parentArea,
        background: AppColors.paleSea,
        onBack: () => Navigator.pop(context, false),
        child: PinPad(
          title: context.texts.pinEnter,
          onCompleted: (pin) async {
            final right = await family.checkPin(pin);
            if (!context.mounted) return null;
            if (right) {
              Navigator.pop(context, true);
              return null;
            }
            return pinError(context, family);
          },
        ),
      ),
    ),
  );
  return accepted ?? false;
}

String pinError(BuildContext context, FamilyState family) => family.pinBlocked
    ? context.texts.pinBlocked(FamilyState.blockDuration.inSeconds)
    : context.texts.pinWrong;
