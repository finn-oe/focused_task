/// The content of a backup: one entry per database row (all columns), plus the portable settings.
///
/// Calendar dates (a task's day, a rule's start, …) are local midnight; instants keep their time.
library;

class BackupCategory {
  const BackupCategory({required this.id, required this.name, required this.color, this.icon, required this.sortOrder, this.archived = false});

  final int id;
  final String name;
  final int color;
  final String? icon;
  final String sortOrder;
  final bool archived;

  BackupCategory copyWith({int? id, String? sortOrder}) =>
      BackupCategory(id: id ?? this.id, name: name, color: color, icon: icon, sortOrder: sortOrder ?? this.sortOrder, archived: archived);
}

class BackupRule {
  const BackupRule({
    required this.id,
    required this.title,
    this.description,
    this.targetDurationMinutes,
    this.priority = 0,
    this.categoryId,
    this.todosJson = '[]',
    required this.frequency,
    this.intervalDays,
    this.weekdaysMask,
    this.monthDay,
    required this.startDate,
    this.endDate,
    this.startMinute,
    this.dueOffsetDays,
    this.dueMinute,
    this.reminderMinutes,
    this.reminderOff = false,
  });

  final int id;
  final String title;
  final String? description;
  final int? targetDurationMinutes;
  final int priority;
  final int? categoryId;
  final String todosJson;
  final String frequency;
  final int? intervalDays;
  final int? weekdaysMask;
  final int? monthDay;
  final DateTime startDate;
  final DateTime? endDate;
  final int? startMinute;
  final int? dueOffsetDays;
  final int? dueMinute;
  final int? reminderMinutes;
  final bool reminderOff;

  BackupRule copyWith({int? id, int? categoryId, bool clearCategoryId = false}) => BackupRule(
    id: id ?? this.id,
    title: title,
    description: description,
    targetDurationMinutes: targetDurationMinutes,
    priority: priority,
    categoryId: clearCategoryId ? null : categoryId ?? this.categoryId,
    todosJson: todosJson,
    frequency: frequency,
    intervalDays: intervalDays,
    weekdaysMask: weekdaysMask,
    monthDay: monthDay,
    startDate: startDate,
    endDate: endDate,
    startMinute: startMinute,
    dueOffsetDays: dueOffsetDays,
    dueMinute: dueMinute,
    reminderMinutes: reminderMinutes,
    reminderOff: reminderOff,
  );
}

/// A deleted occurrence of a recurring task.
class BackupException {
  const BackupException({required this.ruleId, required this.date});

  final int ruleId;
  final DateTime date;
}

class BackupTask {
  const BackupTask({
    required this.id,
    required this.title,
    this.description,
    required this.assignedDate,
    required this.sortOrder,
    this.isCompleted = false,
    this.priority = 0,
    this.timeSpent = 0,
    this.targetDurationMinutes,
    this.categoryId,
    this.startMinute,
    this.dueDate,
    this.dueMinute,
    this.reminderMinutes,
    this.reminderOff = false,
    this.recurrenceId,
    this.occurrenceDate,
  });

  final int id;
  final String title;
  final String? description;
  final DateTime assignedDate;
  final String sortOrder;
  final bool isCompleted;
  final int priority;

  /// Milliseconds of closed focus sessions.
  final int timeSpent;
  final int? targetDurationMinutes;
  final int? categoryId;
  final int? startMinute;
  final DateTime? dueDate;
  final int? dueMinute;
  final int? reminderMinutes;
  final bool reminderOff;
  final int? recurrenceId;
  final DateTime? occurrenceDate;

  /// [categoryId] and [recurrenceId] are replaced as given (also with `null`) when [relink] is set.
  BackupTask copyWith({int? id, String? sortOrder, int? timeSpent, bool relink = false, int? categoryId, int? recurrenceId}) => BackupTask(
    id: id ?? this.id,
    title: title,
    description: description,
    assignedDate: assignedDate,
    sortOrder: sortOrder ?? this.sortOrder,
    isCompleted: isCompleted,
    priority: priority,
    timeSpent: timeSpent ?? this.timeSpent,
    targetDurationMinutes: targetDurationMinutes,
    categoryId: relink ? categoryId : this.categoryId,
    startMinute: startMinute,
    dueDate: dueDate,
    dueMinute: dueMinute,
    reminderMinutes: reminderMinutes,
    reminderOff: reminderOff,
    recurrenceId: relink ? recurrenceId : this.recurrenceId,
    occurrenceDate: relink && recurrenceId == null ? null : occurrenceDate,
  );
}

