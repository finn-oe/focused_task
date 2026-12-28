import 'package:clock/clock.dart';

import 'package:focused_task/features/backup/domain/backup_codec.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/i_backup_repository.dart';
import 'package:focused_task/features/backup/domain/merge_planner.dart';

enum ImportMode {
  /// Delete everything, then restore the backup including its settings.
  replace,

  /// Add what is missing; existing data and settings stay.
  merge,
}

class ImportSummary {
  const ImportSummary({required this.tasks, required this.sessions, this.skippedTasks = 0});

  /// Tasks and sessions added.
  final int tasks;
  final int sessions;
  final int skippedTasks;
}

/// Export and import of everything the app stores.
class BackupService {
  const BackupService(this._repository, this._settings);

  final IBackupRepository _repository;
  final IBackupSettingsStore _settings;

  /// The backup as JSON.
  Future<String> export() async {
    final data = await _repository.readAll();
    return BackupCodec.encode(data.copyWith(exportedAt: clock.now(), settings: _settings.read()));
  }

  /// Reads and validates a backup without changing anything; throws [BackupFormatException].
  BackupData parse(String content) => BackupCodec.decode(content, maxSchemaVersion: _repository.schemaVersion);

  Future<ImportSummary> import(BackupData data, ImportMode mode) async {
    switch (mode) {
      case ImportMode.replace:
        await _repository.replaceAll(data);
        if (data.settings case final settings?) await _settings.write(settings);
        return ImportSummary(tasks: data.tasks.length, sessions: data.sessions.length);
      case ImportMode.merge:
        final delta = await _repository.merge((existing) => const MergePlanner().plan(existing, data));
        return ImportSummary(tasks: delta.insert.tasks.length, sessions: delta.insert.sessions.length, skippedTasks: delta.skippedTasks);
    }
  }
}
