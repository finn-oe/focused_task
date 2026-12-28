import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/i_backup_repository.dart';
import 'package:focused_task/features/backup/domain/merge_planner.dart';

/// Holds [data] in memory, for widget and notifier tests. A merge only records the delta.
class FakeBackupRepository implements IBackupRepository {
  FakeBackupRepository([this.data = const BackupData(schemaVersion: 9)]);

  BackupData data;
  int replaceCount = 0;
  MergeDelta? merged;

  @override
  int get schemaVersion => 9;

  @override
  Future<BackupData> readAll() async => data;

  @override
  Future<void> replaceAll(BackupData data) async {
    replaceCount++;
    this.data = data;
  }

  @override
  Future<MergeDelta> merge(MergeDelta Function(BackupData existing) plan) async => merged = plan(data);
}
