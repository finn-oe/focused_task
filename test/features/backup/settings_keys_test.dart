import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/breaks/domain/interval_settings.dart';
import 'package:focused_task/features/reminders/domain/reminder_settings.dart';
import 'package:focused_task/features/settings/domain/settings_keys.dart';

import '../../helpers/fake_notification_service.dart';
import '../../helpers/fake_preferences.dart';
import '../../helpers/fake_task_repository.dart';

void main() {
  test('every setting the app writes is part of a backup, with its type', () async {
    final preferences = await fakePreferences();
    final providers = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        taskRepositoryProvider.overrideWithValue(FakeTaskRepository()),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
      ],
    );
    addTearDown(providers.dispose);
    final settings = providers.read(settingsNotifierProvider.notifier);

    await settings.setThemeMode(ThemeMode.dark);
    await settings.setLocale(const Locale('de'));
    await settings.setAutoCleanupEnabled(true);
    await settings.setRetentionDays(10);
    await settings.setPauseOnBackground(false);
    await settings.setEnableWakelock(true);
    await settings.setAskToMoveUnfinished(false);
    await settings.setDailyGoal(const Duration(hours: 1));
    await settings.setWorkingDay(DateTime.sunday, true);
    await settings.setIntervals(IntervalSettings.off);
    await settings.setFocusMinimalLayout(true);
    await settings.setCollapseCompleted(true);
    await settings.setReminders(ReminderSettings.defaults);

    final written = preferences.getKeys().difference({'settings.notifications_asked', 'settings.notifications_denied'});
    expect(written, SettingsKeys.portable.keys.toSet());
    for (final key in written) {
      expect(SettingsKeys.portable[key]!.accepts(preferences.get(key)!), isTrue, reason: key);
    }
  });
}
