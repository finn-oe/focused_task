import 'package:drift/drift.dart';

import 'package:focused_task/core/database/app_database.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/i_backup_repository.dart';
import 'package:focused_task/features/backup/domain/merge_planner.dart';

/// Maps every column of every table. A new column must be added here, to [BackupData] and to the codec; the round-trip
/// test fails otherwise.
class BackupRepositoryImpl implements IBackupRepository {
  BackupRepositoryImpl(this._database);

  final AppDatabase _database;

  @override
  int get schemaVersion => _database.schemaVersion;

  @override
  Future<BackupData> readAll() => _database.transaction(_read);

  @override
  Future<void> replaceAll(BackupData data) {
    return _database.transaction(() async {
      // Referencing tables first.
      await _database.delete(_database.inboxItems).go();
      await _database.delete(_database.focusSessions).go();
      await _database.delete(_database.taskTodos).go();
      await _database.delete(_database.tasks).go();
      await _database.delete(_database.recurrenceExceptions).go();
      await _database.delete(_database.recurrenceRules).go();
      await _database.delete(_database.categories).go();
      await _insert(data);
    });
  }

  @override
  Future<MergeDelta> merge(MergeDelta Function(BackupData existing) plan) {
    return _database.transaction(() async {
      final delta = plan(await _read());
      await _insert(delta.insert);
      for (final task in delta.updatedTasks) {
        await (_database.update(_database.tasks)..where((t) => t.id.equals(task.id))).write(TasksCompanion(timeSpent: Value(task.timeSpent)));
      }
      for (final session in delta.updatedSessions) {
        await _database.update(_database.focusSessions).replace(_session(session));
      }
      return delta;
    });
  }

