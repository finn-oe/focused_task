import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/features/sessions/domain/focus_session.dart';

import 'desktop_test_app.dart';

final _desktop = TargetPlatformVariant.only(TargetPlatform.windows);

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key, {LogicalKeyboardKey? modifier, String? character}) async {
  if (modifier != null) await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key, character: character);
  if (modifier != null) await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Space pauses and resumes', (tester) async {
    final app = await DesktopTestApp.start(tester);
    expect(app.isRunning(1), isTrue);

    await _press(tester, LogicalKeyboardKey.space);
    expect(find.text('Resume Focus'), findsOneWidget);
    expect(app.isRunning(1), isFalse);

    await _press(tester, LogicalKeyboardKey.space);
    expect(find.text('First'), findsOneWidget);
    expect(app.isRunning(1), isTrue);
  }, variant: _desktop);

  testWidgets('Ctrl+Enter and Cmd+Enter complete the current task', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await _press(tester, LogicalKeyboardKey.enter, modifier: LogicalKeyboardKey.controlLeft);
    expect(app.repository.task(1).isCompleted, isTrue);
    expect(app.isRunning(2), isTrue);

    await _press(tester, LogicalKeyboardKey.enter, modifier: LogicalKeyboardKey.metaLeft);
    expect(app.repository.task(2).isCompleted, isTrue);
    expect(find.text('finished screen'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('Enter alone does not complete', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await _press(tester, LogicalKeyboardKey.enter);

    expect(app.repository.task(1).isCompleted, isFalse);
  }, variant: _desktop);

  testWidgets('S skips to the next task', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await _press(tester, LogicalKeyboardKey.keyS, character: 's');

    expect(app.isRunning(2), isTrue);
    expect(app.repository.sessions.first.endReason, EndReason.skipped);
  }, variant: _desktop);

  testWidgets('Esc asks before it leaves focus', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Exit focus?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(app.isRunning(1), isTrue);

    await _press(tester, LogicalKeyboardKey.escape);
    await tester.tap(find.widgetWithText(FilledButton, 'Exit Focus').last);
    await tester.pumpAndSettle();
    expect(find.text('plan screen'), findsOneWidget);
    expect(app.isRunning(1), isFalse);
  }, variant: _desktop);

  testWidgets('? and the app bar button list the shortcuts', (tester) async {
    await DesktopTestApp.start(tester);

    await _press(tester, LogicalKeyboardKey.slash, character: '?');
    expect(find.text('Keyboard shortcuts'), findsOneWidget);
    expect(find.text('Ctrl + Enter'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keyboard shortcuts'));
    await tester.pumpAndSettle();
    expect(find.text('Space'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('keys typed into a text field stay there; Esc leaves the field first', (tester) async {
    final app = await DesktopTestApp.start(tester);
    final field = find.byKey(const Key('focusParkThought'));
    await tester.tap(field);
    await tester.pumpAndSettle();

    await _press(tester, LogicalKeyboardKey.space, character: ' ');
    await _press(tester, LogicalKeyboardKey.keyS, character: 's');
    await _press(tester, LogicalKeyboardKey.slash, character: '?');
    expect(app.isRunning(1), isTrue);
    expect(find.text('Keyboard shortcuts'), findsNothing);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Exit focus?'), findsNothing);

    // The shortcuts work again once the field is left.
    await _press(tester, LogicalKeyboardKey.space);
    expect(app.isRunning(1), isFalse);
  }, variant: _desktop);

  testWidgets('Space on a focused button presses that button instead of pausing', (tester) async {
    final app = await DesktopTestApp.start(tester);
    Focus.of(tester.element(find.text('Skip'))).requestFocus();
    await tester.pump();

    await _press(tester, LogicalKeyboardKey.space);

    expect(find.text('Resume Focus'), findsNothing);
    expect(app.isRunning(2), isTrue, reason: 'the focused Skip button was activated');
  }, variant: _desktop);

  testWidgets('phones have no shortcuts and no desktop buttons', (tester) async {
    final app = await DesktopTestApp.start(tester);

    await _press(tester, LogicalKeyboardKey.space);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(app.isRunning(1), isTrue);
    expect(find.text('Exit focus?'), findsNothing);
    expect(find.byTooltip('Keyboard shortcuts'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
