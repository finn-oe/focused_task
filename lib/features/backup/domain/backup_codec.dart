import 'dart:convert';

import 'package:focused_task/features/backup/domain/backup_data.dart';

/// Why a file can't be imported.
enum BackupError {
  /// Not a Focused Task backup, or damaged.
  invalid,

  /// Written by a newer version of the app.
  newerVersion,
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.error, [this.detail = '']);

  final BackupError error;
  final String detail;

  @override
  String toString() => 'BackupFormatException(${error.name}: $detail)';
}

/// The JSON format of a backup.
///
/// Instants are ISO-8601 with the local offset. Calendar dates are written the same way (at local midnight) and read
/// back as the same calendar date in any time zone.
abstract final class BackupCodec {
  static const format = 'focused_task.backup';
  static const version = 1;

  static String encode(BackupData data) {
    String? time(DateTime? value) => value == null ? null : _encodeTime(value);
    return const JsonEncoder.withIndent(' ').convert({
      'format': format,
      'version': version,
      'schemaVersion': data.schemaVersion,
      'exportedAt': time(data.exportedAt),
      'tasks': [
        for (final t in data.tasks)
          {
            'id': t.id,
            'title': t.title,
            'description': t.description,
            'assignedDate': time(t.assignedDate),
            'sortOrder': t.sortOrder,
            'isCompleted': t.isCompleted,
            'priority': t.priority,
            'timeSpent': t.timeSpent,
            'targetDurationMinutes': t.targetDurationMinutes,
            'categoryId': t.categoryId,
            'startMinute': t.startMinute,
            'dueDate': time(t.dueDate),
            'dueMinute': t.dueMinute,
            'reminderMinutes': t.reminderMinutes,
            'reminderOff': t.reminderOff,
            'recurrenceId': t.recurrenceId,
            'occurrenceDate': time(t.occurrenceDate),
          },
      ],
      'todos': [
        for (final t in data.todos) {'id': t.id, 'taskId': t.taskId, 'title': t.title, 'isCompleted': t.isCompleted, 'sortOrder': t.sortOrder},
      ],
      'sessions': [
        for (final s in data.sessions)
          {
            'id': s.id,
            'taskId': s.taskId,
            'kind': s.kind,
            'startedAt': time(s.startedAt),
            'endedAt': time(s.endedAt),
            'lastSeenAt': time(s.lastSeenAt),
            'endReason': s.endReason,
            'interruptions': s.interruptions,
          },
      ],
      'categories': [
        for (final c in data.categories) {'id': c.id, 'name': c.name, 'color': c.color, 'icon': c.icon, 'sortOrder': c.sortOrder, 'archived': c.archived},
      ],
      'recurrenceRules': [
        for (final r in data.recurrenceRules)
          {
            'id': r.id,
            'title': r.title,
            'description': r.description,
            'targetDurationMinutes': r.targetDurationMinutes,
            'priority': r.priority,
            'categoryId': r.categoryId,
            'todosJson': r.todosJson,
            'frequency': r.frequency,
            'intervalDays': r.intervalDays,
            'weekdaysMask': r.weekdaysMask,
            'monthDay': r.monthDay,
            'startDate': time(r.startDate),
            'endDate': time(r.endDate),
            'startMinute': r.startMinute,
            'dueOffsetDays': r.dueOffsetDays,
            'dueMinute': r.dueMinute,
            'reminderMinutes': r.reminderMinutes,
            'reminderOff': r.reminderOff,
          },
      ],
      'recurrenceExceptions': [
        for (final e in data.recurrenceExceptions) {'ruleId': e.ruleId, 'date': time(e.date)},
      ],
      'inbox': [
        for (final i in data.inbox) {'id': i.id, 'text': i.content, 'createdAt': time(i.createdAt), 'sessionId': i.sessionId, 'resolvedAt': time(i.resolvedAt)},
      ],
      'settings': data.settings,
    });
  }

