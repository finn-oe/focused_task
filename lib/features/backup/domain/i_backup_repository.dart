import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/merge_planner.dart';

/// Reads and writes the whole database. Every method is one transaction: it applies completely or not at all.
abstract interface class IBackupRepository {
  /// Version of the database schema.
  int get schemaVersion;

  /// All rows, without settings.
  Future<BackupData> readAll();

  /// Deletes everything and inserts [data] with its ids.
  Future<void> replaceAll(BackupData data);

  /// Applies what [plan] derives from the current content.
  Future<MergeDelta> merge(MergeDelta Function(BackupData existing) plan);
}

/// The settings that belong in a backup.
abstract interface class IBackupSettingsStore {
  Map<String, Object> read();

  /// Sets the portable settings to [settings]; those not in it return to their default.
  Future<void> write(Map<String, Object> settings);
}