class BackupTodo {
  const BackupTodo({required this.id, required this.taskId, required this.title, this.isCompleted = false, required this.sortOrder});

  final int id;
  final int taskId;
  final String title;
  final bool isCompleted;
  final String sortOrder;

  BackupTodo copyWith({int? id, int? taskId}) => BackupTodo(id: id ?? this.id, taskId: taskId ?? this.taskId, title: title, isCompleted: isCompleted, sortOrder: sortOrder);
}

class BackupSession {
  const BackupSession({
    required this.id,
    this.taskId,
    this.kind = 'focus',
    required this.startedAt,
    this.endedAt,
    required this.lastSeenAt,
    this.endReason,
    this.interruptions = 0,
  });

  final int id;
  final int? taskId;

  /// `focus` or `break`.
  final String kind;
  final DateTime startedAt;
  final DateTime? endedAt;
  final DateTime lastSeenAt;
  final String? endReason;
  final int interruptions;

  bool get isOpen => endedAt == null;

  /// The real end, or the last heartbeat of an open session (never before the start).
  DateTime get effectiveEnd => endedAt ?? (lastSeenAt.isAfter(startedAt) ? lastSeenAt : startedAt);

  /// Time this session adds to its task's total.
  Duration get trackedTime {
    final end = endedAt;
    if (end == null || kind != 'focus' || !end.isAfter(startedAt)) return Duration.zero;
    return end.difference(startedAt);
  }

  BackupSession copyWith({int? id, int? taskId, bool relink = false, DateTime? endedAt, DateTime? lastSeenAt, String? endReason, int? interruptions}) => BackupSession(
    id: id ?? this.id,
    taskId: relink ? taskId : this.taskId,
    kind: kind,
    startedAt: startedAt,
    endedAt: endedAt ?? this.endedAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    endReason: endReason ?? this.endReason,
    interruptions: interruptions ?? this.interruptions,
  );
}

class BackupInboxItem {
  const BackupInboxItem({required this.id, required this.content, required this.createdAt, this.sessionId, this.resolvedAt});

  final int id;
  final String content;
  final DateTime createdAt;
  final int? sessionId;
  final DateTime? resolvedAt;

  BackupInboxItem copyWith({int? id, int? sessionId, bool relink = false}) =>
      BackupInboxItem(id: id ?? this.id, content: content, createdAt: createdAt, sessionId: relink ? sessionId : this.sessionId, resolvedAt: resolvedAt);
}

class BackupData {
  const BackupData({
    required this.schemaVersion,
    this.exportedAt,
    this.categories = const [],
    this.recurrenceRules = const [],
    this.recurrenceExceptions = const [],
    this.tasks = const [],
    this.todos = const [],
    this.sessions = const [],
    this.inbox = const [],
    this.settings,
  });

  /// Database schema the data was written with.
  final int schemaVersion;
  final DateTime? exportedAt;
  final List<BackupCategory> categories;
  final List<BackupRule> recurrenceRules;
  final List<BackupException> recurrenceExceptions;
  final List<BackupTask> tasks;
  final List<BackupTodo> todos;
  final List<BackupSession> sessions;
  final List<BackupInboxItem> inbox;

  /// Portable settings by preference key (`bool`, `int`, `String` or `List<String>`); `null` if the backup has none.
  final Map<String, Object>? settings;

  BackupData copyWith({DateTime? exportedAt, Map<String, Object>? settings}) => BackupData(
    schemaVersion: schemaVersion,
    exportedAt: exportedAt ?? this.exportedAt,
    categories: categories,
    recurrenceRules: recurrenceRules,
    recurrenceExceptions: recurrenceExceptions,
    tasks: tasks,
    todos: todos,
    sessions: sessions,
    inbox: inbox,
    settings: settings ?? this.settings,
  );
}
