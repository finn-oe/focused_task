/// Type of a stored setting.
enum SettingType {
  boolean,
  integer,
  string,
  stringList;

  bool accepts(Object value) => switch (this) {
    SettingType.boolean => value is bool,
    SettingType.integer => value is int,
    SettingType.string => value is String,
    SettingType.stringList => value is List<Object?> && value.every((item) => item is String),
  };
}

/// Preference keys of the user's settings. Every new setting belongs in [portable], so backups contain it.
abstract final class SettingsKeys {
  static const themeMode = 'settings.theme_mode';
  static const locale = 'settings.locale';
  static const autoCleanupEnabled = 'settings.auto_cleanup_enabled';
  static const retentionDays = 'settings.retention_days';
  static const pauseOnBackground = 'settings.pause_on_background';
  static const enableWakelock = 'settings.enable_wakelock';
  static const askToMoveUnfinished = 'settings.ask_to_move_unfinished';
  static const dailyGoalMinutes = 'settings.daily_goal_minutes';
  static const workingDays = 'settings.working_days';
  static const intervalsEnabled = 'settings.intervals_enabled';
  static const intervalWorkMinutes = 'settings.interval_work_minutes';
  static const intervalShortBreakMinutes = 'settings.interval_short_break_minutes';
  static const intervalLongBreakMinutes = 'settings.interval_long_break_minutes';
  static const intervalLongBreakEvery = 'settings.interval_long_break_every';
  static const intervalAutoStart = 'settings.interval_auto_start';
  static const focusMinimalLayout = 'settings.focus_minimal_layout';
  static const collapseCompleted = 'settings.collapse_completed';
  static const taskReminders = 'settings.task_reminders';
  static const reminderLeadMinutes = 'settings.reminder_lead_minutes';
  static const defaultDueMinute = 'settings.default_due_minute';
  static const dailyPlanning = 'settings.daily_planning';
  static const dailyPlanningMinute = 'settings.daily_planning_minute';
  static const inactivityReminder = 'settings.inactivity_reminder';
  static const workStartMinute = 'settings.work_start_minute';
  static const workEndMinute = 'settings.work_end_minute';
  static const idleMinutes = 'settings.idle_minutes';

  /// The settings that move to another device; permissions asked on this one don't.
  static const Map<String, SettingType> portable = {
    themeMode: SettingType.string,
    locale: SettingType.string,
    autoCleanupEnabled: SettingType.boolean,
    retentionDays: SettingType.integer,
    pauseOnBackground: SettingType.boolean,
    enableWakelock: SettingType.boolean,
    askToMoveUnfinished: SettingType.boolean,
    dailyGoalMinutes: SettingType.integer,
    workingDays: SettingType.stringList,
    intervalsEnabled: SettingType.boolean,
    intervalWorkMinutes: SettingType.integer,
    intervalShortBreakMinutes: SettingType.integer,
    intervalLongBreakMinutes: SettingType.integer,
    intervalLongBreakEvery: SettingType.integer,
    intervalAutoStart: SettingType.boolean,
    focusMinimalLayout: SettingType.boolean,
    collapseCompleted: SettingType.boolean,
    taskReminders: SettingType.boolean,
    reminderLeadMinutes: SettingType.integer,
    defaultDueMinute: SettingType.integer,
    dailyPlanning: SettingType.boolean,
    dailyPlanningMinute: SettingType.integer,
    inactivityReminder: SettingType.boolean,
    workStartMinute: SettingType.integer,
    workEndMinute: SettingType.integer,
    idleMinutes: SettingType.integer,
  };
}
