import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focused_task/core/database/app_database.dart';
import 'package:focused_task/features/backup/data/backup_repository_impl.dart';
import 'package:focused_task/features/backup/data/backup_settings_store.dart';
import 'package:focused_task/features/backup/domain/backup_service.dart';

import '../../helpers/fake_preferences.dart';
import 'seed.dart';

void main() {
  late AppDatabase source;
  late AppDatabase target;

  final day = DateTime(2026, 5, 4);

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await source.close();
    await target.close();
  });

  Future<ImportSummary> merge() async {
    final preferences = await fakePreferences({'settings.theme_mode': 'dark'});
    final json = await BackupService(BackupRepositoryImpl(source), PreferencesBackupSettingsStore(preferences)).export();
    await preferences.setString('settings.theme_mode', 'light');
    final service = BackupService(BackupRepositoryImpl(target), PreferencesBackupSettingsStore(preferences));
    final summary = await service.import(service.parse(json), ImportMode.merge);
    expect(preferences.getString('settings.theme_mode'), 'light', reason: 'merge keeps the settings');
    return summary;
  }

  Future<int> task(AppDatabase db, String title, {DateTime? on, String sortOrder = 'a0'}) =>
      db.createTask(TasksCompanion.insert(title: title, assignedDate: on ?? day, sortOrder: sortOrder));

  /// A closed focus session of [minutes] starting at [hour], counted in the task's total.
  Future<void> focus(AppDatabase db, int taskId, int hour, int minutes) async {
    final session = await db.startSession(taskId: taskId, kind: 'focus', at: DateTime(2026, 5, 4, hour));
    await db.endSession(session.id, DateTime(2026, 5, 4, hour, minutes), 'paused');
  }

  Future<Map<String, Duration>> totals() async => {for (final task in await target.select(target.tasks).get()) task.title: Duration(milliseconds: task.timeSpent)};

  Future<Duration> sessionTime() async {
    final sessions = await target.select(target.focusSessions).get();
    return sessions.fold<Duration>(Duration.zero, (sum, s) => sum + (s.endedAt?.difference(s.startedAt) ?? Duration.zero));
  }

  test('adds what is missing and keeps what is there', () async {
    final shared = await task(source, 'Shared');
    await focus(source, shared, 8, 10);
    final onlySource = await task(source, 'From the backup', sortOrder: 'a1');
    await focus(source, onlySource, 9, 20);
    await source.replaceTaskTodos(onlySource, const [TaskTodo(id: 0, taskId: 0, title: 'step', isCompleted: false, sortOrder: 'a0')]);

    final local = await task(target, 'Local');
    await focus(target, local, 12, 5);
    final mine = await task(target, 'Shared', sortOrder: 'a1');
    await focus(target, mine, 8, 10);
    await focus(target, mine, 14, 15);

    final summary = await merge();

    expect((summary.tasks, summary.sessions, summary.skippedTasks), (1, 1, 1));
    expect(await totals(), {'Local': const Duration(minutes: 5), 'Shared': const Duration(minutes: 25), 'From the backup': const Duration(minutes: 20)});
    expect(await sessionTime(), const Duration(minutes: 50));
    expect((await target.select(target.taskTodos).get()).single.title, 'step');
    expect((await target.getTasksForDay(day)).map((t) => t.task.title), ['Local', 'Shared', 'From the backup']);
  });

  test('merging the same backup twice changes nothing', () async {
    await seedEverything(source);
    await merge();
    final rows = await allRows(target);

    final summary = await merge();

    expect((summary.tasks, summary.sessions), (0, 0));
    expect(await allRows(target), rows);
  });

  test('merging into an empty database gives the same rows', () async {
    await seedEverything(source);
    await merge();

    final merged = await allRows(target);
    final original = await allRows(source);
    // Sort orders are assigned anew.
    List<String> unsorted(List<String> rows) => [for (final row in rows) row.replaceAll(RegExp(r'sort_order: \w+'), '')];
    for (final table in original.keys) {
      expect(unsorted(merged[table]!), unsorted(original[table]!), reason: table);
    }
  });

  test('adds sessions only the backup has to a task that exists', () async {
    final theirs = await task(source, 'Shared');
    await focus(source, theirs, 8, 10);
    await focus(source, theirs, 10, 30);
    await focus(target, await task(target, 'Shared'), 8, 10);

    await merge();

    expect(await totals(), {'Shared': const Duration(minutes: 40)});
  });

  test('a task renamed or moved since the backup is not duplicated', () async {
    await focus(source, await task(source, 'Draft'), 8, 10);
    final id = await task(target, 'Final', on: day.add(const Duration(days: 2)));
    await focus(target, id, 8, 10);

    final summary = await merge();

    expect(summary.tasks, 0);
    expect(await totals(), {'Final': const Duration(minutes: 10)});
  });

  test('time entered by hand on two tasks at noon stays on both', () async {
    final a = await task(source, 'A');
    final b = await task(source, 'B', sortOrder: 'a1');
    for (final id in [a, b]) {
      await source.addManualSession(taskId: id, start: DateTime(2026, 5, 4, 12), duration: const Duration(minutes: 30));
    }
    await target.addManualSession(taskId: await task(target, 'A'), start: DateTime(2026, 5, 4, 12), duration: const Duration(minutes: 30));

    await merge();

    expect(await totals(), {'A': const Duration(minutes: 30), 'B': const Duration(minutes: 30)});
    expect(await sessionTime(), const Duration(minutes: 60));
  });

  test('a task deleted here comes back with its time counted once', () async {
    await focus(source, await task(source, 'Gone'), 8, 10);
    final id = await task(target, 'Gone');
    await focus(target, id, 8, 10);
    await target.deleteTask(id);

    await merge();

    expect(await totals(), {'Gone': const Duration(minutes: 10)});
    final sessions = await target.select(target.focusSessions).get();
    expect(sessions.single.taskId, isNotNull);
  });

  test('two sessions starting in the same second are not taken for one', () async {
    await focus(source, await task(source, 'Long'), 8, 25);
    await focus(target, await task(target, 'Skipped at once'), 8, 0);

    await merge();

    expect((await totals())['Long'], const Duration(minutes: 25));
    expect(await sessionTime(), const Duration(minutes: 25));
  });

  test('the same time entered by hand is kept for different tasks with the same id', () async {
    await source.addManualSession(taskId: await task(source, 'Theirs'), start: DateTime(2026, 5, 4, 12), duration: const Duration(minutes: 30));
    await target.addManualSession(taskId: await task(target, 'Mine'), start: DateTime(2026, 5, 4, 12), duration: const Duration(minutes: 30));

    await merge();

    expect(await totals(), {'Mine': const Duration(minutes: 30), 'Theirs': const Duration(minutes: 30)});
    expect(await sessionTime(), const Duration(minutes: 60));
  });

  test('closes a running session the backup knows the end of', () async {
    final theirs = await task(source, 'Shared');
    await focus(source, theirs, 8, 45);
    await target.startSession(taskId: await task(target, 'Shared'), kind: 'focus', at: DateTime(2026, 5, 4, 8));

    await merge();

    expect(await totals(), {'Shared': const Duration(minutes: 45)});
    expect(await target.getOpenSession(), isNull);
  });

  test('only one session stays open', () async {
    final theirs = await task(source, 'Theirs');
    final open = await source.startSession(taskId: theirs, kind: 'focus', at: DateTime(2026, 5, 4, 8));
    await source.sessionHeartbeat(open.id, DateTime(2026, 5, 4, 8, 20));
    await target.startSession(taskId: await task(target, 'Mine'), kind: 'focus', at: DateTime(2026, 5, 4, 10));

    await merge();

    expect((await target.getUnfinishedSessions()).map((s) => s.taskTitle), ['Mine']);
    expect((await totals())['Theirs'], const Duration(minutes: 20));
  });

  test('matches occurrences of the same rule and day, and categories by name', () async {
    await seedEverything(source);
    await seedEverything(target);
    await target.update(target.tasks).write(const TasksCompanion(title: Value('Renamed'), timeSpent: Value(0)));
    await target.delete(target.focusSessions).go();

    final summary = await merge();

    expect(summary.tasks, 0);
    expect(await target.select(target.recurrenceRules).get(), hasLength(1));
    expect(await target.select(target.categories).get(), hasLength(1));
    expect(await totals(), {'Renamed': const Duration(minutes: 30)});
  });
}
