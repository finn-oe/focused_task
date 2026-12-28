import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/blocker/domain/blocker_settings.dart';
import 'package:focused_task/features/breaks/domain/interval_settings.dart';
import 'package:focused_task/features/goals/domain/focus_goal.dart';
import 'package:focused_task/features/sessions/domain/focus_session.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_notifier.dart';

import '../../helpers/fake_focus_guard.dart';
import '../../helpers/fake_notification_service.dart';
import '../../helpers/fake_target_alarm.dart';
import '../../helpers/fake_task_repository.dart';
import '../../helpers/task_builders.dart';

final _today = DateTime(2026, 11, 20);
const _blocker = BlockerSettings(blockApps: true, doNotDisturb: true, blockedPackages: {'com.example.social'});

/// Runs [body] in fake time with focus running on one task and the blocker set to [settings].
void _run(
  void Function(FakeAsync async, ProviderContainer container, FocusModeNotifier notifier, FakeTaskRepository repository, FakeFocusGuard guard) body, {
  BlockerSettings settings = _blocker,
  IntervalSettings intervals = IntervalSettings.off,
}) {
  fakeAsync((async) {
    final repository = FakeTaskRepository(
      tasks: [buildTask(title: 'Deep work', assignedDate: _today)],
    );
    final guard = FakeFocusGuard();
    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repository),
        focusSessionRepositoryProvider.overrideWithValue(repository),
        categoryRepositoryProvider.overrideWithValue(repository),
        recurrenceRepositoryProvider.overrideWithValue(repository),
        inboxRepositoryProvider.overrideWithValue(repository),
        targetAlarmProvider.overrideWithValue(FakeTargetAlarm()),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
        focusGoalProvider.overrideWithValue(FocusGoal.off),
        intervalSettingsProvider.overrideWithValue(intervals),
        appLocalizationsProvider.overrideWithValue(lookupAppLocalizations(const Locale('en'))),
        blockerSettingsProvider.overrideWithValue(settings),
        focusGuardProvider.overrideWithValue(guard),
      ],
    );
    final notifier = container.read(focusModeNotifierProvider.notifier);
    notifier.initializeForDay(_today);
    async.flushMicrotasks();
    body(async, container, notifier, repository, guard);
    container.dispose();
  }, initialTime: DateTime(2026, 11, 20, 9));
}

int _interruptions(FakeTaskRepository repository) => repository.sessions.fold(0, (sum, session) => sum + session.interruptions);

void main() {
  test('the blocker runs with the focus session: start, pause, resume, exit', () {
    _run((async, container, notifier, repository, guard) {
      expect(guard.blocking?.packages, ['com.example.social']);
      expect(guard.blocking?.notificationTitle, 'Focus active – Deep work');
      expect(guard.isDnd, isTrue);

      notifier.pauseSession();
      async.flushMicrotasks();
      expect(guard.blocking, isNull);
      expect(guard.isDnd, isFalse);

      notifier.resumeSession();
      async.flushMicrotasks();
      expect(guard.blocking, isNotNull);
      expect(guard.isDnd, isTrue);

      notifier.exitFocus();
      async.flushMicrotasks();
      expect(guard.blocking, isNull);
      expect(guard.isDnd, isFalse);
    });
  });

  test('completing the last task stops the blocker', () {
    _run((async, container, notifier, repository, guard) {
      guard.blocks = 1;
      notifier.completeCurrentTask();
      async.flushMicrotasks();
      expect(guard.blocking, isNull);
      expect(guard.isDnd, isFalse);
      expect(_interruptions(repository), 1);
    });
  });

  test('during a break nothing is blocked, but the service stays for the next interval', () {
    _run(intervals: const IntervalSettings(isEnabled: true, work: Duration(minutes: 1), autoStart: true), (async, container, notifier, repository, guard) {
      async.elapse(const Duration(minutes: 1, seconds: 2));
      expect(guard.blocking?.packages, isEmpty);
      expect(guard.isDnd, isFalse);

      async.elapse(IntervalSettings.defaultShortBreak);
      expect(guard.blocking?.packages, ['com.example.social']);
      expect(guard.isDnd, isTrue);
    });
  });

  test('each block counts as one interruption, and returning from it is not counted again', () {
    _run((async, container, notifier, repository, guard) {
      notifier.appLeft();
      async.elapse(const Duration(seconds: 10));
      guard.blocks = 2;
      async.elapse(FocusModeNotifier.heartbeatInterval);
      notifier.appReturned();
      async.flushMicrotasks();
      expect(_interruptions(repository), 2);

      // Without a block, leaving counts as before (#28).
      notifier.appLeft();
      async.elapse(const Duration(seconds: 10));
      notifier.appReturned();
      async.flushMicrotasks();
      expect(_interruptions(repository), 3);
    });
  });

  test('blocks not yet collected count on the session that ends', () {
    _run((async, container, notifier, repository, guard) {
      guard.blocks = 1;
      notifier.pauseSession();
      async.flushMicrotasks();
      expect(repository.sessions.single.interruptions, 1);
    });
  });

  test('switched off, the blocker is never started', () {
    _run(settings: BlockerSettings.off, (async, container, notifier, repository, guard) {
      expect(guard.blocking, isNull);
      expect(guard.isDnd, isFalse);
    });
  });

  test('Do Not Disturb works without blocked apps', () {
    _run(settings: const BlockerSettings(doNotDisturb: true), (async, container, notifier, repository, guard) {
      expect(guard.blocking, isNull);
      expect(guard.isDnd, isTrue);
    });
  });

  test('a blocker left over from a killed app is removed when sessions are recovered', () {
    _run((async, container, notifier, repository, guard) {
      notifier.exitFocus();
      async.flushMicrotasks();
      guard.isDnd = true;
      List<FocusSession>? sessions;
      notifier.loadRecoverableSessions().then((value) => sessions = value);
      async.flushMicrotasks();
      expect(sessions, isEmpty);
      expect(guard.blocking, isNull);
      expect(guard.isDnd, isFalse);
    });
  });

  test('recovery does not touch the blocker of the running session', () {
    _run((async, container, notifier, repository, guard) {
      notifier.loadRecoverableSessions();
      async.flushMicrotasks();
      expect(guard.blocking, isNotNull);
      expect(guard.isDnd, isTrue);
    });
  });
}
