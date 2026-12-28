import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/core/services/focus_guard.dart';
import 'package:focused_task/core/utils/date_utils.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_request.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/task_form_screen.dart';

import '../helpers/fake_focus_guard.dart';
import 'pump_app.dart';

/// Opens each main screen on top of the started app.
final Map<String, Future<void> Function(WidgetTester tester, GoRouter router)> _screens = {
  'plan': (tester, router) async {},
  'focus': (tester, router) async => router.go(AppRoutes.focusFor(FocusRequest(DateTime.now().dateOnly))),
  'task form': (tester, router) async {
    unawaited(router.push(AppRoutes.taskForm, extra: busyRepository().task(1)));
  },
  'new task form': (tester, router) async {
    unawaited(router.push(AppRoutes.taskForm));
  },
  'statistics': (tester, router) async => router.go(AppRoutes.stats),
  'settings': (tester, router) async => router.go(AppRoutes.settings),
};

/// Scrolls the screen's vertical list page by page and runs [check] on each page.
Future<void> _onEveryPage(WidgetTester tester, Future<void> Function() check) async {
  await check();
  final scrollables = find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down);
  if (scrollables.evaluate().isEmpty) return;
  final position = tester.state<ScrollableState>(scrollables.first).position;
  expect(position.viewportDimension, greaterThan(48), reason: 'the list keeps some room');
  while (position.pixels < position.maxScrollExtent) {
    position.jumpTo((position.pixels + position.viewportDimension * 0.8).clamp(0, position.maxScrollExtent));
    await tester.pumpAndSettle();
    await check();
  }
}

void main() {
  for (final MapEntry(key: name, value: open) in _screens.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(timeout: const Timeout(Duration(seconds: 30)), '$name meets the accessibility guidelines (${brightness.name})', (tester) async {
        final semantics = tester.ensureSemantics();
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        final router = await pumpApp(tester);
        await open(tester, router);
        await tester.pumpAndSettle();

        await _onEveryPage(tester, () async {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        });
        semantics.dispose();
      });
    }

    // A small phone with twice the text size; an overflow fails the test.
    for (final locale in ['en', 'de']) {
      testWidgets(timeout: const Timeout(Duration(seconds: 30)), '$name fits 360 px with text scale 2.0 ($locale)', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        final router = await pumpApp(tester, size: const Size(360, 640), preferences: {'settings.locale': locale});
        await open(tester, router);
        await tester.pumpAndSettle();

        await _onEveryPage(tester, () async {});
      });
    }
  }

  // The app blocker exists on Android only, so it needs its own guard and settings.
  Future<void> openBlocker(WidgetTester tester, {Size size = const Size(400, 800), String locale = 'en'}) async {
    final guard = FakeFocusGuard(
      apps: const [LaunchableApp(packageName: 'com.example.social', name: 'A social network with a rather long name')],
      usageAccess: false,
      overlayAccess: false,
      dndAccess: false,
    );
    final router = await pumpApp(
      tester,
      size: size,
      focusGuard: guard,
      preferences: {'settings.locale': locale, 'settings.pause_on_background': false, 'settings.block_apps': true, 'settings.do_not_disturb': true},
    );
    router.go(AppRoutes.appBlocker);
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    testWidgets('app blocker meets the accessibility guidelines (${brightness.name})', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await openBlocker(tester);
      await _onEveryPage(tester, () async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
      semantics.dispose();
    });
  }

  for (final locale in ['en', 'de']) {
    testWidgets('app blocker fits 360 px with text scale 2.0 ($locale)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await openBlocker(tester, size: const Size(360, 640), locale: locale);
      await _onEveryPage(tester, () async {});
    });
  }

  testWidgets('the rollover sheet fits with text scale 2.0', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await pumpApp(tester, size: const Size(360, 640), preferences: {'settings.locale': 'de', 'settings.ask_to_move_unfinished': true});
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('the board and the focus layouts fit with text scale 2.0', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    final router = await pumpApp(tester, size: const Size(360, 640), preferences: {'settings.plan_view': 'board', 'settings.focus_minimal_layout': true});
    router.go(AppRoutes.focusFor(FocusRequest(DateTime.now().dateOnly)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a task is ticked with a labelled checkbox', (tester) async {
    final semantics = tester.ensureSemantics();
    final repository = busyRepository();
    await pumpApp(tester, repository: repository);

    final checkbox = find.bySemanticsLabel('Mark Write the quarterly report for the whole department as done');
    expect(tester.getSize(find.byType(Checkbox).first), const Size(48, 48));
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(repository.task(1).isCompleted, isTrue);
    expect(find.bySemanticsLabel('Mark Write the quarterly report for the whole department as not done'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('screen readers get the timers in whole minutes', (tester) async {
    final semantics = tester.ensureSemantics();
    final router = await pumpApp(tester);
    router.go(AppRoutes.focusFor(FocusRequest(DateTime.now().dateOnly)));
    await tester.pumpAndSettle();

    final remaining = find.bySemanticsLabel('Remaining 25 minutes');
    expect(remaining, findsOneWidget);
    expect(find.bySemanticsLabel('Session 0 minutes'), findsOneWidget);
    expect(tester.getSemantics(remaining), isNot(isSemantics(isLiveRegion: true)));
    semantics.dispose();
  });

  testWidgets('reduced motion switches pages without a transition', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    final router = await pumpApp(tester);

    unawaited(router.push(AppRoutes.taskForm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));

    expect(tester.getTopLeft(find.byType(TaskFormScreen)), Offset.zero);
    expect(find.byType(TaskFormScreen), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(TaskFormScreen)));
    expect(theme.splashFactory, NoSplash.splashFactory);
  });
}
