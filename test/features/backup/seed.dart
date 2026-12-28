import 'package:drift/drift.dart';

import 'package:focused_task/core/database/app_database.dart';

/// A row in every table with every column set, plus the open session of a crash.
Future<void> seedEverything(AppDatabase db) async {
  final day = DateTime(2026, 3, 29);
  await db
      .into(db.categories)
      .insert(CategoriesCompanion.insert(id: const Value(3), name: 'Work, "deep"', color: 2, icon: const Value('briefcase'), sortOrder: 'a0', archived: const Value(true)));
  await db
      .into(db.recurrenceRules)
      .insert(
        RecurrenceRulesCompanion.insert(
          id: const Value(4),
          title: 'Stand-up',
          description: const Value('daily'),
          targetDurationMinutes: const Value(15),
          priority: const Value(2),
          categoryId: const Value(3),
          todosJson: const Value('["notes"]'),
          frequency: 'weekly',
          intervalDays: const Value(2),
          weekdaysMask: const Value(5),
          monthDay: const Value(29),
          startDate: day,
          endDate: Value(DateTime(2026, 12, 31)),
          startMinute: const Value(540),
          dueOffsetDays: const Value(1),
          dueMinute: const Value(600),
          reminderMinutes: const Value(10),
          reminderOff: const Value(true),
        ),
      );
  await db.into(db.recurrenceExceptions).insert(RecurrenceExceptionsCompanion.insert(ruleId: 4, date: DateTime(2026, 4, 5)));
  await db
      .into(db.tasks)
      .insert(
        TasksCompanion.insert(
          id: const Value(7),
          title: '=Report',
          description: const Value('line 1\nline 2'),
          assignedDate: day,
          sortOrder: 'a1',
          isCompleted: const Value(true),
          priority: const Value(1),
          timeSpent: const Value(30 * 60 * 1000),
          targetDurationMinutes: const Value(25),
          categoryId: const Value(3),
          startMinute: const Value(480),
          dueDate: Value(DateTime(2026, 4, 1)),
          dueMinute: const Value(1020),
          reminderMinutes: const Value(5),
          reminderOff: const Value(true),
          recurrenceId: const Value(4),
          occurrenceDate: Value(day),
        ),
      );
  await db.into(db.taskTodos).insert(TaskTodosCompanion.insert(id: const Value(11), taskId: 7, title: 'Outline', isCompleted: const Value(true), sortOrder: 'a0'));
  final start = DateTime(2026, 3, 29, 23, 45);
  await db
      .into(db.focusSessions)
      .insert(
        FocusSessionsCompanion.insert(
          id: const Value(21),
          taskId: const Value(7),
          startedAt: start,
          endedAt: Value(start.add(const Duration(minutes: 30))),
          lastSeenAt: start.add(const Duration(minutes: 30)),
          endReason: const Value('completed'),
          interruptions: const Value(3),
        ),
      );
  await db
      .into(db.focusSessions)
      .insert(FocusSessionsCompanion.insert(id: const Value(22), kind: const Value('break'), startedAt: DateTime(2026, 3, 30, 9), lastSeenAt: DateTime(2026, 3, 30, 9, 4)));
  await db
      .into(db.inboxItems)
      .insert(InboxItemsCompanion.insert(id: const Value(31), content: 'Call Sam', createdAt: start, sessionId: const Value(21), resolvedAt: Value(DateTime(2026, 3, 30, 8))));
}

/// All rows of all tables, by table name. Covers tables added later, so a missing one fails the round-trip test.
Future<Map<String, List<String>>> allRows(AppDatabase db) async {
  return {
    for (final table in db.allTables) table.actualTableName: [for (final row in await db.customSelect('SELECT * FROM ${table.actualTableName} ORDER BY 1, 2').get()) '${row.data}'],
  };
}