  /// Reads a backup written by this or an older version of the app; throws [BackupFormatException].
  ///
  /// References to rows that don't exist are resolved like the database would (cleared, or the row is dropped), so
  /// tracked time is never rejected because of them. Everything else that the database couldn't hold is an error.
  static BackupData decode(String content, {required int maxSchemaVersion}) {
    final Object? json;
    try {
      // A byte order mark is added by some editors.
      json = jsonDecode(content.startsWith('\u{feff}') ? content.substring(1) : content);
    } on FormatException catch (error) {
      throw BackupFormatException(BackupError.invalid, error.message);
    }
    if (json is! Map<String, Object?> || json['format'] != format) {
      throw const BackupFormatException(BackupError.invalid, 'not a Focused Task backup');
    }
    final root = _Row(json);
    final fileVersion = root.integer('version');
    final schemaVersion = root.integer('schemaVersion');
    if (fileVersion > version || schemaVersion > maxSchemaVersion) {
      throw BackupFormatException(BackupError.newerVersion, 'version $fileVersion, schema $schemaVersion');
    }
    if (fileVersion < 1 || schemaVersion < 1) {
      throw const BackupFormatException(BackupError.invalid, 'unknown version');
    }

    final categories = [
      for (final row in root.rows('categories'))
        BackupCategory(
          id: row.integer('id'),
          name: row.string('name'),
          color: row.integer('color'),
          icon: row.optionalString('icon'),
          sortOrder: row.string('sortOrder'),
          archived: row.flag('archived'),
        ),
    ];
    _unique(categories.map((c) => c.id), 'category id');
    _unique(categories.map((c) => c.name), 'category name');
    final categoryIds = {for (final c in categories) c.id};
    int? category(int? id) => categoryIds.contains(id) ? id : null;

    final rules = [
      for (final row in root.rows('recurrenceRules'))
        BackupRule(
          id: row.integer('id'),
          title: row.string('title'),
          description: row.optionalString('description'),
          targetDurationMinutes: row.optionalInteger('targetDurationMinutes'),
          priority: row.optionalInteger('priority') ?? 0,
          categoryId: category(row.optionalInteger('categoryId')),
          todosJson: _jsonList(row.optionalString('todosJson') ?? '[]'),
          frequency: row.string('frequency'),
          intervalDays: row.optionalInteger('intervalDays'),
          weekdaysMask: row.optionalInteger('weekdaysMask'),
          monthDay: row.optionalInteger('monthDay'),
          startDate: row.date('startDate'),
          endDate: row.optionalDate('endDate'),
          startMinute: row.optionalInteger('startMinute'),
          dueOffsetDays: row.optionalInteger('dueOffsetDays'),
          dueMinute: row.optionalInteger('dueMinute'),
          reminderMinutes: row.optionalInteger('reminderMinutes'),
          reminderOff: row.flag('reminderOff'),
        ),
    ];
    _unique(rules.map((r) => r.id), 'recurrence rule id');
    final ruleIds = {for (final r in rules) r.id};

    final exceptions = [
      for (final row in root.rows('recurrenceExceptions'))
        if (ruleIds.contains(row.integer('ruleId'))) BackupException(ruleId: row.integer('ruleId'), date: row.date('date')),
    ];
    _unique(exceptions.map((e) => (e.ruleId, e.date)), 'recurrence exception');

    final tasks = [
      for (final row in root.rows('tasks'))
        () {
          final ruleId = row.optionalInteger('recurrenceId');
          return BackupTask(
            id: row.integer('id'),
            title: row.string('title'),
            description: row.optionalString('description'),
            assignedDate: row.date('assignedDate'),
            sortOrder: row.string('sortOrder'),
            isCompleted: row.flag('isCompleted'),
            priority: row.optionalInteger('priority') ?? 0,
            timeSpent: row.optionalInteger('timeSpent') ?? 0,
            targetDurationMinutes: row.optionalInteger('targetDurationMinutes'),
            categoryId: category(row.optionalInteger('categoryId')),
            startMinute: row.optionalInteger('startMinute'),
            dueDate: row.optionalDate('dueDate'),
            dueMinute: row.optionalInteger('dueMinute'),
            reminderMinutes: row.optionalInteger('reminderMinutes'),
            reminderOff: row.flag('reminderOff'),
            recurrenceId: ruleIds.contains(ruleId) ? ruleId : null,
            occurrenceDate: row.optionalDate('occurrenceDate'),
          );
        }(),
    ];
    _unique(tasks.map((t) => t.id), 'task id');
    _unique([
      for (final t in tasks)
        if (t.recurrenceId != null && t.occurrenceDate != null) (t.recurrenceId, t.occurrenceDate),
    ], 'occurrence');
    final taskIds = {for (final t in tasks) t.id};

    final todos = [
      for (final row in root.rows('todos'))
        if (taskIds.contains(row.integer('taskId')))
          BackupTodo(id: row.integer('id'), taskId: row.integer('taskId'), title: row.string('title'), isCompleted: row.flag('isCompleted'), sortOrder: row.string('sortOrder')),
    ];
    _unique(todos.map((t) => t.id), 'sub-task id');

    final sessions = [
      for (final row in root.rows('sessions'))
        () {
          final taskId = row.optionalInteger('taskId');
          return BackupSession(
            id: row.integer('id'),
            taskId: taskIds.contains(taskId) ? taskId : null,
            kind: row.string('kind'),
            startedAt: row.instant('startedAt'),
            endedAt: row.optionalInstant('endedAt'),
            lastSeenAt: row.instant('lastSeenAt'),
            endReason: row.optionalString('endReason'),
            interruptions: row.optionalInteger('interruptions') ?? 0,
          );
        }(),
    ];
    _unique(sessions.map((s) => s.id), 'session id');
    final sessionIds = {for (final s in sessions) s.id};

    final inbox = [
      for (final row in root.rows('inbox'))
        () {
          final sessionId = row.optionalInteger('sessionId');
          return BackupInboxItem(
            id: row.integer('id'),
            content: row.string('text'),
            createdAt: row.instant('createdAt'),
            sessionId: sessionIds.contains(sessionId) ? sessionId : null,
            resolvedAt: row.optionalInstant('resolvedAt'),
          );
        }(),
    ];
    _unique(inbox.map((i) => i.id), 'inbox id');

    return BackupData(
      schemaVersion: schemaVersion,
      exportedAt: root.optionalInstant('exportedAt'),
      categories: categories,
      recurrenceRules: rules,
      recurrenceExceptions: exceptions,
      tasks: tasks,
      todos: todos,
      sessions: sessions,
      inbox: inbox,
      settings: _settings(json['settings']),
    );
  }

