import 'package:focused_task/core/utils/date_utils.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';

/// Localized headers and values of the spreadsheets.
class CsvLabels {
  const CsvLabels({required this.taskHeaders, required this.sessionHeaders, required this.yes, required this.no, required this.focus, required this.breakTime});

  /// Date, title, description, completed, priority, category, target minutes, tracked minutes, start, due date,
  /// due time, sub-tasks done, sub-tasks.
  final List<String> taskHeaders;

  /// Day, start, end, duration minutes, task, type, category, interruptions.
  final List<String> sessionHeaders;
  final String yes;
  final String no;
  final String focus;
  final String breakTime;
}

/// `tasks.csv` and `sessions.csv`. With `;` as separator, decimals use a comma (as spreadsheets expect it then).
class CsvExport {
  const CsvExport({required this.labels, this.separator = ','});

  final CsvLabels labels;
  final String separator;

  String tasks(BackupData data) {
    final categories = {for (final category in data.categories) category.id: category.name};
    final todos = <int, List<BackupTodo>>{};
    for (final todo in data.todos) {
      todos.putIfAbsent(todo.taskId, () => []).add(todo);
    }
    final sorted = [...data.tasks]
      ..sort((a, b) {
        final byDay = a.assignedDate.compareTo(b.assignedDate);
        return byDay != 0 ? byDay : a.sortOrder.compareTo(b.sortOrder);
      });
    return _file(labels.taskHeaders, [
      for (final task in sorted)
        [
          task.assignedDate.isoDate,
          _text(task.title),
          _text(task.description ?? ''),
          task.isCompleted ? labels.yes : labels.no,
          '${task.priority}',
          _text(categories[task.categoryId] ?? ''),
          '${task.targetDurationMinutes ?? ''}',
          _minutes(Duration(milliseconds: task.timeSpent)),
          _minuteOfDay(task.startMinute),
          task.dueDate?.isoDate ?? '',
          _minuteOfDay(task.dueMinute),
          '${(todos[task.id] ?? const []).where((todo) => todo.isCompleted).length}',
          '${(todos[task.id] ?? const []).length}',
        ],
    ]);
  }

  /// One row per session and day: a session over midnight is split, so sums per day match the statistics.
  String sessions(BackupData data) {
    final categories = {for (final category in data.categories) category.id: category.name};
    final tasks = {for (final task in data.tasks) task.id: task};
    final sorted = [...data.sessions]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final rows = <List<String>>[];
    for (final session in sorted) {
      final task = tasks[session.taskId];
      final end = session.effectiveEnd;
      var from = session.startedAt;
      do {
        final midnight = from.nextDay;
        final to = end.isAfter(midnight) ? midnight : end;
        rows.add([
          from.isoDate,
          _time(from),
          _time(to),
          _minutes(to.difference(from)),
          _text(task?.title ?? ''),
          session.kind == 'break' ? labels.breakTime : labels.focus,
          _text(categories[task?.categoryId] ?? ''),
          // Counted once, on the day the session started.
          from == session.startedAt ? '${session.interruptions}' : '0',
        ]);
        from = to;
      } while (from.isBefore(end));
    }
    return _file(labels.sessionHeaders, rows);
  }

  /// With a byte order mark, so Excel reads it as UTF-8.
  String _file(List<String> headers, List<List<String>> rows) {
    return '\u{feff}${[headers, ...rows].map((row) => row.map(_cell).join(separator)).join('\r\n')}\r\n';
  }

  String _cell(String value) {
    final quote = value.contains(separator) || value.contains('"') || value.contains('\n') || value.contains('\r');
    return quote ? '"${value.replaceAll('"', '""')}"' : value;
  }

  /// Text typed by the user must not run as a spreadsheet formula.
  String _text(String value) => value.startsWith(RegExp('[=+\\-@\t\r]')) ? "'$value" : value;

  String _minutes(Duration duration) {
    final value = (duration.inSeconds / 60).toStringAsFixed(2);
    return separator == ';' ? value.replaceAll('.', ',') : value;
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _time(DateTime value) => '${_two(value.hour)}:${_two(value.minute)}:${_two(value.second)}';

  static String _minuteOfDay(int? minute) => minute == null ? '' : '${_two(minute ~/ 60)}:${_two(minute % 60)}';
}
