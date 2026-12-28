import 'package:focused_task/core/utils/fractional_indexer.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';

/// What a merge changes: rows to insert (with their final ids) and existing rows to update.
class MergeDelta {
  const MergeDelta({required this.insert, this.updatedTasks = const [], this.updatedSessions = const [], this.skippedTasks = 0});

  final BackupData insert;
  final List<BackupTask> updatedTasks;
  final List<BackupSession> updatedSessions;

  /// Tasks of the backup that exist already.
  final int skippedTasks;
}

/// Adds what a backup has and the database doesn't, without counting any tracked time twice.
///
/// Existing rows win; they only gain sessions (and their time), and a running session that the backup knows the end of
/// is closed. A task exists already if it is the same occurrence of a recurring task, shares a focus session, or has
/// the same title on the same day.
class MergePlanner {
  const MergePlanner();

  MergeDelta plan(BackupData existing, BackupData incoming) {
    final categories = <BackupCategory>[];
    final categoryIds = _mergeCategories(existing, incoming, categories);
    final rules = <BackupRule>[];
    final ruleIds = _mergeRules(existing, incoming, categoryIds, rules);

    final matched = _matchTasks(existing, incoming, ruleIds);
    final newTasks = <int, BackupTask>{};
    final taskIds = <int, int>{...matched};
    _addTasks(existing, incoming, matched, categoryIds, ruleIds, newTasks, taskIds);

    final todoIds = _Ids(existing.todos.map((t) => t.id));
    final todos = [
      for (final todo in incoming.todos)
        if (!matched.containsKey(todo.taskId) && taskIds[todo.taskId] != null) todo.copyWith(id: todoIds.take(todo.id), taskId: taskIds[todo.taskId]),
    ];

    final sessions = _mergeSessions(existing, incoming, taskIds, newTasks.keys.toSet());

    final updatedTasks = <BackupTask>[];
    final existingTasks = {for (final task in existing.tasks) task.id: task};
    for (final entry in sessions.timeChanges.entries) {
      int total(BackupTask task) => (task.timeSpent + entry.value).clamp(0, double.maxFinite.toInt());
      if (newTasks[entry.key] case final task?) {
        newTasks[entry.key] = task.copyWith(timeSpent: total(task));
      } else if (existingTasks[entry.key] case final task? when entry.value != 0) {
        updatedTasks.add(task.copyWith(timeSpent: total(task)));
      }
    }

    final exceptionKeys = {for (final e in existing.recurrenceExceptions) (e.ruleId, e.date)};
    final exceptions = [
      for (final exception in incoming.recurrenceExceptions)
        if (ruleIds[exception.ruleId] case final ruleId? when exceptionKeys.add((ruleId, exception.date))) BackupException(ruleId: ruleId, date: exception.date),
    ];

    final inboxKeys = {for (final item in existing.inbox) (item.content, item.createdAt)};
    final inboxIds = _Ids(existing.inbox.map((i) => i.id));
    final inbox = [
      for (final item in incoming.inbox)
        if (!inboxKeys.contains((item.content, item.createdAt))) item.copyWith(id: inboxIds.take(item.id), relink: true, sessionId: sessions.ids[item.sessionId]),
    ];

    return MergeDelta(
      insert: BackupData(
        schemaVersion: existing.schemaVersion,
        categories: categories,
        recurrenceRules: rules,
        recurrenceExceptions: exceptions,
        tasks: newTasks.values.toList(),
        todos: todos,
        sessions: sessions.inserted,
        inbox: inbox,
      ),
      updatedTasks: updatedTasks,
      updatedSessions: sessions.updated,
      skippedTasks: matched.length,
    );
  }

