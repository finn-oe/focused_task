import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/backup/domain/backup_codec.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/backup_service.dart';
import 'package:focused_task/features/backup/presentation/backup_notifier.dart';

/// Settings → Data: export, import and the automatic backup (#33).
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(backupNotifierProvider);
    final autoBackup = ref.watch(autoBackupProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.settingsBackup, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(l10n.settingsBackupInfo, style: Theme.of(context).textTheme.bodyMedium),
        if (busy) const LinearProgressIndicator(),
        _Action(key: const Key('settingsExport'), icon: Icons.save_alt, title: l10n.settingsExport, subtitle: l10n.settingsExportHint, enabled: !busy, onTap: _export),
        _Action(
          key: const Key('settingsExportCsv'),
          icon: Icons.table_chart_outlined,
          title: l10n.settingsExportCsv,
          subtitle: l10n.settingsExportCsvHint,
          enabled: !busy,
          onTap: _exportCsv,
        ),
        _Action(key: const Key('settingsImport'), icon: Icons.restore, title: l10n.settingsImport, subtitle: l10n.settingsImportHint, enabled: !busy, onTap: _import),
        if (autoBackup.isSupported) const _AutoBackupTile(),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) => _save(context, ref, (notifier, origin) => notifier.exportJson(origin: origin));

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) => _save(context, ref, (notifier, origin) => notifier.exportCsv(origin: origin));

  Future<void> _save(BuildContext context, WidgetRef ref, Future<bool> Function(BackupNotifier notifier, Rect? origin) export) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject();
    final origin = box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      if (await export(ref.read(backupNotifierProvider.notifier), origin)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.settingsExportDone)));
      }
    } catch (error) {
      debugPrint('Export failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsExportFailed)));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(backupNotifierProvider.notifier);
    try {
      final data = await notifier.pickBackup();
      if (data == null || !context.mounted) return;
      final mode = await showDialog<ImportMode>(context: context, builder: (context) => _ImportDialog(data));
      if (mode == null || !context.mounted) return;
      if (mode == ImportMode.replace) {
        final current = await notifier.currentContent();
        if (!context.mounted || !await _confirmReplace(context, current)) return;
      }
      final summary = await notifier.import(data, mode);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (mode) {
            ImportMode.replace => l10n.settingsImportReplaced(summary.tasks, summary.sessions),
            ImportMode.merge => l10n.settingsImportMerged(summary.tasks, summary.sessions, summary.skippedTasks),
          }),
        ),
      );
    } catch (error) {
      debugPrint('Import failed: $error');
      if (!context.mounted) return;
      final message = switch (error) {
        BackupFormatException(error: BackupError.newerVersion) => l10n.settingsImportNewerVersion,
        BackupFormatException() || FormatException() => l10n.settingsImportInvalid,
        _ => l10n.settingsImportFailed,
      };
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(l10n.settingsImportFailedTitle),
          content: Text(message),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonOk))],
        ),
      );
    }
  }
}

Future<bool> _confirmReplace(BuildContext context, ({int tasks, int sessions}) current) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(l10n.settingsReplaceConfirmTitle),
      content: Text(l10n.settingsReplaceConfirmMessage(current.tasks, current.sessions)),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.settingsImportReplace)),
      ],
    ),
  );
  return confirmed ?? false;
}

/// What the picked backup contains, and how to import it.
class _ImportDialog extends StatelessWidget {
  const _ImportDialog(this.data);

  final BackupData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final exportedAt = data.exportedAt;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.settingsImport),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (exportedAt != null) Text(l10n.settingsImportDate(DateFormat.yMMMd(locale).add_Hm().format(exportedAt))),
          Text(l10n.settingsImportContent(data.tasks.length, data.sessions.length)),
          const SizedBox(height: 12),
          Text(l10n.settingsImportModes),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        TextButton(onPressed: () => Navigator.of(context).pop(ImportMode.replace), child: Text(l10n.settingsImportReplace)),
        FilledButton(onPressed: () => Navigator.of(context).pop(ImportMode.merge), child: Text(l10n.settingsImportMerge)),
      ],
    );
  }
}

class _Action extends ConsumerWidget {
  const _Action({super.key, required this.icon, required this.title, required this.subtitle, required this.enabled, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final Future<void> Function(BuildContext context, WidgetRef ref) onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(title), subtitle: Text(subtitle), enabled: enabled, onTap: () => onTap(context, ref));
  }
}

class _AutoBackupTile extends ConsumerWidget {
  const _AutoBackupTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(autoBackupProvider);
    final notifier = ref.read(autoBackupProvider.notifier);
    final folder = state.folder;
    final last = state.lastBackupAt;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const Key('settingsAutoBackup'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsAutoBackup),
          subtitle: Text(folder == null ? l10n.settingsAutoBackupHint : l10n.settingsAutoBackupFolder(folder)),
          value: folder != null,
          onChanged: (enabled) async {
            enabled ? await notifier.chooseFolder() : await notifier.disable();
          },
        ),
        if (folder != null) ...[
          if (last != null) Text(l10n.settingsAutoBackupLast(DateFormat.yMMMd(locale).format(last))),
          if (state.failed) Text(l10n.settingsAutoBackupFailed, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          TextButton(onPressed: notifier.chooseFolder, child: Text(l10n.settingsAutoBackupChangeFolder)),
        ],
      ],
    );
  }
}
