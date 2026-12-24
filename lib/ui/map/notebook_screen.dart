import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/archipelago.dart';
import '../../state/session/adventure_state.dart';
import '../session/speech_bubble.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../shared/typography.dart';
import '../theme/app_colors.dart';

/// Carnet (ECR-16) : les règles et les astuces déjà vues.
class NotebookScreen extends StatefulWidget {
  const NotebookScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  /// `null` : tout ; vrai : français ; faux : mathématiques.
  bool? _french;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final adventure = context.watch<AdventureState>();
    final seen = [
      for (final node in adventure.catalogue.nodes)
        if (adventure.progressOf(node).explainedAt != null) node,
    ];
    final shown = seen
        .where(
          (node) =>
              _french == null ||
              (node.archipelago.index <= Archipelago.language.index) == _french,
        )
        .toList();
    return PageFrame(
      title: texts.notebookTitle,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              for (final (label, value) in [
                (texts.notebookAll, null),
                (texts.notebookFrench, true),
                (texts.notebookMaths, false),
              ])
                Expanded(child: _filter(label, value)),
            ],
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(
                    child: Text(
                      seen.isEmpty
                          ? texts.notebookEmpty
                          : texts.notebookNothing,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  )
                : ListView.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final node = shown[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          spacing: 12,
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.archipelago(
                                node.archipelago,
                              ),
                              child: const Icon(
                                Icons.lightbulb_rounded,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3,
                                children: [
                                  Text(
                                    node.notion,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(frenchSpaces(node.rule)),
                                  Text(
                                    frenchSpaces(node.tip),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            SpeakButton(
                              line: '${node.rule}<pause:400>${node.tip}',
                              size: 48,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filter(String label, bool? value) {
    final chosen = _french == value;
    return Semantics(
      selected: chosen,
      child: FilledButton(
        onPressed: () => setState(() => _french = value),
        style: FilledButton.styleFrom(
          backgroundColor: chosen ? AppColors.ink : Colors.white,
          foregroundColor: chosen ? Colors.white : AppColors.ink,
          minimumSize: const Size(56, 56),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: Theme.of(context).textTheme.titleMedium,
        ),
        child: Text(label),
      ),
    );
  }
}
