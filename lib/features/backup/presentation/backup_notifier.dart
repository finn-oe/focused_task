import 'dart:ui' show Rect;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/services/file_exchange.dart';
import 'package:focused_task/core/utils/date_utils.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/backup_service.dart';
import 'package:focused_task/features/backup/domain/csv_export.dart';

/// Manual export and import (#33). The state is whether one of them is running.
class BackupNotifier extends Notifier<bool> {
  // Read when needed, so showing the settings doesn't open the database.
  BackupService get _service => ref.read(backupServiceProvider);
  FileExchange get _files => ref.read(fileExchangeProvider);

  @override
  bool build() => false;

  static String fileName(DateTime day, {String prefix = 'focused_task-backup'}) => '$prefix-${day.isoDate}.json';

  Future<T> _busy<T>(Future<T> Function() action) async {
    // The settings screen may be left while a file dialog is open.
    final keepAlive = ref.keepAlive();
    state = true;
    try {
      return await action();
    } finally {
      state = false;
      keepAlive.close();
    }
  }

  /// `false` if the user cancelled.
  Future<bool> exportJson({Rect? origin}) => _busy(() async {
    final content = await _service.export();
    return _files.save([OutgoingFile(fileName(clock.now()), content, ExchangeFileType.json)], origin: origin);
  });

  /// Saves `tasks.csv` and `sessions.csv`; `false` if the user cancelled.
  Future<bool> exportCsv({Rect? origin}) => _busy(() async {
    final l10n = ref.read(appLocalizationsProvider);
    final data = await ref.read(backupRepositoryProvider).readAll();
    final export = CsvExport(
      labels: _labels(l10n),
      // Spreadsheets in German expect semicolons and decimal commas.
      separator: l10n.localeName.startsWith('de') ? ';' : ',',
    );
    return _files.save([
      OutgoingFile('tasks.csv', export.tasks(data), ExchangeFileType.csv),
      OutgoingFile('sessions.csv', export.sessions(data), ExchangeFileType.csv),
    ], origin: origin);
  });

  /// The backup the user picks, checked but not imported; `null` if they cancelled.
  Future<BackupData?> pickBackup() => _busy(() async {
    final content = await _files.pickText(ExchangeFileType.json);
    return content == null ? null : _service.parse(content);
  });

  /// What a replacing import would delete.
  Future<({int tasks, int sessions})> currentContent() async {
    final data = await ref.read(backupRepositoryProvider).readAll();
    return (tasks: data.tasks.length, sessions: data.sessions.length);
  }

  Future<ImportSummary> import(BackupData data, ImportMode mode) => _busy(() async {
    final summary = await _service.import(data, mode);
    // These keep copies of what was just changed.
    ref.invalidate(settingsNotifierProvider);
    ref.invalidate(focusModeNotifierProvider);
    return summary;
  });

  static CsvLabels _labels(AppLocalizations l10n) => CsvLabels(
    taskHeaders: [
      l10n.settingsCsvDate,
      l10n.settingsCsvTitle,
      l10n.settingsCsvDescription,
      l10n.settingsCsvCompleted,
      l10n.settingsCsvPriority,
      l10n.settingsCsvCategory,
      l10n.settingsCsvTargetMinutes,
      l10n.settingsCsvTrackedMinutes,
      l10n.settingsCsvStartTime,
      l10n.settingsCsvDueDate,
      l10n.settingsCsvDueTime,
      l10n.settingsCsvSubtasksDone,
      l10n.settingsCsvSubtasks,
    ],
    sessionHeaders: [
      l10n.settingsCsvDay,
      l10n.settingsCsvStart,
      l10n.settingsCsvEnd,
      l10n.settingsCsvDurationMinutes,
      l10n.settingsCsvTask,
      l10n.settingsCsvType,
      l10n.settingsCsvCategory,
      l10n.settingsCsvInterruptions,
    ],
    yes: l10n.settingsCsvYes,
    no: l10n.settingsCsvNo,
    focus: l10n.settingsCsvFocus,
    breakTime: l10n.settingsCsvBreak,
  );
}
