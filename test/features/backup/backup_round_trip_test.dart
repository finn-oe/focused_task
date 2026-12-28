import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focused_task/core/database/app_database.dart';
import 'package:focused_task/features/backup/data/backup_repository_impl.dart';
import 'package:focused_task/features/backup/data/backup_settings_store.dart';
import 'package:focused_task/features/backup/domain/backup_codec.dart';
import 'package:focused_task/features/backup/domain/backup_service.dart';

import '../../helpers/fake_preferences.dart';
import 'seed.dart';

Matcher throwsBackupError(BackupError error) => throwsA(isA<BackupFormatException>().having((e) => e.error, 'error', error));

void main() {
  late AppDatabase source;
  late AppDatabase target;
  late SharedPreferences preferences;

  setUp(() async {
    // Two databases at once are intended here.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
    preferences = await fakePreferences({
      'settings.theme_mode': 'dark',
      'settings.retention_days': 12,
      'settings.pause_on_background': false,
      'settings.working_days': ['1', '2'],
      'settings.notifications_asked': true,
      'window.bounds': 'mine',
    });
  });

  tearDown(() async {
    await source.close();
    await target.close();
  });

  BackupService service(AppDatabase db) => BackupService(BackupRepositoryImpl(db), PreferencesBackupSettingsStore(preferences));

  test('export and replace into an empty database gives identical rows', () async {
    await seedEverything(source);
    final json = await withClock(Clock.fixed(DateTime(2026, 3, 30, 12)), service(source).export);

    final data = service(target).parse(json);
    await service(target).import(data, ImportMode.replace);

    final rows = await allRows(source);
    expect(rows.values.every((table) => table.isNotEmpty), isTrue, reason: 'seed every table, also new ones');
    expect(await allRows(target), rows);
    expect(data.exportedAt, DateTime(2026, 3, 30, 12));
  });

  test('replace removes what was there and keeps ids free of conflicts afterwards', () async {
    await seedEverything(source);
    await target.createTask(TasksCompanion.insert(title: 'Old', assignedDate: DateTime(2026), sortOrder: 'a0'));

    await service(target).import(service(target).parse(await service(source).export()), ImportMode.replace);

    expect(await allRows(target), await allRows(source));
    final id = await target.createTask(TasksCompanion.insert(title: 'New', assignedDate: DateTime(2026), sortOrder: 'a2'));
    expect(id, greaterThan(7));
  });

  test('a replace that the database rejects changes nothing', () async {
    await seedEverything(source);
    await seedEverything(target);
    final data = await BackupRepositoryImpl(source).readAll();
    final before = await allRows(target);
    // The same category twice violates its primary key while inserting.
    data.categories.add(data.categories.first);

    await expectLater(BackupRepositoryImpl(target).replaceAll(data), throwsA(anything));

    expect(await allRows(target), before);
  });

  test('replace restores the portable settings and leaves those of the device', () async {
    final json = await service(source).export();
    await preferences.setString('settings.theme_mode', 'light');
    await preferences.setInt('settings.daily_goal_minutes', 60);
    await preferences.setBool('settings.notifications_asked', false);

    await service(target).import(service(target).parse(json), ImportMode.replace);

    expect(preferences.getString('settings.theme_mode'), 'dark');
    expect(preferences.getStringList('settings.working_days'), ['1', '2']);
    expect(preferences.getInt('settings.daily_goal_minutes'), isNull, reason: 'the goal was off in the backup');
    expect(preferences.getBool('settings.notifications_asked'), isFalse);
    expect(json, isNot(contains('notifications_asked')));
    expect(json, isNot(contains('window.bounds')));
  });

  group('validation', () {
    Future<Map<String, Object?>> export() async {
      await seedEverything(source);
      return jsonDecode(await service(source).export()) as Map<String, Object?>;
    }

    Map<String, Object?> first(Map<String, Object?> json, String table) => (json[table]! as List<Object?>).first! as Map<String, Object?>;

    test('rejects a newer schema or format version', () async {
      final json = await export();
      expect(() => service(target).parse(jsonEncode({...json, 'schemaVersion': target.schemaVersion + 1})), throwsBackupError(BackupError.newerVersion));
      expect(() => service(target).parse(jsonEncode({...json, 'version': 2})), throwsBackupError(BackupError.newerVersion));
    });

    test('rejects other files and damaged backups', () async {
      final json = await export();
      final task = first(json, 'tasks');
      for (final content in [
        '',
        'title;date',
        '[]',
        '{"format": "something else"}',
        jsonEncode({...json, 'tasks': null}),
        jsonEncode({
          ...json,
          'sessions': [
            {'id': 1, 'kind': 'focus', 'startedAt': 'yesterday'},
          ],
        }),
        jsonEncode({
          ...json,
          'tasks': [task, task],
        }),
      ]) {
        expect(() => service(target).parse(content), throwsBackupError(BackupError.invalid));
      }
    });

    test('keeps the tracked time of rows that point at missing ones', () async {
      final json = await export();
      final data = service(target).parse('\u{feff}${jsonEncode({...json, 'tasks': <Object>[], 'categories': <Object>[]})}');

      expect(data.sessions.map((s) => s.taskId), [null, null]);
      expect(data.todos, isEmpty);
      expect(data.recurrenceRules.single.categoryId, isNull);
      await service(target).import(data, ImportMode.replace);
    });

    test('a calendar date stays the same date, whatever offset it was written with', () async {
      final json = await export();
      final task = first(json, 'tasks');
      task['assignedDate'] = '2026-03-29T00:00:00.000+13:00';
      task['dueDate'] = '2026-04-01';

      final parsed = service(target).parse(jsonEncode(json)).tasks.single;

      expect(parsed.assignedDate, DateTime(2026, 3, 29));
      expect(parsed.dueDate, DateTime(2026, 4, 1));
    });

    test('instants are written with their offset', () async {
      final json = await export();
      expect(first(json, 'sessions')['startedAt'], matches(r'^2026-03-29T23:45:00\.000[+-]\d{2}:\d{2}$'));
    });
  });
}
