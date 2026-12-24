import 'package:material_ui/material_ui.dart';

import '../shared/texts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'game_parts.dart';

/// Pavé de chiffres. La virgule n'apparaît que si elle sert.
class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.onKey,
    required this.onErase,
    this.decimal = false,
    this.enabled = true,
  });

  final ValueChanged<String> onKey;
  final VoidCallback? onErase;
  final bool decimal;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    Widget key(String value) => Expanded(
      child: GameTile(
        minHeight: 58,
        padding: EdgeInsets.zero,
        onTap: enabled ? () => onKey(value) : null,
        child: Text(
          value,
          style: readingStyle.copyWith(
            fontSize: 28,
            height: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    final erase = Expanded(
      child: GameTile(
        minHeight: 58,
        padding: EdgeInsets.zero,
        onTap: enabled ? onErase : null,
        semanticLabel: context.texts.erase,
        child: const Icon(
          Icons.backspace_outlined,
          size: 26,
          color: AppColors.ink,
        ),
      ),
    );
    return Column(
      spacing: 4,
      children: [
        Row(spacing: 8, children: [key('7'), key('8'), key('9'), erase]),
        Row(spacing: 8, children: [key('4'), key('5'), key('6'), key('0')]),
        Row(
          spacing: 8,
          children: [
            key('1'),
            key('2'),
            key('3'),
            if (decimal) key(',') else const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }
}
