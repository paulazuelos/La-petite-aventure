import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/family/child.dart';
import '../../domain/family/grade.dart';
import '../../state/family/family_state.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'parent_parts.dart';

/// Ajouter ou modifier un enfant (ECR-02).
class ChildScreen extends StatefulWidget {
  const ChildScreen({super.key, this.child, required this.onBack});

  /// `null` pour un nouvel enfant.
  final Child? child;
  final VoidCallback onBack;

  @override
  State<ChildScreen> createState() => _ChildScreenState();
}

class _ChildScreenState extends State<ChildScreen> {
  static const _limits = [10, 15, 20, 30, 45, 60];

  late final _name = TextEditingController(text: widget.child?.name);
  late Grade? _grade = widget.child?.grade;
  late int? _minutes = widget.child?.dailyMinutes;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _complete => _name.text.trim().isNotEmpty && _grade != null;
  int get _limit => _minutes ?? _grade?.suggestedDailyMinutes ?? 15;

  Future<void> _save() async {
    final family = context.read<FamilyState>();
    final texts = context.texts;
    final name = _name.text.trim();
    FocusScope.of(context).unfocus();
    await family.saveChild(
      widget.child?.copyWith(name: name, grade: _grade, dailyMinutes: _limit) ??
          Child(name: name, grade: _grade!, dailyMinutes: _limit),
    );
    if (!mounted) return;
    if (widget.child != null) return widget.onBack();
    // Le formulaire se vide : un frère ou une sœur s'ajoute dans la foulée.
    showNotice(context, texts.childAdded(name));
    setState(() {
      _name.clear();
      _grade = null;
      _minutes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final name = _name.text.trim();
    final grade = _grade;
    return PageFrame(
      title: widget.child == null
          ? texts.screenNewChild
          : texts.childEdit(widget.child!.name),
      onBack: widget.onBack,
      background: AppColors.paleSea,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: ListView(
              children: [
                ParentCard(
                  title: texts.childName,
                  children: [
                    TextField(
                      controller: _name,
                      maxLength: 20,
                      textCapitalization: TextCapitalization.words,
                      autocorrect: false,
                      style: Theme.of(context).textTheme.titleMedium,
                      decoration: const InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
                ParentCard(
                  title: texts.childGrade,
                  children: [
                    ChoicePills(
                      values: Grade.values,
                      selected: grade,
                      label: (value) => value.code,
                      onSelected: (value) => setState(() => _grade = value),
                    ),
                    if (widget.child != null)
                      Text(
                        texts.childGradeKept,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
                ParentCard(
                  title: texts.childMinutes,
                  children: [
                    ChoicePills(
                      values: _limits,
                      perRow: 3,
                      selected: grade == null && _minutes == null
                          ? null
                          : _limit,
                      label: texts.childMinutesValue,
                      onSelected: (value) => setState(() => _minutes = value),
                    ),
                    if (grade != null)
                      Text(
                        texts.childMinutesHint(
                          grade.suggestedDailyMinutes,
                          grade.code,
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (grade?.isKindergarten ?? false)
                      Text(texts.childYoungHint),
                  ],
                ),
              ],
            ),
          ),
          GameButton(
            label: widget.child != null
                ? texts.childSave
                : name.isEmpty
                ? texts.childAddEmpty
                : texts.childAdd(name),
            onPressed: _complete ? _save : null,
          ),
        ],
      ),
    );
  }
}
