import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/features/tasks/domain/entities/task.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_request.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_screen.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/pause_screen.dart';

import '../../helpers/fake_desktop_shell.dart';
import '../../helpers/fake_notification_service.dart';
import '../../helpers/fake_preferences.dart';
import '../../helpers/fake_target_alarm.dart';
import '../../helpers/fake_task_repository.dart';
import '../../helpers/localized_app.dart';
import '../../helpers/task_builders.dart';

/// Focus mode with its neighbours, the tray and a fake desktop shell.
class DesktopTestApp {
  DesktopTestApp._(this.repository, this.shell);

  final FakeTaskRepository repository;
  final FakeDesktopShell shell;

  static List<TaskEntity> twoTasks() => [
    buildTask(id: 1, title: 'First', assignedDate: DateTime.now(), sortOrder: 'a0', targetDurationMinutes: 25),
    buildTask(id: 2, title: 'Second', assignedDate: DateTime.now(), sortOrder: 'a1'),
  ];

  static Future<DesktopTestApp> start(WidgetTester tester, {List<TaskEntity>? tasks, String location = '/focus', Map<String, Object> preferences = const {}}) async {
    // wakelock_plus has no implementation in widget tests.
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
    );
    final app = DesktopTestApp._(FakeTaskRepository(tasks: tasks ?? twoTasks()), FakeDesktopShell());
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/focus',
          builder: (_, _) => FocusScreen(request: FocusRequest(DateTime.now())),
        ),
        GoRoute(path: '/pause', builder: (_, _) => const PauseScreen()),
        GoRoute(path: '/plan', builder: (_, _) => const Text('plan screen')),
        GoRoute(path: '/finished-for-today', builder: (_, _) => const Text('finished screen')),
        GoRoute(path: '/break', builder: (_, _) => const Text('break screen')),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(app.repository),
          focusSessionRepositoryProvider.overrideWithValue(app.repository),
          categoryRepositoryProvider.overrideWithValue(app.repository),
          recurrenceRepositoryProvider.overrideWithValue(app.repository),
          inboxRepositoryProvider.overrideWithValue(app.repository),
          targetAlarmProvider.overrideWithValue(FakeTargetAlarm()),
          sharedPreferencesProvider.overrideWithValue(await fakePreferences(preferences)),
          notificationServiceProvider.overrideWithValue(FakeNotificationService()),
          desktopShellProvider.overrideWithValue(app.shell),
          appRouterProvider.overrideWithValue(router),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            ref.listen(desktopTrayProvider, (_, _) {});
            return localizedRouterApp(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return app;
  }

  bool isRunning(int id) => repository.task(id).isRunning;
}