  /// Categories by name. New ones go after the existing ones. Returns the final id of every incoming category.
  Map<int, int> _mergeCategories(BackupData existing, BackupData incoming, List<BackupCategory> added) {
    final byName = {for (final category in existing.categories) category.name: category.id};
    final ids = _Ids(existing.categories.map((c) => c.id));
    String? last = existing.categories.map((c) => c.sortOrder).fold<String?>(null, _later);
    final result = <int, int>{};
    for (final category in [...incoming.categories]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))) {
      var id = byName[category.name];
      if (id == null) {
        id = ids.take(category.id);
        last = FractionalIndexer.between(last, null);
        added.add(category.copyWith(id: id, sortOrder: last));
      }
      result[category.id] = id;
    }
    return result;
  }

  Map<int, int> _mergeRules(BackupData existing, BackupData incoming, Map<int, int> categoryIds, List<BackupRule> added) {
    Object key(BackupRule rule) => (rule.title, rule.frequency, rule.intervalDays, rule.weekdaysMask, rule.monthDay, rule.startDate);
    final free = <Object, List<int>>{};
    for (final rule in existing.recurrenceRules) {
      free.putIfAbsent(key(rule), () => []).add(rule.id);
    }
    final ids = _Ids(existing.recurrenceRules.map((r) => r.id));
    final result = <int, int>{};
    for (final rule in incoming.recurrenceRules) {
      final candidates = free[key(rule)];
      if (candidates != null && candidates.isNotEmpty) {
        final id = candidates.contains(rule.id) ? rule.id : candidates.first;
        candidates.remove(id);
        result[rule.id] = id;
      } else {
        final id = result[rule.id] = ids.take(rule.id);
        final categoryId = categoryIds[rule.categoryId];
        added.add(rule.copyWith(id: id, categoryId: categoryId, clearCategoryId: categoryId == null));
      }
    }
    return result;
  }

  /// Incoming task id → id of the existing task it is. Each existing task is matched at most once.
  Map<int, int> _matchTasks(BackupData existing, BackupData incoming, Map<int, int> ruleIds) {
    final result = <int, int>{};
    final taken = <int>{};
    final existingTasks = {for (final task in existing.tasks) task.id: task};

    void match(Iterable<int> Function(BackupTask task) candidates) {
      // Tasks with the same id first, so that of two equal ones each finds its own.
      for (final sameIdOnly in [true, false]) {
        for (final task in incoming.tasks) {
          if (result.containsKey(task.id)) continue;
          for (final id in candidates(task)) {
            if (taken.contains(id) || (sameIdOnly && id != task.id)) continue;
            result[task.id] = id;
            taken.add(id);
            break;
          }
        }
      }
    }

    // The same occurrence of a recurring task.
    final occurrences = {
      for (final task in existing.tasks)
        if (task.recurrenceId != null && task.occurrenceDate != null) (task.recurrenceId!, task.occurrenceDate!): task.id,
    };
    match((task) => [?occurrences[(ruleIds[task.recurrenceId], task.occurrenceDate)]]);

    // A shared session: the same task, also when it was renamed or moved meanwhile.
    final sessions = <Object, List<BackupSession>>{};
    for (final session in existing.sessions) {
      if (session.taskId != null) sessions.putIfAbsent(_sessionKey(session), () => []).add(session);
    }
    final incomingSessions = <int, List<BackupSession>>{};
    for (final session in incoming.sessions) {
      if (session.taskId case final taskId?) incomingSessions.putIfAbsent(taskId, () => []).add(session);
    }
    match(
      (task) => [
        for (final session in incomingSessions[task.id] ?? const <BackupSession>[])
          for (final other in sessions[_sessionKey(session)] ?? const <BackupSession>[])
            // The key alone may belong to another task (ids differ between devices, times entered by hand all start at
            // noon, two timer sessions can start within the same second). So a manual entry also needs the same title,
            // and a timer session the same end.
            if (_isManual(session) ? existingTasks[other.taskId]?.title == task.title : _endsAlike(session, other)) other.taskId!,
      ],
    );

    // The same title on the same day.
    final byDay = <Object, List<int>>{};
    for (final task in existing.tasks) {
      byDay.putIfAbsent((task.title, task.assignedDate), () => []).add(task.id);
    }
    match((task) => byDay[(task.title, task.assignedDate)] ?? const []);
    return result;
  }

  void _addTasks(
    BackupData existing,
    BackupData incoming,
    Map<int, int> matched,
    Map<int, int> categoryIds,
    Map<int, int> ruleIds,
    Map<int, BackupTask> added,
    Map<int, int> taskIds,
  ) {
    final ids = _Ids(existing.tasks.map((t) => t.id));
    final lastOfDay = <DateTime, String>{};
    for (final task in existing.tasks) {
      lastOfDay[task.assignedDate] = _later(lastOfDay[task.assignedDate], task.sortOrder);
    }
    final occurrences = {
      for (final task in existing.tasks)
        if (task.recurrenceId != null) (task.recurrenceId, task.occurrenceDate),
    };
    for (final task in [...incoming.tasks]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))) {
      if (matched.containsKey(task.id)) continue;
      final id = taskIds[task.id] = ids.take(task.id);
      final sortOrder = lastOfDay[task.assignedDate] = FractionalIndexer.between(lastOfDay[task.assignedDate], null);
      var ruleId = ruleIds[task.recurrenceId];
      // One task per rule and day; a second one stays as a one-off task.
      if (ruleId != null && !occurrences.add((ruleId, task.occurrenceDate))) ruleId = null;
      added[id] = task.copyWith(id: id, sortOrder: sortOrder, relink: true, categoryId: categoryIds[task.categoryId], recurrenceId: ruleId);
    }
  }

  _Sessions _mergeSessions(BackupData existing, BackupData incoming, Map<int, int> taskIds, Set<int> newTaskIds) {
    final result = _Sessions();
    final ids = _Ids(existing.sessions.map((s) => s.id));
    final free = <Object, List<BackupSession>>{};
    for (final session in existing.sessions) {
      free.putIfAbsent(_sessionKey(session), () => []).add(session);
    }
    var hasOpen = existing.sessions.any((s) => s.isOpen);
    final openInserted = <BackupSession>[];

    void count(int? taskId, Duration time) {
      if (taskId != null && time != Duration.zero) result.timeChanges[taskId] = (result.timeChanges[taskId] ?? 0) + time.inMilliseconds;
    }

    for (final session in [...incoming.sessions]..sort((a, b) => a.startedAt.compareTo(b.startedAt))) {
      final taskId = taskIds[session.taskId];
      final candidates = [
        for (final other in free[_sessionKey(session)] ?? const <BackupSession>[])
          if (_mayBeSame(session, taskId, other)) other,
      ];
      if (candidates.isEmpty) {
        final added = session.copyWith(id: ids.take(session.id), relink: true, taskId: taskId);
        result.ids[session.id] = added.id;
        if (added.isOpen) {
          openInserted.add(added);
          continue;
        }
        result.inserted.add(added);
        // The total of a new task contains its sessions already.
        if (!newTaskIds.contains(taskId)) count(taskId, added.trackedTime);
        continue;
      }

      final other = candidates.firstWhere((s) => s.taskId == taskId, orElse: () => candidates.first);
      free[_sessionKey(session)]!.remove(other);
      result.ids[session.id] = other.id;
      final closes = other.isOpen && !session.isOpen;
      final attaches = other.taskId == null && taskId != null;
      final merged = other.copyWith(
        relink: true,
        taskId: attaches ? taskId : other.taskId,
        endedAt: closes ? session.endedAt : null,
        lastSeenAt: closes ? session.lastSeenAt : null,
        endReason: closes ? session.endReason : null,
        interruptions: session.interruptions > other.interruptions ? session.interruptions : other.interruptions,
      );
      if (closes || attaches || merged.interruptions != other.interruptions) result.updated.add(merged);
      if (merged.taskId != null && !newTaskIds.contains(merged.taskId)) {
        count(merged.taskId, merged.trackedTime - (other.taskId == merged.taskId ? other.trackedTime : Duration.zero));
      }
      // The time is already counted for another task, so a new task must not count it again.
      if (newTaskIds.contains(taskId) && merged.taskId != taskId) count(taskId, -session.trackedTime);
    }

    // At most one session is open: further ones of the backup end at their last heartbeat, like after a crash.
    for (final (index, session) in openInserted.indexed) {
      if (!hasOpen && index == openInserted.length - 1) {
        hasOpen = true;
        result.inserted.add(session);
        continue;
      }
      final closed = session.copyWith(endedAt: session.effectiveEnd, endReason: 'recovered');
      result.inserted.add(closed);
      // An open session is not part of any total yet.
      count(closed.taskId, closed.trackedTime);
    }
    return result;
  }

  /// Whether two sessions with the same key can be one. Without the same task, a manual entry never is (unless the
  /// backup has lost its task), and a timer session only if it also ends alike.
  static bool _mayBeSame(BackupSession session, int? taskId, BackupSession other) {
    if (other.taskId == taskId || session.taskId == null) return true;
    return !_isManual(session) && _endsAlike(session, other);
  }

  static bool _endsAlike(BackupSession a, BackupSession b) => a.isOpen || b.isOpen || a.endedAt == b.endedAt;

  static bool _isManual(BackupSession session) => session.endReason == 'manual' || session.endReason == 'migrated';

  /// What identifies a session. Timer sessions never overlap, so their start is enough.
  static Object _sessionKey(BackupSession session) => (session.kind, session.startedAt, _isManual(session) ? session.endedAt : null);

  static String _later(String? a, String b) => a == null || b.compareTo(a) > 0 ? b : a;
}

class _Sessions {
  final inserted = <BackupSession>[];
  final updated = <BackupSession>[];

  /// Incoming session id → final id.
  final ids = <int, int>{};

  /// Task id → milliseconds to add to its total.
  final timeChanges = <int, int>{};
}

/// Keeps an id if it is free, otherwise takes the next one.
class _Ids {
  _Ids(Iterable<int> used) : _used = used.toSet();

  final Set<int> _used;
  late int _next = _used.fold(0, (max, id) => id > max ? id : max);

  int take(int preferred) {
    var id = preferred;
    if (id <= 0 || _used.contains(id)) {
      do {
        id = ++_next;
      } while (_used.contains(id));
    }
    _used.add(id);
    if (id > _next) _next = id;
    return id;
  }
}
