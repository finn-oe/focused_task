import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/core/services/focus_guard.dart';
import 'package:focused_task/main.dart';

import '../../accessibility/pump_app.dart';
import '../../helpers/fake_focus_guard.dart';

const _apps = [LaunchableApp(packageName: 'com.example.social', name: 'Social'), LaunchableApp(packageName: 'com.example.game', name: 'Game')];
const _noPause = {'settings.pause_on_background': false};
const _tile = Key('settingsAppBlocker');

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(FocusedTaskApp)));

Future<GoRouter> _openSettings(WidgetTester tester, FocusGuard guard, {Map<String, Object> preferences = _noPause}) async {
  final router = await pumpApp(tester, size: const Size(600, 1600), preferences: preferences, focusGuard: guard);
  router.go(AppRoutes.settings);
  await tester.pumpAndSettle();
  return router;
}

Future<void> _openBlocker(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.byKey(_tile), 200, scrollable: find.byType(Scrollable).last);
  await tester.tap(find.byKey(_tile));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('platforms without a blocker show none of it, also not by URL', (tester) async {
    final router = await _openSettings(tester, const NoFocusGuard());
    expect(find.byKey(_tile), findsNothing);
    expect(find.text('App blocker'), findsNothing);

    router.go(AppRoutes.appBlocker);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blockerEnabled')), findsNothing);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('the entry is disabled while focus pauses when minimized', (tester) async {
    await _openSettings(tester, FakeFocusGuard(), preferences: const {});
    await tester.scrollUntilVisible(find.byKey(_tile), 200, scrollable: find.byType(Scrollable).last);
    expect(tester.widget<ListTile>(find.byKey(_tile)).enabled, isFalse);
    expect(_container(tester).read(blockerSettingsProvider).blockApps, isFalse);
  });

  testWidgets('usage access is explained before it is asked for; declining changes nothing', (tester) async {
    final guard = FakeFocusGuard(apps: _apps, usageAccess: false);
    await _openSettings(tester, guard);
    await _openBlocker(tester);

    await tester.tap(find.byKey(const Key('blockerEnabled')));
    await tester.pumpAndSettle();
    expect(find.textContaining('never leaves your device'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(guard.openedSettings, isEmpty);
    expect(_container(tester).read(settingsNotifierProvider).blocker.blockApps, isFalse);

    await tester.tap(find.byKey(const Key('blockerEnabled')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();
    expect(guard.openedSettings, ['usage']);
    expect(_container(tester).read(settingsNotifierProvider).blocker.blockApps, isTrue);
  });

  testWidgets('pick apps with the search; Do Not Disturb asks for its access', (tester) async {
    final guard = FakeFocusGuard(apps: _apps, dndAccess: false, overlayAccess: false);
    await _openSettings(tester, guard);
    await _openBlocker(tester);
    await tester.tap(find.byKey(const Key('blockerEnabled')));
    await tester.pumpAndSettle();
    expect(find.text('Game'), findsOneWidget);
    expect(find.text('Display over other apps'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('blockerSearch')), 'soc');
    await tester.pumpAndSettle();
    expect(find.text('Game'), findsNothing);
    await tester.tap(find.byKey(const Key('blockerApp-com.example.social')));
    await tester.pumpAndSettle();
    expect(find.text('Blocked apps (1)'), findsOneWidget);
    expect(_container(tester).read(settingsNotifierProvider).blocker.blockedPackages, {'com.example.social'});

    await tester.tap(find.byKey(const Key('blockerDnd')));
    await tester.pumpAndSettle();
    expect(guard.openedSettings, ['dnd']);
  });
}
