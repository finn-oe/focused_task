import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/backup/domain/backup_codec.dart';
import 'package:focused_task/features/backup/domain/backup_data.dart';
import 'package:focused_task/features/backup/presentation/backup_section.dart';

import '../../helpers/fake_backup_repository.dart';
import '../../helpers/fake_file_exchange.dart';
import '../../helpers/fake_preferences.dart';
import '../../helpers/fake_task_repository.dart';
import '../../helpers/localized_app.dart';

void main() {
  late FakeFileExchange files;
  late FakeBackupRepository repository;

  final task = BackupTask(id: 1, title: 'Mine', assignedDate: DateTime(2026, 1, 1), sortOrder: 'a0');
  final backup = BackupCodec.encode(
    BackupData(
      schemaVersion: 9,
      exportedAt: DateTime(2026, 1, 2),
      tasks: [BackupTask(id: 5, title: 'Theirs', assignedDate: DateTime(2026, 1, 1), sortOrder: 'a0')],
      settings: const {},
    ),
  );

  setUp(() {
    files = FakeFileExchange(pickedText: backup);
    repository = FakeBackupRepository(BackupData(schemaVersion: 9, tasks: [task]));
  });

  Future<void> pump(WidgetTester tester) async {
    final tasks = FakeTaskRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await fakePreferences()),
          fileExchangeProvider.overrideWithValue(files),
          backupRepositoryProvider.overrideWithValue(repository),
          taskRepositoryProvider.overrideWithValue(tasks),
          focusSessionRepositoryProvider.overrideWithValue(tasks),
          categoryRepositoryProvider.overrideWithValue(tasks),
          recurrenceRepositoryProvider.overrideWithValue(tasks),
          inboxRepositoryProvider.overrideWithValue(tasks),
        ],
        child: localizedApp(
          home: const Scaffold(body: SingleChildScrollView(child: BackupSection())),
        ),
      ),
    );
  }

  testWidgets('exports JSON and both CSV files', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('settingsExport')));
    await tester.pumpAndSettle();
    expect(find.text('Export finished'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settingsExportCsv')));
    await tester.pumpAndSettle();

    expect(files.saved.map((file) => file.name), [matches(r'^focused_task-backup-\d{4}-\d{2}-\d{2}\.json$'), 'tasks.csv', 'sessions.csv']);
    expect(files.saved.first.content, contains('"title": "Mine"'));
  });

  testWidgets('replacing asks for confirmation and cancelling keeps the data', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('settingsImport')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Contains 1 task and 0 sessions'), findsOneWidget);
    await tester.tap(find.text('Replace all'));
    await tester.pumpAndSettle();
    expect(find.text('Replace all data?'), findsOneWidget);
    expect(find.textContaining('1 task and 0 sessions on this device will be deleted'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.replaceCount, 0);

    await tester.tap(find.byKey(const Key('settingsImport')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace all'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Replace all'));
    await tester.pumpAndSettle();

    expect(repository.replaceCount, 1);
    expect(repository.data.tasks.single.title, 'Theirs');
    expect(find.text('Restored 1 task and 0 sessions.'), findsOneWidget);
  });

  testWidgets('merges without a second question', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('settingsImport')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();

    expect(repository.merged!.insert.tasks.single.title, 'Theirs');
    expect(repository.replaceCount, 0);
  });

  testWidgets('explains why a file can not be imported', (tester) async {
    files.pickedText = backup.replaceFirst('"schemaVersion": 9', '"schemaVersion": 99');
    await pump(tester);

    await tester.tap(find.byKey(const Key('settingsImport')));
    await tester.pumpAndSettle();
    expect(find.textContaining('newer version'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    files.pickedText = 'nonsense';
    await tester.tap(find.byKey(const Key('settingsImport')));
    await tester.pumpAndSettle();
    expect(find.textContaining('not a Focused Task backup'), findsOneWidget);
    expect(repository.replaceCount, 0);
  });

  testWidgets('offers the weekly backup only where folders work', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('settingsAutoBackup')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    files = FakeFileExchange(canWriteFolders: true, pickedFolder: '/backups');
    await pump(tester);
    await tester.tap(find.byKey(const Key('settingsAutoBackup')));
    await tester.pumpAndSettle();

    expect(find.text('Folder: /backups'), findsOneWidget);
    expect(files.written, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
}