  static String _encodeTime(DateTime value) {
    final local = value.toLocal();
    final offset = local.timeZoneOffset;
    String two(int number) => number.toString().padLeft(2, '0');
    final minutes = offset.inMinutes.abs();
    return '${local.toIso8601String()}${offset.isNegative ? '-' : '+'}${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }

  static void _unique(Iterable<Object?> keys, String what) {
    final seen = <Object?>{};
    for (final key in keys) {
      if (!seen.add(key)) throw BackupFormatException(BackupError.invalid, 'duplicate $what');
    }
  }

  static String _jsonList(String value) {
    try {
      if (jsonDecode(value) is List) return value;
    } on FormatException {
      // Reported below.
    }
    throw const BackupFormatException(BackupError.invalid, 'todosJson is not a list');
  }

  static Map<String, Object>? _settings(Object? json) {
    if (json is! Map<String, Object?>) return null;
    return {
      for (final entry in json.entries)
        if (entry.value case final bool value)
          entry.key: value
        else if (entry.value case final int value)
          entry.key: value
        else if (entry.value case final String value)
          entry.key: value
        else if (entry.value case final List<Object?> value)
          entry.key: value.whereType<String>().toList(),
    };
  }
}

/// Typed access to one JSON object; a wrong or missing value is a [BackupFormatException].
class _Row {
  const _Row(this._json);

  final Map<String, Object?> _json;

  static final _midnight = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(T00:00(:00(\.0+)?)?)?(Z|[+-]\d{2}:?\d{2})?$');

  T _required<T>(String key, T? value) => value ?? (throw BackupFormatException(BackupError.invalid, 'missing $key'));

  T? _optional<T>(String key) {
    final value = _json[key];
    if (value == null) return null;
    if (value is T) return value as T;
    throw BackupFormatException(BackupError.invalid, 'wrong type of $key');
  }

  List<_Row> rows(String key) {
    final list = _required(key, _optional<List<Object?>>(key));
    return [for (final item in list) item is Map<String, Object?> ? _Row(item) : throw BackupFormatException(BackupError.invalid, 'wrong entry in $key')];
  }

  // JSON written by a browser has no separate integers, so whole numbers are accepted.
  int? optionalInteger(String key) {
    final value = _optional<num>(key);
    if (value == null) return null;
    if (value != value.truncate()) throw BackupFormatException(BackupError.invalid, 'wrong type of $key');
    return value.toInt();
  }

  int integer(String key) => _required(key, optionalInteger(key));

  String? optionalString(String key) => _optional<String>(key);

  String string(String key) => _required(key, optionalString(key));

  bool flag(String key) => _optional<bool>(key) ?? false;

  DateTime? optionalInstant(String key) {
    final value = optionalString(key);
    if (value == null) return null;
    return DateTime.tryParse(value)?.toLocal() ?? (throw BackupFormatException(BackupError.invalid, 'wrong date in $key'));
  }

  DateTime instant(String key) => _required(key, optionalInstant(key));

  /// A calendar date: midnight as written means that date here too, whatever the offset. Other times (a row stored in
  /// another time zone) keep their instant, like in the database.
  DateTime? optionalDate(String key) {
    final match = _midnight.firstMatch(optionalString(key) ?? '');
    if (match == null) return optionalInstant(key);
    return DateTime(int.parse(match.group(1)!), int.parse(match.group(2)!), int.parse(match.group(3)!));
  }

  DateTime date(String key) => _required(key, optionalDate(key));
}
