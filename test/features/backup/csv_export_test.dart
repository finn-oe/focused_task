import 'package:flutter_test/flutter_test.dart';

import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/domain/csv_export.dart';

void main() {
  const labels = CsvLabels(taskHeaders: ['date', 'title'], sessionHeaders: ['day', 'start'], yes: 'yes', no: 'no', focus: 'Focus', breakTime: 'Break');
  final data = BackupData(
    schemaVersion: 9,
    categories: const [BackupCategory(id: 1, name: 'Work', color: 0, sortOrder: 'a0')],
    tasks: [BackupTask(id: 1, title: '=SUM(A1), "x"', assignedDate: DateTime(2026, 1, 2), sortOrder: 'a0', categoryId: 1, timeSpent: 90000, startMinute: 545)],
    todos: const [
      BackupTodo(id: 1, taskId: 1, title: 'a', isCompleted: true, sortOrder: 'a0'),
      BackupTodo(id: 2, taskId: 1, title: 'b', sortOrder: 'a1'),
    ],
    sessions: [
      BackupSession(id: 1, taskId: 1, startedAt: DateTime(2026, 1, 2, 23, 50), endedAt: DateTime(2026, 1, 3, 0, 15), lastSeenAt: DateTime(2026, 1, 3, 0, 15), interruptions: 2),
    ],
  );

  List<String> lines(String csv) => csv.substring(1).trimRight().split('\r\n');

  test('tasks are quoted and can not run as formulas', () {
    final csv = const CsvExport(labels: labels).tasks(data);
    expect(csv, startsWith('\u{feff}'));
    expect(lines(csv), ['date,title', '2026-01-02,"\'=SUM(A1), ""x""",,no,0,Work,,1.50,09:05,,,1,2']);
  });

  test('a session over midnight gets a row per day; semicolons come with decimal commas', () {
    expect(lines(const CsvExport(labels: labels, separator: ';').sessions(data)), [
      'day;start',
      '2026-01-02;23:50:00;00:00:00;10,00;"\'=SUM(A1), ""x""";Focus;Work;2',
      '2026-01-03;00:00:00;00:15:00;15,00;"\'=SUM(A1), ""x""";Focus;Work;0',
    ]);
  });
}
