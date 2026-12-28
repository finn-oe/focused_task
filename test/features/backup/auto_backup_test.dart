import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/backup/presentation/auto_backup_notifier.dart';

import '../../helpers/fake_backup_repository.dart';
import '../../helpers/fake_file_exchange.dart';
import '../../helpers/fake_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late FakeFileExchange files;

  setUp(() async {
    preferences = await fakePreferences();
    files = FakeFileExchange(canWriteFolders: true, pickedFolder: '/backups');
  });

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        fileExchangeProvider.overrideWithValue(files),
        backupRepositoryProvider.overrideWithValue(FakeBackupRepository()),
      ],
    );
    container.listen(autoBackupProvider, (_, _) {});
    return container;
  }

  test('writes once a folder is chosen and then weekly', () {
    fakeAsync((async) {
      final providers = container();
      providers.read(autoBackupProvider.notifier).chooseFolder();
      async.flushMicrotasks();
      expect(files.written, hasLength(1));

      async.elapse(const Duration(days: 6));
      expect(files.written, hasLength(1));
      async.elapse(const Duration(days: 2));
      expect(files.written, hasLength(2));
      expect(files.written.keys.first, startsWith('/backups/focused_task-auto-backup-'));
      expect(providers.read(autoBackupProvider).failed, isFalse);
      providers.dispose();
    }, initialTime: DateTime(2026, 1, 1, 9));
  });

  test('reports a failure and tries again', () {
    fakeAsync((async) {
      files.failWrites = true;
      final providers = container();
      providers.read(autoBackupProvider.notifier).chooseFolder();
      async.flushMicrotasks();
      expect(providers.read(autoBackupProvider).failed, isTrue);
      expect(providers.read(autoBackupProvider).lastBackupAt, isNull);

      files.failWrites = false;
      async.elapse(AutoBackupNotifier.checkEvery);
      expect(files.written, hasLength(1));
      expect(providers.read(autoBackupProvider).failed, isFalse);
      providers.dispose();
    }, initialTime: DateTime(2026, 1, 1, 9));
  });

  test('a due backup is written on the next start, and none after turning it off', () async {
    await preferences.setString(AutoBackupNotifier.folderKey, '/backups');
    await preferences.setInt(AutoBackupNotifier.lastAtKey, DateTime(2025, 12, 1).millisecondsSinceEpoch);
    fakeAsync((async) {
      final providers = container();
      async.flushMicrotasks();
      expect(files.written, hasLength(1));

      providers.read(autoBackupProvider.notifier).disable();
      async.elapse(const Duration(days: 30));
      expect(files.written, hasLength(1));
      providers.dispose();
    }, initialTime: DateTime(2026, 1, 1, 9));
  });

  test('is off where the app can not write into folders', () {
    files.canWriteFolders = false;
    final providers = container();
    addTearDown(providers.dispose);
    expect(providers.read(autoBackupProvider).isSupported, isFalse);
  });
}
