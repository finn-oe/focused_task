import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/task_form_screen.dart';

import '../../../../accessibility/pump_app.dart';

const _size = Size(1400, 900);
const _report = 'Write the quarterly report for the whole department';

Finder get _pane => find.byKey(const Key('planTaskPane'));

Finder _inPane(Finder finder) => find.descendant(of: _pane, matching: finder);

Finder get _title => _inPane(find.widgetWithText(TextFormField, 'Title'));

Finder _tile(String title) => find.widgetWithText(ListTile, title);

void main() {
  testWidgets('1400 px: the form opens beside the list instead of on its own page', (tester) async {
    final router = await pumpApp(tester, size: _size);
    expect(find.text('Select a task to see and edit it here.'), findsOneWidget);
    expect(tester.getTopLeft(_pane).dx, greaterThan(tester.getTopRight(_tile(_report)).dx));

    await tester.tap(find.text('Water the plants'));
    await tester.pumpAndSettle();
    expect(_inPane(find.byType(TaskFormScreen)), findsOneWidget);
    expect(find.text('Start focus'), findsOneWidget, reason: 'the list stays');
    expect(router.routerDelegate.currentConfiguration.uri.path, AppRoutes.plan);

    await tester.enterText(_title, 'Water the flowers');
    await tester.tap(_inPane(find.byTooltip('Save Task')));
    await tester.pumpAndSettle();
    expect(_tile('Water the flowers'), findsOneWidget);
    expect(find.byType(TaskFormScreen), findsNothing);
  });

  testWidgets('a new task is added in the pane', (tester) async {
    await pumpApp(tester, size: _size);

    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();
    await tester.enterText(_title, 'Call Anna');
    await tester.tap(_inPane(find.byTooltip('Save Task')));
    await tester.pumpAndSettle();

    expect(_tile('Call Anna'), findsOneWidget);
  });

  testWidgets('unsaved changes: asks before another task or focus replaces them', (tester) async {
    await pumpApp(tester, size: _size);
    await tester.tap(find.text('Water the plants'));
    await tester.pumpAndSettle();
    await tester.enterText(_title, 'Changed');

    await tester.tap(find.text(_report));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Changed'), findsOneWidget);

    await tester.tap(find.text('Start focus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Changed'), findsOneWidget);

    await tester.tap(find.text(_report));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(_inPane(find.widgetWithText(TextFormField, _report)), findsOneWidget);
  });

  testWidgets('an untouched form follows the list and closes on another day', (tester) async {
    final repository = busyRepository();
    await pumpApp(tester, repository: repository, size: _size);
    await tester.tap(find.text('Water the plants'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();

    expect(find.byType(TaskFormScreen), findsNothing);
  });

  testWidgets('a task that leaves the list closes its untouched form', (tester) async {
    await pumpApp(tester, size: _size);
    await tester.tap(find.text('Water the plants'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(_pane));
    await container.read(planModeNotifierProvider.notifier).deleteTask(2);
    await tester.pumpAndSettle();

    expect(find.byType(TaskFormScreen), findsNothing);
  });

  testWidgets('narrowing the window keeps the open form; closing it shows the list', (tester) async {
    await pumpApp(tester, size: _size);
    await tester.tap(find.text('Water the plants'));
    await tester.pumpAndSettle();
    await tester.enterText(_title, 'Changed');

    tester.view.physicalSize = const Size(800, 900);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Changed'), findsOneWidget);
    expect(_tile(_report), findsNothing);

    await tester.tap(find.byKey(const Key('taskPaneClose')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(_tile(_report), findsOneWidget);
    expect(_pane, findsNothing);
  });
}
