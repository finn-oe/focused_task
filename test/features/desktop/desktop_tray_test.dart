import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/services/desktop_shell.dart';
import 'package:focused_task/features/sessions/domain/focus_session.dart';

import 'desktop_test_app.dart';

final _desktop = TargetPlatformVariant.only(TargetPlatform.windows);

void main() {
  testWidgets('offers to start focus when nothing runs, and starts it', (tester) async {
    final app = await DesktopTestApp.start(tester, location: '/plan');
    expect(app.shell.entry(TrayAction.toggleFocus).label, 'Start focus');
    expect(app.shell.entry(TrayAction.completeTask).enabled, isFalse);
    expect(app.shell.tooltip, 'Focused Task');

    await app.shell.choose(TrayAction.toggleFocus);
    await tester.pumpAndSettle();

    expect(app.shell.showCount, 1);
    expect(app.isRunning(1), isTrue);
    expect(app.shell.entry(TrayAction.toggleFocus).label, 'Pause focus');
    expect(app.shell.entry(TrayAction.completeTask).enabled, isTrue);
  }, variant: _desktop);

  testWidgets('the tooltip follows the remaining time', (tester) async {
    final app = await DesktopTestApp.start(tester);
    expect(app.shell.tooltip, startsWith('First – '));
    expect(app.shell.tooltip, endsWith(' left'));
    final before = app.shell.tooltip;

    await tester.pump(const Duration(seconds: 2));

    expect(app.shell.tooltip, isNot(before));
  }, variant: _desktop);

  testWidgets('pauses and resumes', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await app.shell.choose(TrayAction.toggleFocus);
    await tester.pumpAndSettle();
    expect(app.isRunning(1), isFalse);
    expect(find.text('Resume Focus'), findsOneWidget);
    expect(app.shell.tooltip, 'First – paused');

    await app.shell.choose(TrayAction.toggleFocus);
    await tester.pumpAndSettle();
    expect(app.isRunning(1), isTrue);
    expect(find.text('First'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('completes the task, also from the pause screen', (tester) async {
    final app = await DesktopTestApp.start(tester);
    await app.shell.choose(TrayAction.toggleFocus);
    await tester.pumpAndSettle();

    await app.shell.choose(TrayAction.completeTask);
    await tester.pumpAndSettle();

    expect(app.repository.task(1).isCompleted, isTrue);
    expect(app.isRunning(2), isTrue);
    expect(find.text('Second'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('Quit ends the running session first', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await app.shell.choose(TrayAction.quit);
    await tester.pumpAndSettle();

    expect(app.shell.hasQuit, isTrue);
    expect(app.repository.sessions.single.endReason, EndReason.exited);
  }, variant: _desktop);
}
