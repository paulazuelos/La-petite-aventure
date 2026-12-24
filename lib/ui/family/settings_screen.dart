import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/backup/backup_repository.dart';
import '../../domain/family/child.dart';
import '../../state/family/family_state.dart';
import '../../state/family/parent_state.dart';
import '../../state/family/settings_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'parent_parts.dart';
import 'pin_setup_screen.dart';

/// Réglages (ECR-14).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.onNewChild,
    required this.onEditChild,
    required this.onRestored,
  });

  final VoidCallback onBack;
  final VoidCallback onNewChild;
  final ValueChanged<Child> onEditChild;

  /// Une sauvegarde a remplacé la famille : tout est à relire.
  final Future<void> Function() onRestored;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final family = context.watch<FamilyState>();
    final parent = context.watch<ParentState>();
    final settings = context.watch<SettingsState>();
    Widget toggle(FamilySetting setting) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        texts.settingName(setting.name),
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      value: settings[setting],
      onChanged: (value) => settings.set(setting, value: value),
    );
    return PageFrame(
      title: texts.screenSettings,
      onBack: onBack,
      background: AppColors.paleSea,
      child: ListView(
        children: [
          ParentCard(
            title: texts.settingsChildren,
            children: [
              for (final child in family.children) ...[
                ParentRow(
                  label: child.name,
                  value: texts.profileDetails(
                    child.grade.code,
                    child.dailyMinutes,
                  ),
                  onTap: () => onEditChild(child),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => _games(context, child),
                        child: Text(texts.settingsGames),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () => _delete(context, child),
                        child: Text(texts.delete),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1),
              ],
              ParentRow(label: texts.screenNewChild, onTap: onNewChild),
            ],
          ),
          ParentCard(
            title: texts.settingsFamily,
            children: [
              for (final setting in FamilySetting.values)
                if (setting != FamilySetting.review) toggle(setting),
            ],
          ),
          ParentCard(
            title: texts.settingsReview,
            children: [
              toggle(FamilySetting.review),
              Text(
                texts.settingsReviewHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              ParentRow(
                label: texts.settingsReports(parent.reports.length),
                onTap: parent.reports.isEmpty
                    ? null
                    : () => _file(
                        context,
                        () => parent.exportReports(
                          (kind) => texts.reportKind(kind.name),
                        ),
                        texts.fileSaved,
                      ),
              ),
            ],
          ),
          ParentCard(
            title: texts.settingsData,
            children: [
              ParentRow(
                label: texts.settingsBackup,
                onTap: () =>
                    _file(context, parent.exportBackup, texts.fileSaved),
              ),
              ParentRow(
                label: texts.settingsRestore,
                onTap: () async {
                  final accepted = await confirm(
                    context,
                    title: texts.settingsRestore,
                    text: texts.settingsRestoreText,
                    action: texts.settingsRestoreAction,
                    cancel: texts.cancel,
                  );
                  if (!accepted || !context.mounted) return;
                  await restoreBackup(context, onRestored);
                },
              ),
              ParentRow(
                label: texts.pinChange,
                onTap: () => _changePin(context),
              ),
              ParentRow(
                label: texts.settingsLicences,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: texts.appTitle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _changePin(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => PinSetupScreen(
        onBack: () => Navigator.pop(context),
        onDefined: (pin) async {
          await context.read<FamilyState>().resetPin(pin);
          if (!context.mounted) return;
          Navigator.pop(context);
          showNotice(context, context.texts.pinChanged);
        },
      ),
    ),
  );

  Future<void> _delete(BuildContext context, Child child) async {
    final texts = context.texts;
    final accepted = await confirm(
      context,
      title: texts.childDelete(child.name),
      text: texts.childDeleteText(child.name),
      action: texts.delete,
      cancel: texts.cancel,
    );
    if (!accepted || !context.mounted) return;
    final family = context.read<FamilyState>();
    final parent = context.read<ParentState>();
    await family.deleteChild(child.id!);
    await parent.load(family.children.firstOrNull);
  }

  Future<void> _games(BuildContext context, Child child) async {
    final parent = context.read<ParentState>();
    await parent.load(child);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      constraints: BoxConstraints(
        maxWidth: 560,
        maxHeight: MediaQuery.sizeOf(context).height * .85,
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: parent,
        child: const _GamesSheet(),
      ),
    );
  }
}

/// Lance une action sur un fichier et dit si elle a réussi.
Future<void> _file(
  BuildContext context,
  Future<bool> Function() action,
  String done,
) async {
  final family = context.read<FamilyState>();
  final failed = context.texts.fileFailed;
  try {
    final saved = await family.withoutLock(action);
    if (saved && context.mounted) showNotice(context, done);
  } on PlatformException {
    if (context.mounted) showNotice(context, failed);
  } on MissingPluginException {
    if (context.mounted) showNotice(context, failed);
  }
}

/// Choisit un fichier et remplace les données. Sert aussi à la bienvenue.
Future<void> restoreBackup(
  BuildContext context,
  Future<void> Function() onRestored,
) async {
  final parent = context.read<ParentState>();
  final done = context.texts.fileRestored;
  try {
    await _file(context, () async {
      final restored = await parent.restoreBackup();
      if (restored) await onRestored();
      return restored;
    }, done);
  } on BackupException catch (error) {
    if (context.mounted) showNotice(context, error.message);
  }
}

class _GamesSheet extends StatelessWidget {
  const _GamesSheet();

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final parent = context.watch<ParentState>();
    final games = parent.games;
    final active = games.where((g) => !parent.disabledGames.contains(g)).length;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${texts.settingsGames} : '
                  '${texts.settingsGamesCount(active, games.length)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  texts.settingsGamesHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final game in games)
                  SwitchListTile(
                    title: Text(game),
                    value: !parent.disabledGames.contains(game),
                    onChanged: (value) => parent.setGame(game, active: value),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
