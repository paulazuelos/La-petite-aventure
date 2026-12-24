import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Carte blanche de l'espace parents.
class ParentCard extends StatelessWidget {
  const ParentCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (title case final title?)
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// Ligne à toucher, avec une valeur à droite.
class ParentRow extends StatelessWidget {
  const ParentRow({
    super.key,
    required this.label,
    this.value = '',
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: Text(label)),
          if (value.isNotEmpty)
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (onTap != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.softGrey),
        ],
      ),
    ),
  );
}

/// Choix exclusif parmi quelques valeurs.
class ChoicePills<T> extends StatelessWidget {
  const ChoicePills({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.perRow = 4,
  });

  final List<T> values;
  final T? selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;
  final int perRow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth - 8 * (perRow - 1)) / perRow;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            Semantics(
              selected: value == selected,
              child: SizedBox(
                width: width,
                child: OutlinedButton(
                  onPressed: () => onSelected(value),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: value == selected
                        ? AppColors.ink
                        : Colors.white,
                    foregroundColor: value == selected
                        ? Colors.white
                        : AppColors.ink,
                    side: const BorderSide(color: Color(0xFFA9BBD0), width: 2),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(label(value)),
                ),
              ),
            ),
        ],
      );
    },
  );
}

void showNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

/// Demande une confirmation avant une action qui efface des données.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  required String cancel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
