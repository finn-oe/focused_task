import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/services/file_exchange.dart';
import 'package:focused_task/core/utils/date_utils.dart';
import 'package:focused_task/features/backup/presentation/backup_notifier.dart';

class AutoBackupState {
  const AutoBackupState({this.isSupported = false, this.folder, this.lastBackupAt, this.failed = false});

  final bool isSupported;

  /// Where the weekly backups go; `null` = turned off.
  final String? folder;
  final DateTime? lastBackupAt;

  /// The last attempt failed (e.g. the folder is gone); it is tried again every hour.
  final bool failed;
}

/// Writes a backup into a chosen folder once a week, while the app runs (desktop, #33). Earlier backups are kept.
/// Listened to by the app root.
class AutoBackupNotifier extends Notifier<AutoBackupState> {
  /// Kept on this device, so not part of the backup.
  static const folderKey = 'backup.folder';
  static const lastAtKey = 'backup.last_at';

  static const interval = Duration(days: 7);
  static const checkEvery = Duration(hours: 1);

  late SharedPreferences _prefs;
  late FileExchange _files;
  bool _running = false;

  @override
  AutoBackupState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    _files = ref.watch(fileExchangeProvider);
    if (!_files.canWriteFolders) return const AutoBackupState();

    final folder = _prefs.getString(folderKey);
    final lastAt = _prefs.getInt(lastAtKey);
    final timer = Timer.periodic(checkEvery, (_) => runIfDue());
    ref.onDispose(timer.cancel);
    if (folder != null) scheduleMicrotask(runIfDue);
    return AutoBackupState(isSupported: true, folder: folder, lastBackupAt: lastAt == null ? null : DateTime.fromMillisecondsSinceEpoch(lastAt));
  }

  /// Asks for a folder, turns the weekly backup on and writes the first one. `false` if the user cancelled.
  Future<bool> chooseFolder() async {
    final folder = await _files.pickFolder();
    if (folder == null || !ref.mounted) return false;
    await _prefs.setString(folderKey, folder);
    // A new folder gets a backup now.
    await _prefs.remove(lastAtKey);
    state = AutoBackupState(isSupported: true, folder: folder);
    await runIfDue();
    return true;
  }

  Future<void> disable() async {
    await _prefs.remove(folderKey);
    await _prefs.remove(lastAtKey);
    state = const AutoBackupState(isSupported: true);
  }

  Future<void> runIfDue() async {
    if (!ref.mounted || _running) return;
    final folder = state.folder;
    final last = state.lastBackupAt;
    final now = clock.now();
    // A last backup in the future (the clock was changed) doesn't stop new ones.
    if (folder == null || (last != null && !last.isAfter(now) && last.addDays(interval.inDays).isAfter(now.dateOnly))) return;
    _running = true;
    try {
      final content = await ref.read(backupServiceProvider).export();
      await _files.writeToFolder(folder, BackupNotifier.fileName(now, prefix: 'focused_task-auto-backup'), content);
      if (!ref.mounted || state.folder != folder) return;
      await _prefs.setInt(lastAtKey, now.millisecondsSinceEpoch);
      state = AutoBackupState(isSupported: true, folder: folder, lastBackupAt: now);
    } catch (error) {
      debugPrint('Automatic backup failed: $error');
      if (ref.mounted && state.folder == folder) state = AutoBackupState(isSupported: true, folder: folder, lastBackupAt: last, failed: true);
    } finally {
      _running = false;
    }
  }
}
