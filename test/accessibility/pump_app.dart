import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/core/services/focus_guard.dart';
import 'package:focused_task/core/utils/date_utils.dart';
import 'package:focused_task/features/categories/domain/task_category.dart';
import 'package:focused_task/features/tasks/domain/entities/task.dart';
import 'package:focused_task/main.dart';

import '../helpers/fake_notification_service.dart';
import '../helpers/fake_preferences.dart';
import '../helpers/fake_target_alarm.dart';
import '../helpers/fake_task_repository.dart';
import '../helpers/task_builders.dart';

/// Today's plan with everything a tile can show, plus an overdue task of yesterday's (for the banner).
FakeTaskRepository busyRepository() {
  final today = DateTime.now().dateOnly;
  return FakeTaskRepository(
    categories: const [TaskCategory(id: 1, name: 'Work and everything around it', colorIndex: 0, sortOrder: 'a0')],
    tasks: [
      buildTask(
        id: 1,
        title: 'Write the quarterly report for the whole department',
        description: 'Numbers, a summary and the outlook for next year.',
        assignedDate: today,
        targetDurationMinutes: 25,
        priority: TaskPriority.high,
        categoryId: 1,
        schedule: TaskSchedule(startMinute: 9 * 60, dueDate: today.addDays(1), dueMinute: 17 * 60),
        todos: const [
          TaskTodoEntity(id: 1, title: 'Collect the numbers from every team', isCompleted: true, sortOrder: 'a0'),
          TaskTodoEntity(id: 2, title: 'Draft', isCompleted: false, sortOrder: 'a1'),
        ],
      ),
      buildTask(id: 2, title: 'Water the plants', assignedDate: today, sortOrder: 'a1', isCompleted: true, timeSpent: 25 * 60 * 1000),
      buildTask(
        id: 3,
        title: 'Send the invoice',
        assignedDate: today.addDays(-1),
        schedule: TaskSchedule(dueDate: today.addDays(-1)),
      ),
    ],
  );
}

/// The real app (theme, router, navigation shell) on fakes, at [size] in logical pixels.
Future<GoRouter> pumpApp(
  WidgetTester tester, {
  FakeTaskRepository? repository,
  Size size = const Size(400, 800),
  Map<String, Object> preferences = const {},
  FocusGuard focusGuard = const NoFocusGuard(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  // wakelock_plus has no implementation in widget tests.
  tester.binding.defaultBinaryMessenger.setMockMessageHandler(
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
  );

  final fake = repository ?? busyRepository();
  final container = ProviderContainer(
    overrides: [
      taskRepositoryProvider.overrideWithValue(fake),
      focusSessionRepositoryProvider.overrideWithValue(fake),
      categoryRepositoryProvider.overrideWithValue(fake),
      recurrenceRepositoryProvider.overrideWithValue(fake),
      inboxRepositoryProvider.overrideWithValue(fake),
      sharedPreferencesProvider.overrideWithValue(
        await fakePreferences({'settings.locale': 'en', 'settings.enable_wakelock': false, 'settings.ask_to_move_unfinished': false, ...preferences}),
      ),
      targetAlarmProvider.overrideWithValue(FakeTargetAlarm()),
      notificationServiceProvider.overrideWithValue(FakeNotificationService()),
      focusGuardProvider.overrideWithValue(focusGuard),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const FocusedTaskApp()));
  await tester.pumpAndSettle();
  return container.read(appRouterProvider);
}
