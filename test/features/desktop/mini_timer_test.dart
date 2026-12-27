import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'desktop_test_app.dart';

final _desktop = TargetPlatformVariant.only(TargetPlatform.windows);

Future<DesktopTestApp> _startMini(WidgetTester tester) async {
  final app = await DesktopTestApp.start(tester);
  await tester.tap(find.byTooltip('Mini timer'));
  // The fake shell doesn't resize the window, so the test does.
  tester.view.physicalSize = const Size(320, 120);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('shows task and timer in 320×120 and pauses in place', (tester) async {
    final app = await _startMini(tester);
    expect(app.shell.isMini, isTrue);
    expect(find.text('First'), findsOneWidget);
    expect(find.byKey(const Key('focusMiniTimer')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(app.isRunning(1), isFalse);
    expect(app.shell.isMini, isTrue);

    await tester.tap(find.byTooltip('Resume'));
    await tester.pumpAndSettle();
    expect(app.isRunning(1), isTrue);
  }, variant: _desktop);

  testWidgets('the timer is read in whole minutes and fits with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _startMini(tester);

    expect(find.bySemanticsLabel(RegExp(r'Remaining \d+ minutes')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _desktop);

  testWidgets('dragging moves the window', (tester) async {
    final app = await _startMini(tester);

    await tester.drag(find.byKey(const Key('focusMiniTimer')), const Offset(30, 10));

    expect(app.shell.dragCount, 1);
  }, variant: _desktop);

  testWidgets('expanding restores the window; a paused timer goes to the pause screen', (tester) async {
    final app = await _startMini(tester);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back to the full window'));
    tester.view.reset();
    await tester.pumpAndSettle();

    expect(app.shell.isMini, isFalse);
    expect(find.text('Resume Focus'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('completing the last task restores the window before "finished for today"', (tester) async {
    final app = await _startMini(tester);
    await tester.tap(find.byTooltip('Complete Task'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);

    await tester.tap(find.byTooltip('Complete Task'));
    tester.view.reset();
    await tester.pumpAndSettle();

    expect(app.shell.isMini, isFalse);
    expect(find.text('finished screen'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('working in another app next to the mini timer is no distraction', (tester) async {
    final app = await _startMini(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 10));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(app.repository.sessions.single.interruptions, 0);
  }, variant: _desktop);

  testWidgets('switching away from the full window still counts', (tester) async {
    final app = await DesktopTestApp.start(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 10));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(app.repository.sessions.single.interruptions, 1);
  }, variant: _desktop);
}