  Future<BackupData> _read() async {
    final categories = await (_database.select(_database.categories)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    final rules = await (_database.select(_database.recurrenceRules)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    final exceptions = await (_database.select(_database.recurrenceExceptions)..orderBy([(row) => OrderingTerm.asc(row.ruleId), (row) => OrderingTerm.asc(row.date)])).get();
    final tasks = await (_database.select(_database.tasks)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    final todos = await (_database.select(_database.taskTodos)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    final sessions = await (_database.select(_database.focusSessions)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    final inbox = await (_database.select(_database.inboxItems)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

    return BackupData(
      schemaVersion: schemaVersion,
      categories: [for (final row in categories) BackupCategory(id: row.id, name: row.name, color: row.color, icon: row.icon, sortOrder: row.sortOrder, archived: row.archived)],
      recurrenceRules: [
        for (final row in rules)
          BackupRule(
            id: row.id,
            title: row.title,
            description: row.description,
            targetDurationMinutes: row.targetDurationMinutes,
            priority: row.priority,
            categoryId: row.categoryId,
            todosJson: row.todosJson,
            frequency: row.frequency,
            intervalDays: row.intervalDays,
            weekdaysMask: row.weekdaysMask,
            monthDay: row.monthDay,
            startDate: row.startDate,
            endDate: row.endDate,
            startMinute: row.startMinute,
            dueOffsetDays: row.dueOffsetDays,
            dueMinute: row.dueMinute,
            reminderMinutes: row.reminderMinutes,
            reminderOff: row.reminderOff,
          ),
      ],
      recurrenceExceptions: [for (final row in exceptions) BackupException(ruleId: row.ruleId, date: row.date)],
      tasks: [
        for (final row in tasks)
          BackupTask(
            id: row.id,
            title: row.title,
            description: row.description,
            assignedDate: row.assignedDate,
            sortOrder: row.sortOrder,
            isCompleted: row.isCompleted,
            priority: row.priority,
            timeSpent: row.timeSpent,
            targetDurationMinutes: row.targetDurationMinutes,
            categoryId: row.categoryId,
            startMinute: row.startMinute,
            dueDate: row.dueDate,
            dueMinute: row.dueMinute,
            reminderMinutes: row.reminderMinutes,
            reminderOff: row.reminderOff,
            recurrenceId: row.recurrenceId,
            occurrenceDate: row.occurrenceDate,
          ),
      ],
      todos: [for (final row in todos) BackupTodo(id: row.id, taskId: row.taskId, title: row.title, isCompleted: row.isCompleted, sortOrder: row.sortOrder)],
      sessions: [
        for (final row in sessions)
          BackupSession(
            id: row.id,
            taskId: row.taskId,
            kind: row.kind,
            startedAt: row.startedAt,
            endedAt: row.endedAt,
            lastSeenAt: row.lastSeenAt,
            endReason: row.endReason,
            interruptions: row.interruptions,
          ),
      ],
      inbox: [for (final row in inbox) BackupInboxItem(id: row.id, content: row.content, createdAt: row.createdAt, sessionId: row.sessionId, resolvedAt: row.resolvedAt)],
    );
  }

  /// Referenced tables first.
  Future<void> _insert(BackupData data) {
    return _database.batch((batch) {
      batch.insertAll(_database.categories, [
        for (final c in data.categories)
          CategoriesCompanion.insert(id: Value(c.id), name: c.name, color: c.color, icon: Value(c.icon), sortOrder: c.sortOrder, archived: Value(c.archived)),
      ]);
      batch.insertAll(_database.recurrenceRules, [
        for (final r in data.recurrenceRules)
          RecurrenceRulesCompanion.insert(
            id: Value(r.id),
            title: r.title,
            description: Value(r.description),
            targetDurationMinutes: Value(r.targetDurationMinutes),
            priority: Value(r.priority),
            categoryId: Value(r.categoryId),
            todosJson: Value(r.todosJson),
            frequency: r.frequency,
            intervalDays: Value(r.intervalDays),
            weekdaysMask: Value(r.weekdaysMask),
            monthDay: Value(r.monthDay),
            startDate: r.startDate,
            endDate: Value(r.endDate),
            startMinute: Value(r.startMinute),
            dueOffsetDays: Value(r.dueOffsetDays),
            dueMinute: Value(r.dueMinute),
            reminderMinutes: Value(r.reminderMinutes),
            reminderOff: Value(r.reminderOff),
          ),
      ]);
      batch.insertAll(_database.recurrenceExceptions, [for (final e in data.recurrenceExceptions) RecurrenceExceptionsCompanion.insert(ruleId: e.ruleId, date: e.date)]);
      batch.insertAll(_database.tasks, [
        for (final t in data.tasks)
          TasksCompanion.insert(
            id: Value(t.id),
            title: t.title,
            description: Value(t.description),
            assignedDate: t.assignedDate,
            sortOrder: t.sortOrder,
            isCompleted: Value(t.isCompleted),
            priority: Value(t.priority),
            timeSpent: Value(t.timeSpent),
            targetDurationMinutes: Value(t.targetDurationMinutes),
            categoryId: Value(t.categoryId),
            startMinute: Value(t.startMinute),
            dueDate: Value(t.dueDate),
            dueMinute: Value(t.dueMinute),
            reminderMinutes: Value(t.reminderMinutes),
            reminderOff: Value(t.reminderOff),
            recurrenceId: Value(t.recurrenceId),
            occurrenceDate: Value(t.occurrenceDate),
          ),
      ]);
      batch.insertAll(_database.taskTodos, [
        for (final t in data.todos) TaskTodosCompanion.insert(id: Value(t.id), taskId: t.taskId, title: t.title, isCompleted: Value(t.isCompleted), sortOrder: t.sortOrder),
      ]);
      batch.insertAll(_database.focusSessions, [for (final s in data.sessions) _session(s)]);
      batch.insertAll(_database.inboxItems, [
        for (final i in data.inbox)
          InboxItemsCompanion.insert(id: Value(i.id), content: i.content, createdAt: i.createdAt, sessionId: Value(i.sessionId), resolvedAt: Value(i.resolvedAt)),
      ]);
    });
  }

  static FocusSessionsCompanion _session(BackupSession s) => FocusSessionsCompanion.insert(
    id: Value(s.id),
    taskId: Value(s.taskId),
    kind: Value(s.kind),
    startedAt: s.startedAt,
    endedAt: Value(s.endedAt),
    lastSeenAt: s.lastSeenAt,
    endReason: Value(s.endReason),
    interruptions: Value(s.interruptions),
  );
}
