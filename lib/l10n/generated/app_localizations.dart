import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Focused Task'**
  String get appTitle;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @calendarViewWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarViewWeek;

  /// No description provided for @calendarViewMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarViewMonth;

  /// No description provided for @calendarPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get calendarPreviousWeek;

  /// No description provided for @calendarNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get calendarNextWeek;

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarWeekRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String calendarWeekRange(String start, String end);

  /// No description provided for @calendarDoneOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total}'**
  String calendarDoneOfTotal(int completed, int total);

  /// No description provided for @calendarTasksDone.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{completed} of 1 task done} other{{completed} of {total} tasks done}}'**
  String calendarTasksDone(int completed, int total);

  /// No description provided for @calendarFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus time {time}'**
  String calendarFocusTime(String time);

  /// No description provided for @calendarNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get calendarNoTasks;

  /// No description provided for @calendarOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open in plan'**
  String get calendarOpenDay;

  /// No description provided for @calendarMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get calendarMoveTo;

  /// No description provided for @calendarMoveTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Move “{title}” to'**
  String calendarMoveTaskTitle(String title);

  /// No description provided for @calendarOtherDate.
  ///
  /// In en, this message translates to:
  /// **'Other date…'**
  String get calendarOtherDate;

  /// No description provided for @calendarLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the calendar: {error}'**
  String calendarLoadError(String error);

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonListItem.
  ///
  /// In en, this message translates to:
  /// **'• {item}'**
  String commonListItem(String item);

  /// No description provided for @commonMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String commonMinutes(int minutes);

  /// No description provided for @commonHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String commonHours(int hours);

  /// No description provided for @commonHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String commonHoursMinutes(int hours, int minutes);

  /// No description provided for @commonPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String commonPercent(int percent);

  /// No description provided for @planPickDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick Day'**
  String get planPickDayTooltip;

  /// No description provided for @planPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get planPreviousDay;

  /// No description provided for @planNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get planNextDay;

  /// No description provided for @planStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get planStartFocus;

  /// No description provided for @planNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this day.'**
  String get planNoTasks;

  /// No description provided for @planLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the tasks: {error}'**
  String planLoadError(String error);

  /// No description provided for @planAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get planAddTask;

  /// No description provided for @taskNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get taskNoDescription;

  /// No description provided for @taskTodoProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total}'**
  String taskTodoProgress(int completed, int total);

  /// No description provided for @taskMoveOrCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Move or copy'**
  String get taskMoveOrCopyTooltip;

  /// No description provided for @taskMoveToToday.
  ///
  /// In en, this message translates to:
  /// **'Move to today'**
  String get taskMoveToToday;

  /// No description provided for @taskMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get taskMoveTo;

  /// No description provided for @taskCopyTo.
  ///
  /// In en, this message translates to:
  /// **'Copy to…'**
  String get taskCopyTo;

  /// No description provided for @taskMovedToDate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Task moved to {date}} other{{count} tasks moved to {date}}}'**
  String taskMovedToDate(int count, String date);

  /// No description provided for @taskMovedToToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Task moved to today} other{{count} tasks moved to today}}'**
  String taskMovedToToday(int count);

  /// No description provided for @taskCopyToDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy to {date}'**
  String taskCopyToDateTitle(String date);

  /// No description provided for @taskCopyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Creates a new task with the same title, details and sub-tasks. The original stays where it is.'**
  String get taskCopyQuestion;

  /// No description provided for @taskEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get taskEditTooltip;

  /// No description provided for @taskKeepCompletedTodos.
  ///
  /// In en, this message translates to:
  /// **'Keep completed to-dos'**
  String get taskKeepCompletedTodos;

  /// No description provided for @taskKeepCompletedTodosHint.
  ///
  /// In en, this message translates to:
  /// **'If off, all to-dos will be reset'**
  String get taskKeepCompletedTodosHint;

  /// No description provided for @taskSubtractTimeSpent.
  ///
  /// In en, this message translates to:
  /// **'Subtract time spent'**
  String get taskSubtractTimeSpent;

  /// No description provided for @taskSubtractTimeSpentHint.
  ///
  /// In en, this message translates to:
  /// **'Reduces the new target duration by the time already tracked'**
  String get taskSubtractTimeSpentHint;

  /// No description provided for @taskFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get taskFormAddTitle;

  /// No description provided for @taskFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get taskFormEditTitle;

  /// No description provided for @taskFormDuplicateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Task'**
  String get taskFormDuplicateTooltip;

  /// No description provided for @taskFormDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get taskFormDeleteTooltip;

  /// No description provided for @taskFormTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskFormTitleLabel;

  /// No description provided for @taskFormDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taskFormDescriptionLabel;

  /// No description provided for @taskFormSubTasks.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks'**
  String get taskFormSubTasks;

  /// No description provided for @taskFormAddSubTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Sub-task'**
  String get taskFormAddSubTaskTooltip;

  /// No description provided for @taskFormDeleteSubTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete sub-task'**
  String get taskFormDeleteSubTaskTooltip;

  /// No description provided for @taskFormTrackedTime.
  ///
  /// In en, this message translates to:
  /// **'Tracked time'**
  String get taskFormTrackedTime;

  /// No description provided for @taskFormAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get taskFormAddTime;

  /// No description provided for @taskFormAddTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add tracked time'**
  String get taskFormAddTimeTitle;

  /// No description provided for @taskFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save Task'**
  String get taskFormSave;

  /// No description provided for @focusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus Mode'**
  String get focusTitle;

  /// No description provided for @focusExitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exit focus'**
  String get focusExitTooltip;

  /// No description provided for @focusTimeIsUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up!'**
  String get focusTimeIsUp;

  /// No description provided for @focusTargetReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached your target duration for this task.'**
  String get focusTargetReached;

  /// No description provided for @focusStopAlarmAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Stop Alarm & Continue'**
  String get focusStopAlarmAndContinue;

  /// No description provided for @focusNoUnfinishedTasks.
  ///
  /// In en, this message translates to:
  /// **'No unfinished tasks for today.'**
  String get focusNoUnfinishedTasks;

  /// No description provided for @focusCompleteTask.
  ///
  /// In en, this message translates to:
  /// **'Complete Task'**
  String get focusCompleteTask;

  /// No description provided for @focusExit.
  ///
  /// In en, this message translates to:
  /// **'Exit Focus'**
  String get focusExit;

  /// No description provided for @focusTimerSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get focusTimerSession;

  /// No description provided for @focusTimerTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get focusTimerTask;

  /// No description provided for @focusTimerOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get focusTimerOverdue;

  /// No description provided for @focusTimerRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get focusTimerRemaining;

  /// No description provided for @focusAlarmNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'You have reached your target duration for: {taskTitle}'**
  String focusAlarmNotificationBody(String taskTitle);

  /// No description provided for @focusAlarmStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop Alarm'**
  String get focusAlarmStopButton;

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pauseTitle;

  /// No description provided for @pauseMessage.
  ///
  /// In en, this message translates to:
  /// **'Focus is paused. No time is counted.'**
  String get pauseMessage;

  /// No description provided for @pauseResume.
  ///
  /// In en, this message translates to:
  /// **'Resume Focus'**
  String get pauseResume;

  /// No description provided for @finishedTitle.
  ///
  /// In en, this message translates to:
  /// **'All Done'**
  String get finishedTitle;

  /// No description provided for @finishedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Finished for Today!'**
  String get finishedHeadline;

  /// No description provided for @finishedMessage.
  ///
  /// In en, this message translates to:
  /// **'Great work — you completed everything planned for today.'**
  String get finishedMessage;

  /// No description provided for @finishedViewStatistics.
  ///
  /// In en, this message translates to:
  /// **'View Statistics'**
  String get finishedViewStatistics;

  /// No description provided for @finishedBackToPlan.
  ///
  /// In en, this message translates to:
  /// **'Back to Plan'**
  String get finishedBackToPlan;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover unfinished session?'**
  String get recoveryTitle;

  /// No description provided for @recoveryClosedWhileFocusing.
  ///
  /// In en, this message translates to:
  /// **'The app was closed while you were focusing on:'**
  String get recoveryClosedWhileFocusing;

  /// No description provided for @recoveryQuestion.
  ///
  /// In en, this message translates to:
  /// **'How much of that time do you want to keep?'**
  String get recoveryQuestion;

  /// No description provided for @recoveryDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recoveryDiscard;

  /// No description provided for @recoveryDeletedTask.
  ///
  /// In en, this message translates to:
  /// **'(deleted task)'**
  String get recoveryDeletedTask;

  /// No description provided for @recoveryUntilNow.
  ///
  /// In en, this message translates to:
  /// **'Until now ({duration})'**
  String recoveryUntilNow(String duration);

  /// No description provided for @recoveryUntilLastActivity.
  ///
  /// In en, this message translates to:
  /// **'Until last activity ({duration})'**
  String recoveryUntilLastActivity(String duration);

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// No description provided for @statsDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get statsDay;

  /// No description provided for @statsWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get statsWeek;

  /// No description provided for @statsMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get statsMonth;

  /// No description provided for @statsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get statsYear;

  /// No description provided for @statsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No stats available yet.'**
  String get statsUnavailable;

  /// No description provided for @statsPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get statsPreviousPeriod;

  /// No description provided for @statsNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get statsNextPeriod;

  /// No description provided for @statsCurrentPeriod.
  ///
  /// In en, this message translates to:
  /// **'Go to current period'**
  String get statsCurrentPeriod;

  /// No description provided for @statsWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String statsWeekLabel(String start, String end);

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data for this period'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Plan tasks and work on them in focus mode. Your focus time, completed tasks and best hours will show up here.'**
  String get statsEmptyMessage;

  /// No description provided for @statsTasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{completed}/1 task completed} other{{completed}/{total} tasks completed}}'**
  String statsTasksCompleted(int completed, int total);

  /// No description provided for @statsFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get statsFocusTime;

  /// No description provided for @statsAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'Avg. per day'**
  String get statsAveragePerDay;

  /// No description provided for @statsElapsedDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{period not started yet} =1{over 1 day so far} other{over {days} days so far}}'**
  String statsElapsedDays(int days);

  /// No description provided for @statsSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get statsSessions;

  /// No description provided for @statsAverageSession.
  ///
  /// In en, this message translates to:
  /// **'Avg. {duration} each'**
  String statsAverageSession(String duration);

  /// No description provided for @statsCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statsCompletion;

  /// No description provided for @statsNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks planned'**
  String get statsNoTasks;

  /// No description provided for @statsInterruptions.
  ///
  /// In en, this message translates to:
  /// **'Interruptions per focus hour'**
  String get statsInterruptions;

  /// No description provided for @statsInterruptionsValue.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String statsInterruptionsValue(double value);

  /// No description provided for @statsNoValue.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get statsNoValue;

  /// No description provided for @statsFocusPerHour.
  ///
  /// In en, this message translates to:
  /// **'Focus time per hour'**
  String get statsFocusPerHour;

  /// No description provided for @statsFocusPerDay.
  ///
  /// In en, this message translates to:
  /// **'Focus time per day'**
  String get statsFocusPerDay;

  /// No description provided for @statsFocusPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Focus time per month'**
  String get statsFocusPerMonth;

  /// No description provided for @statsChartTooltip.
  ///
  /// In en, this message translates to:
  /// **'{label}: {duration}'**
  String statsChartTooltip(String label, String duration);

  /// No description provided for @statsHourRange.
  ///
  /// In en, this message translates to:
  /// **'{start}:00–{end}:00'**
  String statsHourRange(String start, String end);

  /// No description provided for @statsHeatmapLabel.
  ///
  /// In en, this message translates to:
  /// **'{weekday} {hours}'**
  String statsHeatmapLabel(String weekday, String hours);

  /// No description provided for @statsPlannedVsActual.
  ///
  /// In en, this message translates to:
  /// **'Planned vs. actual'**
  String get statsPlannedVsActual;

  /// No description provided for @statsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get statsPlanned;

  /// No description provided for @statsTracked.
  ///
  /// In en, this message translates to:
  /// **'Tracked'**
  String get statsTracked;

  /// No description provided for @statsTargetTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task with a target duration} other{{count} tasks with a target duration}}'**
  String statsTargetTasks(int count);

  /// No description provided for @statsNoTargets.
  ///
  /// In en, this message translates to:
  /// **'Give tasks a target duration to compare your plan with the time you actually needed.'**
  String get statsNoTargets;

  /// No description provided for @statsEstimationAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks took {percent}% of their target (median).'**
  String statsEstimationAccuracy(int percent);

  /// No description provided for @statsBestHours.
  ///
  /// In en, this message translates to:
  /// **'Best focus hours'**
  String get statsBestHours;

  /// No description provided for @statsTopTasks.
  ///
  /// In en, this message translates to:
  /// **'Top tasks'**
  String get statsTopTasks;

  /// No description provided for @statsDeletedTask.
  ///
  /// In en, this message translates to:
  /// **'Deleted task'**
  String get statsDeletedTask;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get settingsLanguageGerman;

  /// No description provided for @settingsPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get settingsPlanning;

  /// No description provided for @settingsAskToMoveUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Ask to move unfinished tasks'**
  String get settingsAskToMoveUnfinished;

  /// No description provided for @settingsAskToMoveUnfinishedHint.
  ///
  /// In en, this message translates to:
  /// **'On the first start of a day, offer to move open tasks of the last 7 days to today'**
  String get settingsAskToMoveUnfinishedHint;

  /// No description provided for @settingsCollapseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Collapse completed tasks'**
  String get settingsCollapseCompleted;

  /// No description provided for @settingsCollapseCompletedHint.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks move into a section at the end of the plan that you can show or hide'**
  String get settingsCollapseCompletedHint;

  /// No description provided for @settingsDataRetention.
  ///
  /// In en, this message translates to:
  /// **'Data Retention'**
  String get settingsDataRetention;

  /// No description provided for @settingsDataRetentionInfo.
  ///
  /// In en, this message translates to:
  /// **'Deleted tasks are removed from your statistics as well. Tasks with an unfinished session are never deleted.'**
  String get settingsDataRetentionInfo;

  /// No description provided for @settingsAutoCleanup.
  ///
  /// In en, this message translates to:
  /// **'Delete old completed tasks automatically'**
  String get settingsAutoCleanup;

  /// No description provided for @settingsAutoCleanupHint.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{On every app start, completed tasks older than 1 day are deleted.} other{On every app start, completed tasks older than {days} days are deleted.}}'**
  String settingsAutoCleanupHint(int days);

  /// No description provided for @settingsRetentionPeriod.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Retention period: 1 day} other{Retention period: {days} days}}'**
  String settingsRetentionPeriod(int days);

  /// No description provided for @settingsDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get settingsDecrease;

  /// No description provided for @settingsIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get settingsIncrease;

  /// No description provided for @settingsCleanNow.
  ///
  /// In en, this message translates to:
  /// **'Clean now'**
  String get settingsCleanNow;

  /// No description provided for @settingsNothingToClean.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{No completed tasks older than 1 day.} other{No completed tasks older than {days} days.}}'**
  String settingsNothingToClean(int days);

  /// No description provided for @settingsCleanupDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing was deleted.} =1{Deleted 1 task.} other{Deleted {count} tasks.}}'**
  String settingsCleanupDeleted(int count);

  /// No description provided for @settingsCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Cleanup failed. Please try again.'**
  String get settingsCleanupFailed;

  /// No description provided for @settingsCleanupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete old tasks?'**
  String get settingsCleanupConfirmTitle;

  /// No description provided for @settingsCleanupConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 completed task} other{{count} completed tasks}} older than {days, plural, =1{1 day} other{{days} days}} will be deleted permanently, including the tracked time in the statistics.'**
  String settingsCleanupConfirmMessage(int count, int days);

  /// No description provided for @settingsFocusMode.
  ///
  /// In en, this message translates to:
  /// **'Focus Mode'**
  String get settingsFocusMode;

  /// No description provided for @settingsKeepScreenAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake'**
  String get settingsKeepScreenAwake;

  /// No description provided for @settingsKeepScreenAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'Prevents the screen from turning off during an active focus session.'**
  String get settingsKeepScreenAwakeHint;

  /// No description provided for @settingsPauseOnBackground.
  ///
  /// In en, this message translates to:
  /// **'Pause when minimized or locked'**
  String get settingsPauseOnBackground;

  /// No description provided for @settingsPauseOnBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Pauses the session if the app is sent to the background or the screen turns off.'**
  String get settingsPauseOnBackgroundHint;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan Mode'**
  String get planTitle;

  /// No description provided for @planSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get planSettingsTooltip;

  /// No description provided for @planStatisticsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get planStatisticsTooltip;

  /// No description provided for @planStartFocusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Start Focus'**
  String get planStartFocusTooltip;

  /// No description provided for @planSelectedDay.
  ///
  /// In en, this message translates to:
  /// **'Selected day: {day}'**
  String planSelectedDay(String day);

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Focused Task. Allow them in your system settings to be alerted when a task’s time is up.'**
  String get settingsNotificationsDenied;

  /// No description provided for @settingsNotificationsAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get settingsNotificationsAskAgain;

  /// No description provided for @settingsNotificationsTest.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get settingsNotificationsTest;

  /// No description provided for @settingsNotificationsTestHint.
  ///
  /// In en, this message translates to:
  /// **'Arrives after 10 seconds – you can leave the app in the meantime.'**
  String get settingsNotificationsTestHint;

  /// No description provided for @settingsNotificationsTestButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get settingsNotificationsTestButton;

  /// No description provided for @settingsNotificationsTestScheduled.
  ///
  /// In en, this message translates to:
  /// **'Test notification scheduled.'**
  String get settingsNotificationsTestScheduled;

  /// No description provided for @notificationTestBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications work.'**
  String get notificationTestBody;

  /// No description provided for @notificationOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationOpenAction;

  /// No description provided for @notificationChannelFocusAlarm.
  ///
  /// In en, this message translates to:
  /// **'Focus alarm'**
  String get notificationChannelFocusAlarm;

  /// No description provided for @notificationChannelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationChannelReminders;

  /// No description provided for @notificationChannelBreaks.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get notificationChannelBreaks;

  /// No description provided for @taskFormTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title.'**
  String get taskFormTitleRequired;

  /// No description provided for @taskFormDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get taskFormDateLabel;

  /// No description provided for @taskFormDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Target duration'**
  String get taskFormDurationLabel;

  /// No description provided for @taskFormDurationNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taskFormDurationNone;

  /// No description provided for @taskFormDurationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get taskFormDurationCustom;

  /// No description provided for @taskFormHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get taskFormHours;

  /// No description provided for @taskFormMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get taskFormMinutes;

  /// No description provided for @taskFormDurationMax.
  ///
  /// In en, this message translates to:
  /// **'At most 12 hours.'**
  String get taskFormDurationMax;

  /// No description provided for @taskFormNewSubTask.
  ///
  /// In en, this message translates to:
  /// **'Add sub-task'**
  String get taskFormNewSubTask;

  /// No description provided for @taskFormPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskFormPriority;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @taskPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium priority'**
  String get taskPriorityMedium;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get taskPriorityHigh;

  /// No description provided for @taskFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete task?'**
  String get taskFormDeleteTitle;

  /// No description provided for @taskFormDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be deleted permanently.'**
  String taskFormDeleteMessage(String title);

  /// No description provided for @taskFormDeleteMessageTracked.
  ///
  /// In en, this message translates to:
  /// **'“{title}” and its {duration} h of tracked time will be deleted permanently. The time still counts in your statistics.'**
  String taskFormDeleteMessageTracked(String title, String duration);

  /// No description provided for @taskFormDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get taskFormDiscardTitle;

  /// No description provided for @taskFormDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this task will be lost.'**
  String get taskFormDiscardMessage;

  /// No description provided for @taskFormKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get taskFormKeepEditing;

  /// No description provided for @taskFormDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get taskFormDiscard;

  /// No description provided for @focusSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get focusSkip;

  /// No description provided for @focusUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get focusUpNext;

  /// No description provided for @taskFocusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Focus on this task'**
  String get taskFocusTooltip;

  /// No description provided for @planFocusStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get planFocusStart;

  /// No description provided for @planFocusAheadTitle.
  ///
  /// In en, this message translates to:
  /// **'Work ahead?'**
  String get planFocusAheadTitle;

  /// No description provided for @planFocusAheadTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Work on tomorrow’s tasks now?'**
  String get planFocusAheadTomorrow;

  /// No description provided for @planFocusAheadDate.
  ///
  /// In en, this message translates to:
  /// **'Work on the tasks of {date} now?'**
  String planFocusAheadDate(String date);

  /// No description provided for @planFocusMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to today?'**
  String get planFocusMoveTitle;

  /// No description provided for @planFocusMoveMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The open task of {date} moves to today, then focus starts.} other{The {count} open tasks of {date} move to today, then focus starts.}}'**
  String planFocusMoveMessage(int count, String date);

  /// No description provided for @planFocusYesterdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing open today'**
  String get planFocusYesterdayTitle;

  /// No description provided for @planFocusYesterdayMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task from yesterday is still open. Move it to today and focus on it?} other{{count} tasks from yesterday are still open. Move them to today and focus on them?}}'**
  String planFocusYesterdayMessage(int count);

  /// No description provided for @planFocusMoveAndStart.
  ///
  /// In en, this message translates to:
  /// **'Move and start'**
  String get planFocusMoveAndStart;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @planRolloverTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished tasks'**
  String get planRolloverTitle;

  /// No description provided for @planRolloverMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task from the last few days is still open.} other{{count} tasks from the last few days are still open.}}'**
  String planRolloverMessage(int count);

  /// No description provided for @planRolloverMove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Move to today} =1{Move 1 task to today} other{Move {count} tasks to today}}'**
  String planRolloverMove(int count);

  /// No description provided for @planRolloverNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get planRolloverNotNow;

  /// No description provided for @planRolloverSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'You can turn this question off in the settings.'**
  String get planRolloverSettingsHint;

  /// No description provided for @settingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get settingsGoals;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily focus goal'**
  String get settingsDailyGoal;

  /// No description provided for @settingsDailyGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Focus time to aim for on a working day. Shown as a ring in the plan.'**
  String get settingsDailyGoalHint;

  /// No description provided for @settingsGoalOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsGoalOff;

  /// No description provided for @settingsWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'Working days'**
  String get settingsWorkingDays;

  /// No description provided for @settingsWorkingDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Days off neither break nor extend a streak.'**
  String get settingsWorkingDaysHint;

  /// No description provided for @planGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'Today’s focus: {focus} of {goal}'**
  String planGoalProgress(String focus, String goal);

  /// No description provided for @planGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached: {focus} of {goal}'**
  String planGoalReached(String focus, String goal);

  /// No description provided for @statsCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get statsCurrentStreak;

  /// No description provided for @statsLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get statsLongestStreak;

  /// No description provided for @statsStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String statsStreakDays(int count);

  /// No description provided for @statsStreakHint.
  ///
  /// In en, this message translates to:
  /// **'Working days with {goal} of focus'**
  String statsStreakHint(String goal);

  /// No description provided for @statsGoalDays.
  ///
  /// In en, this message translates to:
  /// **'Goal days in {year}'**
  String statsGoalDays(String year);

  /// No description provided for @statsGoalDaysTooltip.
  ///
  /// In en, this message translates to:
  /// **'{month}: {count, plural, =0{no goal days} =1{1 goal day} other{{count} goal days}}'**
  String statsGoalDaysTooltip(String month, int count);

  /// No description provided for @statsGoalOff.
  ///
  /// In en, this message translates to:
  /// **'Set a daily focus goal in the settings to see your streaks.'**
  String get statsGoalOff;

  /// No description provided for @finishedSummary.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get finishedSummary;

  /// No description provided for @finishedFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get finishedFocusTime;

  /// No description provided for @finishedTasksDone.
  ///
  /// In en, this message translates to:
  /// **'Tasks done'**
  String get finishedTasksDone;

  /// No description provided for @finishedGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get finishedGoal;

  /// No description provided for @finishedGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Reached ({goal})'**
  String finishedGoalReached(String goal);

  /// No description provided for @finishedGoalNotReached.
  ///
  /// In en, this message translates to:
  /// **'Not reached ({focus} of {goal})'**
  String finishedGoalNotReached(String focus, String goal);

  /// No description provided for @finishedStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get finishedStreak;

  /// No description provided for @notificationGoalReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached'**
  String get notificationGoalReachedTitle;

  /// No description provided for @notificationGoalReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You focused for {goal} today.'**
  String notificationGoalReachedBody(String goal);

  /// No description provided for @settingsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get settingsCategories;

  /// No description provided for @settingsCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Group tasks, filter the plan and focus on one category.'**
  String get settingsCategoriesHint;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Add one to group your tasks, e.g. “Work” or “Study”.'**
  String get categoriesEmpty;

  /// No description provided for @categoriesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoriesAdd;

  /// No description provided for @categoriesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesNewTitle;

  /// No description provided for @categoriesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoriesEditTitle;

  /// No description provided for @categoriesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoriesNameLabel;

  /// No description provided for @categoriesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get categoriesNameRequired;

  /// No description provided for @categoriesNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get categoriesNameTaken;

  /// No description provided for @categoriesColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoriesColor;

  /// No description provided for @categoriesActions.
  ///
  /// In en, this message translates to:
  /// **'Category actions'**
  String get categoriesActions;

  /// No description provided for @categoriesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get categoriesEdit;

  /// No description provided for @categoriesArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoriesArchive;

  /// No description provided for @categoriesRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get categoriesRestore;

  /// No description provided for @categoriesArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get categoriesArchived;

  /// No description provided for @categoriesArchivedHint.
  ///
  /// In en, this message translates to:
  /// **'Hidden in the plan and the task form. Their tasks keep the category.'**
  String get categoriesArchivedHint;

  /// No description provided for @categoriesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get categoriesDeleteTitle;

  /// No description provided for @categoriesDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be deleted. Its tasks stay, without a category. Tracked time stays in the statistics.'**
  String categoriesDeleteMessage(String name);

  /// No description provided for @categoriesReorderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get categoriesReorderTooltip;

  /// No description provided for @categoryColorName.
  ///
  /// In en, this message translates to:
  /// **'{color, select, red{Red} orange{Orange} yellow{Yellow} green{Green} teal{Teal} cyan{Cyan} blue{Blue} indigo{Indigo} purple{Purple} pink{Pink} other{Color}}'**
  String categoryColorName(String color);

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category: {name}'**
  String categoryLabel(String name);

  /// No description provided for @taskFormCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get taskFormCategory;

  /// No description provided for @taskFormCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taskFormCategoryNone;

  /// No description provided for @taskFormCategoryNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get taskFormCategoryNew;

  /// No description provided for @planFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get planFilterAll;

  /// No description provided for @planShowList.
  ///
  /// In en, this message translates to:
  /// **'Show as list'**
  String get planShowList;

  /// No description provided for @planShowBoard.
  ///
  /// In en, this message translates to:
  /// **'Show as board'**
  String get planShowBoard;

  /// No description provided for @planFocusOnCategory.
  ///
  /// In en, this message translates to:
  /// **'Focus on {name}'**
  String planFocusOnCategory(String name);

  /// No description provided for @planNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get planNoCategory;

  /// No description provided for @planBoardDropHere.
  ///
  /// In en, this message translates to:
  /// **'Drop tasks here'**
  String get planBoardDropHere;

  /// No description provided for @planBoardDragTooltip.
  ///
  /// In en, this message translates to:
  /// **'Drag to another category'**
  String get planBoardDragTooltip;

  /// No description provided for @planNoTasksInCategory.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this category for this day.'**
  String get planNoTasksInCategory;

  /// No description provided for @planCategoryOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{none open} =1{1 open} other{{count} open}}'**
  String planCategoryOpenTasks(int count);

  /// No description provided for @planCategoryProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total, plural, =1{1 task} other{{total} tasks}} done ({percent}%)'**
  String planCategoryProgress(int done, int total, int percent);

  /// No description provided for @planCategoryTracked.
  ///
  /// In en, this message translates to:
  /// **'{duration} tracked'**
  String planCategoryTracked(String duration);

  /// No description provided for @planCompletedSection.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String planCompletedSection(int count);

  /// No description provided for @planShowCompleted.
  ///
  /// In en, this message translates to:
  /// **'Show completed tasks'**
  String get planShowCompleted;

  /// No description provided for @planHideCompleted.
  ///
  /// In en, this message translates to:
  /// **'Hide completed tasks'**
  String get planHideCompleted;

  /// No description provided for @statsByCategory.
  ///
  /// In en, this message translates to:
  /// **'Focus time per category'**
  String get statsByCategory;

  /// No description provided for @statsNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get statsNoCategory;

  /// No description provided for @focusTitleCategory.
  ///
  /// In en, this message translates to:
  /// **'Focus: {name}'**
  String focusTitleCategory(String name);

  /// No description provided for @settingsIntervals.
  ///
  /// In en, this message translates to:
  /// **'Work in intervals'**
  String get settingsIntervals;

  /// No description provided for @settingsIntervalsHint.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro style: focus for a set time, then take a short break.'**
  String get settingsIntervalsHint;

  /// No description provided for @settingsIntervalWork.
  ///
  /// In en, this message translates to:
  /// **'Work interval'**
  String get settingsIntervalWork;

  /// No description provided for @settingsIntervalShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get settingsIntervalShortBreak;

  /// No description provided for @settingsIntervalLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get settingsIntervalLongBreak;

  /// No description provided for @settingsIntervalLongBreakEvery.
  ///
  /// In en, this message translates to:
  /// **'Long break after'**
  String get settingsIntervalLongBreakEvery;

  /// No description provided for @settingsIntervalCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 interval} other{{count} intervals}}'**
  String settingsIntervalCount(int count);

  /// No description provided for @settingsIntervalAutoStart.
  ///
  /// In en, this message translates to:
  /// **'Continue automatically after a break'**
  String get settingsIntervalAutoStart;

  /// No description provided for @settingsIntervalAutoStartHint.
  ///
  /// In en, this message translates to:
  /// **'Otherwise focus waits until you are ready.'**
  String get settingsIntervalAutoStartHint;

  /// No description provided for @focusBreakIn.
  ///
  /// In en, this message translates to:
  /// **'Break in {duration}'**
  String focusBreakIn(String duration);

  /// No description provided for @breakShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get breakShortTitle;

  /// No description provided for @breakLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get breakLongTitle;

  /// No description provided for @breakHint.
  ///
  /// In en, this message translates to:
  /// **'Stand up, stretch and look away from the screen.'**
  String get breakHint;

  /// No description provided for @breakSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get breakSkip;

  /// No description provided for @breakReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready?'**
  String get breakReadyTitle;

  /// No description provided for @breakContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Continue with {task}'**
  String breakContinueWith(String task);

  /// No description provided for @breakContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get breakContinue;

  /// No description provided for @notificationBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a break'**
  String get notificationBreakTitle;

  /// No description provided for @notificationBreakBody.
  ///
  /// In en, this message translates to:
  /// **'Take {duration} off. Stand up and look away from the screen.'**
  String notificationBreakBody(String duration);

  /// No description provided for @notificationBreakOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Break is over'**
  String get notificationBreakOverTitle;

  /// No description provided for @notificationBreakOverBody.
  ///
  /// In en, this message translates to:
  /// **'Ready? Continue with {task}.'**
  String notificationBreakOverBody(String task);

  /// No description provided for @statsBreakTime.
  ///
  /// In en, this message translates to:
  /// **'+ {duration} breaks'**
  String statsBreakTime(String duration);

  /// No description provided for @settingsMinimalFocusLayout.
  ///
  /// In en, this message translates to:
  /// **'Minimal focus layout'**
  String get settingsMinimalFocusLayout;

  /// No description provided for @settingsMinimalFocusLayoutHint.
  ///
  /// In en, this message translates to:
  /// **'Only the timer, the task and its main button. Can also be switched in focus mode.'**
  String get settingsMinimalFocusLayoutHint;

  /// No description provided for @focusDistracted.
  ///
  /// In en, this message translates to:
  /// **'I got distracted'**
  String get focusDistracted;

  /// No description provided for @focusDistractedNoted.
  ///
  /// In en, this message translates to:
  /// **'Noted. Back to {task}.'**
  String focusDistractedNoted(String task);

  /// No description provided for @focusMinimalLayout.
  ///
  /// In en, this message translates to:
  /// **'Minimal layout'**
  String get focusMinimalLayout;

  /// No description provided for @focusFullLayout.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get focusFullLayout;

  /// No description provided for @focusParkThought.
  ///
  /// In en, this message translates to:
  /// **'Park a thought…'**
  String get focusParkThought;

  /// No description provided for @focusThoughtParked.
  ///
  /// In en, this message translates to:
  /// **'Parked for later.'**
  String get focusThoughtParked;

  /// No description provided for @focusAwayFor.
  ///
  /// In en, this message translates to:
  /// **'You were away {duration}.'**
  String focusAwayFor(String duration);

  /// No description provided for @inboxCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 parked thought} other{{count} parked thoughts}}'**
  String inboxCount(int count);

  /// No description provided for @inboxReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get inboxReview;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Parked thoughts'**
  String get inboxTitle;

  /// No description provided for @inboxHint.
  ///
  /// In en, this message translates to:
  /// **'Turn them into tasks or let them go.'**
  String get inboxHint;

  /// No description provided for @inboxToTodayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add as a task for today'**
  String get inboxToTodayTooltip;

  /// No description provided for @inboxToTomorrowTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add as a task for tomorrow'**
  String get inboxToTomorrowTooltip;

  /// No description provided for @inboxDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get inboxDismiss;

  /// No description provided for @inboxAddedToday.
  ///
  /// In en, this message translates to:
  /// **'Added to today.'**
  String get inboxAddedToday;

  /// No description provided for @inboxAddedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Added to tomorrow.'**
  String get inboxAddedTomorrow;

  /// No description provided for @inboxDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed.'**
  String get inboxDismissed;

  /// No description provided for @inboxAllReviewed.
  ///
  /// In en, this message translates to:
  /// **'All reviewed.'**
  String get inboxAllReviewed;

  /// No description provided for @statsParkedThoughts.
  ///
  /// In en, this message translates to:
  /// **'Parked thoughts'**
  String get statsParkedThoughts;

  /// No description provided for @statsParkedThoughtReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get statsParkedThoughtReviewed;

  /// No description provided for @taskFormSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule & reminder'**
  String get taskFormSchedule;

  /// No description provided for @taskFormScheduleNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get taskFormScheduleNotSet;

  /// No description provided for @taskScheduleStart.
  ///
  /// In en, this message translates to:
  /// **'Start {time}'**
  String taskScheduleStart(String time);

  /// No description provided for @taskScheduleDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String taskScheduleDue(String date);

  /// No description provided for @taskScheduleReminderBefore.
  ///
  /// In en, this message translates to:
  /// **'{duration} before'**
  String taskScheduleReminderBefore(String duration);

  /// No description provided for @taskScheduleReminderOff.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get taskScheduleReminderOff;

  /// No description provided for @taskScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule & reminder'**
  String get taskScheduleTitle;

  /// No description provided for @taskScheduleStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get taskScheduleStartTime;

  /// No description provided for @taskScheduleStartHint.
  ///
  /// In en, this message translates to:
  /// **'On the task\'s day ({day})'**
  String taskScheduleStartHint(String day);

  /// No description provided for @taskScheduleNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taskScheduleNone;

  /// No description provided for @taskScheduleDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get taskScheduleDueDate;

  /// No description provided for @taskScheduleDueTime.
  ///
  /// In en, this message translates to:
  /// **'Due time'**
  String get taskScheduleDueTime;

  /// No description provided for @taskScheduleDueTimeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default ({time})'**
  String taskScheduleDueTimeDefault(String time);

  /// No description provided for @taskScheduleClear.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get taskScheduleClear;

  /// No description provided for @taskScheduleReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get taskScheduleReminder;

  /// No description provided for @taskScheduleReminderDefault.
  ///
  /// In en, this message translates to:
  /// **'Default ({duration})'**
  String taskScheduleReminderDefault(String duration);

  /// No description provided for @taskScheduleReminderOffOption.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get taskScheduleReminderOffOption;

  /// No description provided for @taskScheduleReminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String taskScheduleReminderAt(String time);

  /// No description provided for @taskScheduleReminderNow.
  ///
  /// In en, this message translates to:
  /// **'The reminder time has passed – you\'ll be reminded right away.'**
  String get taskScheduleReminderNow;

  /// No description provided for @taskScheduleReminderNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'Set a start time or a due date to get a reminder.'**
  String get taskScheduleReminderNeedsTime;

  /// No description provided for @taskScheduleReminderDueHint.
  ///
  /// In en, this message translates to:
  /// **'Before the deadline, early enough for the time still left on the estimate.'**
  String get taskScheduleReminderDueHint;

  /// No description provided for @taskScheduleRemindersDisabled.
  ///
  /// In en, this message translates to:
  /// **'Task reminders are turned off in the settings.'**
  String get taskScheduleRemindersDisabled;

  /// No description provided for @taskStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String taskStartsAt(String time);

  /// No description provided for @planOverdueBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task overdue} other{{count} tasks overdue}}'**
  String planOverdueBanner(int count);

  /// No description provided for @planOverdueShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get planOverdueShow;

  /// No description provided for @planOverdueSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Overdue tasks'**
  String get planOverdueSheetTitle;

  /// No description provided for @planOverduePlannedFor.
  ///
  /// In en, this message translates to:
  /// **'Planned for {day}'**
  String planOverduePlannedFor(String day);

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders & dates'**
  String get settingsReminders;

  /// No description provided for @settingsRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Task reminders, daily planning, inactivity and notifications'**
  String get settingsRemindersHint;

  /// No description provided for @settingsTaskReminders.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get settingsTaskReminders;

  /// No description provided for @settingsTaskRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Before a task\'s start time or deadline'**
  String get settingsTaskRemindersHint;

  /// No description provided for @settingsDefaultLead.
  ///
  /// In en, this message translates to:
  /// **'Default reminder'**
  String get settingsDefaultLead;

  /// No description provided for @settingsDefaultDueTime.
  ///
  /// In en, this message translates to:
  /// **'Default due time'**
  String get settingsDefaultDueTime;

  /// No description provided for @settingsDefaultDueTimeHint.
  ///
  /// In en, this message translates to:
  /// **'For deadlines with only a date'**
  String get settingsDefaultDueTimeHint;

  /// No description provided for @settingsDailyPlanning.
  ///
  /// In en, this message translates to:
  /// **'Daily planning'**
  String get settingsDailyPlanning;

  /// No description provided for @settingsDailyPlanningHint.
  ///
  /// In en, this message translates to:
  /// **'\"Plan your day\" on working days when nothing is planned yet'**
  String get settingsDailyPlanningHint;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsReminderTime;

  /// No description provided for @settingsInactivity.
  ///
  /// In en, this message translates to:
  /// **'Inactivity reminder'**
  String get settingsInactivity;

  /// No description provided for @settingsInactivityHint.
  ///
  /// In en, this message translates to:
  /// **'During working hours on working days, when no focus session ran for a while'**
  String get settingsInactivityHint;

  /// No description provided for @settingsWorkStart.
  ///
  /// In en, this message translates to:
  /// **'Working hours from'**
  String get settingsWorkStart;

  /// No description provided for @settingsWorkEnd.
  ///
  /// In en, this message translates to:
  /// **'Working hours until'**
  String get settingsWorkEnd;

  /// No description provided for @settingsIdleTime.
  ///
  /// In en, this message translates to:
  /// **'Remind after'**
  String get settingsIdleTime;

  /// No description provided for @settingsWorkingDaysFromGoals.
  ///
  /// In en, this message translates to:
  /// **'Working days are set under Goals in the settings.'**
  String get settingsWorkingDaysFromGoals;

  /// No description provided for @reminderTaskStartBody.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String reminderTaskStartBody(String time);

  /// No description provided for @reminderTaskDueBody.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String reminderTaskDueBody(String time);

  /// No description provided for @reminderPlanDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get reminderPlanDayTitle;

  /// No description provided for @reminderPlanDayBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned for today yet. Pick the tasks you want to focus on.'**
  String get reminderPlanDayBody;

  /// No description provided for @reminderInactivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for the next focus block?'**
  String get reminderInactivityTitle;

  /// No description provided for @reminderInactivityBody.
  ///
  /// In en, this message translates to:
  /// **'No focus session for {duration}.'**
  String reminderInactivityBody(String duration);

  /// No description provided for @taskOverdueDue.
  ///
  /// In en, this message translates to:
  /// **'Overdue, was due {date}'**
  String taskOverdueDue(String date);

  /// No description provided for @taskFormRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get taskFormRepeat;

  /// No description provided for @taskRepeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get taskRepeatTitle;

  /// No description provided for @taskRepeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get taskRepeatNever;

  /// No description provided for @taskRepeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get taskRepeatDaily;

  /// No description provided for @taskRepeatWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Every weekday (Mon–Fri)'**
  String get taskRepeatWeekdays;

  /// No description provided for @taskRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get taskRepeatWeekly;

  /// No description provided for @taskRepeatWeeklyOn.
  ///
  /// In en, this message translates to:
  /// **'Weekly on {days}'**
  String taskRepeatWeeklyOn(String days);

  /// No description provided for @taskRepeatIntervalOption.
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get taskRepeatIntervalOption;

  /// No description provided for @taskRepeatEveryDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String taskRepeatEveryDays(int count);

  /// No description provided for @taskRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly on day {day}'**
  String taskRepeatMonthly(int day);

  /// No description provided for @taskRepeatMonthlyHint.
  ///
  /// In en, this message translates to:
  /// **'Months without this day use their last day.'**
  String get taskRepeatMonthlyHint;

  /// No description provided for @taskRepeatIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Days between'**
  String get taskRepeatIntervalLabel;

  /// No description provided for @taskRepeatFewerDays.
  ///
  /// In en, this message translates to:
  /// **'Fewer days'**
  String get taskRepeatFewerDays;

  /// No description provided for @taskRepeatMoreDays.
  ///
  /// In en, this message translates to:
  /// **'More days'**
  String get taskRepeatMoreDays;

  /// No description provided for @taskRepeatEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get taskRepeatEnds;

  /// No description provided for @taskRepeatEndsNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get taskRepeatEndsNever;

  /// No description provided for @taskRepeatUntil.
  ///
  /// In en, this message translates to:
  /// **'{pattern}, until {date}'**
  String taskRepeatUntil(String pattern, String date);

  /// No description provided for @taskRepeatSeriesHint.
  ///
  /// In en, this message translates to:
  /// **'A change to the repeat applies to this and all following days.'**
  String get taskRepeatSeriesHint;

  /// No description provided for @taskRecurringLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get taskRecurringLabel;

  /// No description provided for @taskRepeatScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change recurring task'**
  String get taskRepeatScopeTitle;

  /// No description provided for @taskRepeatScopeMessage.
  ///
  /// In en, this message translates to:
  /// **'Save the changes only for this day, or for this and all following days?'**
  String get taskRepeatScopeMessage;

  /// No description provided for @taskRepeatScopeOnlyThis.
  ///
  /// In en, this message translates to:
  /// **'Only this'**
  String get taskRepeatScopeOnlyThis;

  /// No description provided for @taskRepeatScopeThisAndFuture.
  ///
  /// In en, this message translates to:
  /// **'This and future'**
  String get taskRepeatScopeThisAndFuture;

  /// No description provided for @taskRepeatDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring task'**
  String get taskRepeatDeleteTitle;

  /// No description provided for @taskRepeatDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}” only on this day, or this and all following ones? Tracked time stays in the statistics.'**
  String taskRepeatDeleteMessage(String title);

  /// No description provided for @focusMiniTimer.
  ///
  /// In en, this message translates to:
  /// **'Mini timer'**
  String get focusMiniTimer;

  /// No description provided for @focusMiniExpand.
  ///
  /// In en, this message translates to:
  /// **'Back to the full window'**
  String get focusMiniExpand;

  /// No description provided for @focusPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get focusPause;

  /// No description provided for @focusResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get focusResume;

  /// No description provided for @focusShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get focusShortcutsTitle;

  /// No description provided for @focusShortcutPauseResume.
  ///
  /// In en, this message translates to:
  /// **'Pause or resume'**
  String get focusShortcutPauseResume;

  /// No description provided for @focusShortcutSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip task'**
  String get focusShortcutSkip;

  /// No description provided for @focusShortcutHelp.
  ///
  /// In en, this message translates to:
  /// **'Show keyboard shortcuts'**
  String get focusShortcutHelp;

  /// No description provided for @focusKeySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get focusKeySpace;

  /// No description provided for @focusKeyControlEnter.
  ///
  /// In en, this message translates to:
  /// **'Ctrl + Enter'**
  String get focusKeyControlEnter;

  /// No description provided for @focusKeyCommandEnter.
  ///
  /// In en, this message translates to:
  /// **'⌘ + Enter'**
  String get focusKeyCommandEnter;

  /// No description provided for @focusKeyEscape.
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get focusKeyEscape;

  /// No description provided for @focusExitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit focus?'**
  String get focusExitConfirmTitle;

  /// No description provided for @focusExitConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your tracked time is saved.'**
  String get focusExitConfirmMessage;

  /// No description provided for @trayShow.
  ///
  /// In en, this message translates to:
  /// **'Show Focused Task'**
  String get trayShow;

  /// No description provided for @trayStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get trayStartFocus;

  /// No description provided for @trayPauseFocus.
  ///
  /// In en, this message translates to:
  /// **'Pause focus'**
  String get trayPauseFocus;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @trayTooltipRemaining.
  ///
  /// In en, this message translates to:
  /// **'{title} – {time} left'**
  String trayTooltipRemaining(String title, String time);

  /// No description provided for @trayTooltipOver.
  ///
  /// In en, this message translates to:
  /// **'{title} – {time} over'**
  String trayTooltipOver(String title, String time);

  /// No description provided for @trayTooltipElapsed.
  ///
  /// In en, this message translates to:
  /// **'{title} – {time}'**
  String trayTooltipElapsed(String title, String time);

  /// No description provided for @trayTooltipPaused.
  ///
  /// In en, this message translates to:
  /// **'{title} – paused'**
  String trayTooltipPaused(String title);

  /// No description provided for @trayTooltipBreak.
  ///
  /// In en, this message translates to:
  /// **'Break – {time} left'**
  String trayTooltipBreak(String time);

  /// No description provided for @taskMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as done'**
  String taskMarkDone(String title);

  /// No description provided for @taskMarkNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as not done'**
  String taskMarkNotDone(String title);

  /// No description provided for @planPaneHint.
  ///
  /// In en, this message translates to:
  /// **'Select a task to see and edit it here.'**
  String get planPaneHint;

  /// No description provided for @focusSemanticsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remaining 1 minute} other{Remaining {count} minutes}}'**
  String focusSemanticsRemaining(int count);

  /// No description provided for @focusSemanticsOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Overdue by 1 minute} other{Overdue by {count} minutes}}'**
  String focusSemanticsOverdue(int count);

  /// No description provided for @focusSemanticsTask.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute on this task} other{{count} minutes on this task}}'**
  String focusSemanticsTask(int count);

  /// No description provided for @focusSemanticsSession.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Session 1 minute} other{Session {count} minutes}}'**
  String focusSemanticsSession(int count);

  /// No description provided for @focusSemanticsBreakIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Next break in 1 minute} other{Next break in {count} minutes}}'**
  String focusSemanticsBreakIn(int count);

  /// No description provided for @breakSemanticsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute of break left} other{{count} minutes of break left}}'**
  String breakSemanticsRemaining(int count);

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsBackup;

  /// No description provided for @settingsBackupInfo.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device. Export it to keep a backup or to move it to another device.'**
  String get settingsBackupInfo;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get settingsExport;

  /// No description provided for @settingsExportHint.
  ///
  /// In en, this message translates to:
  /// **'Everything, including settings, in one JSON file'**
  String get settingsExportHint;

  /// No description provided for @settingsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get settingsExportCsv;

  /// No description provided for @settingsExportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Tasks and focus sessions for spreadsheets'**
  String get settingsExportCsvHint;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get settingsImport;

  /// No description provided for @settingsImportHint.
  ///
  /// In en, this message translates to:
  /// **'Add to your data or replace it'**
  String get settingsImportHint;

  /// No description provided for @settingsExportDone.
  ///
  /// In en, this message translates to:
  /// **'Export finished'**
  String get settingsExportDone;

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The export failed. Nothing was changed.'**
  String get settingsExportFailed;

  /// No description provided for @settingsImportDate.
  ///
  /// In en, this message translates to:
  /// **'Exported: {date}'**
  String settingsImportDate(String date);

  /// No description provided for @settingsImportContent.
  ///
  /// In en, this message translates to:
  /// **'Contains {tasks, plural, =1{1 task} other{{tasks} tasks}} and {sessions, plural, =1{1 session} other{{sessions} sessions}}.'**
  String settingsImportContent(int tasks, int sessions);

  /// No description provided for @settingsImportModes.
  ///
  /// In en, this message translates to:
  /// **'Merge adds what is missing and keeps your data and settings. Replace all deletes your data first and restores the backup with its settings.'**
  String get settingsImportModes;

  /// No description provided for @settingsImportMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get settingsImportMerge;

  /// No description provided for @settingsImportReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get settingsImportReplace;

  /// No description provided for @settingsReplaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get settingsReplaceConfirmTitle;

  /// No description provided for @settingsReplaceConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{tasks, plural, =1{1 task} other{{tasks} tasks}} and {sessions, plural, =1{1 session} other{{sessions} sessions}} on this device will be deleted, including their tracked time. This can\'t be undone.'**
  String settingsReplaceConfirmMessage(int tasks, int sessions);

  /// No description provided for @settingsImportReplaced.
  ///
  /// In en, this message translates to:
  /// **'Restored {tasks, plural, =1{1 task} other{{tasks} tasks}} and {sessions, plural, =1{1 session} other{{sessions} sessions}}.'**
  String settingsImportReplaced(int tasks, int sessions);

  /// No description provided for @settingsImportMerged.
  ///
  /// In en, this message translates to:
  /// **'Added {tasks, plural, =1{1 task} other{{tasks} tasks}} and {sessions, plural, =1{1 session} other{{sessions} sessions}}; {skipped, plural, =1{1 task was} other{{skipped} tasks were}} already there.'**
  String settingsImportMerged(int tasks, int sessions, int skipped);

  /// No description provided for @settingsImportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Import not possible'**
  String get settingsImportFailedTitle;

  /// No description provided for @settingsImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Focused Task backup, or it is damaged. Your data was not changed.'**
  String get settingsImportInvalid;

  /// No description provided for @settingsImportNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made with a newer version of the app. Update the app and try again. Your data was not changed.'**
  String get settingsImportNewerVersion;

  /// No description provided for @settingsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'The import failed. Your data was not changed.'**
  String get settingsImportFailed;

  /// No description provided for @settingsAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Weekly automatic backup'**
  String get settingsAutoBackup;

  /// No description provided for @settingsAutoBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Saves a backup into a folder of your choice while the app runs'**
  String get settingsAutoBackupHint;

  /// No description provided for @settingsAutoBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder: {folder}'**
  String settingsAutoBackupFolder(String folder);

  /// No description provided for @settingsAutoBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsAutoBackupLast(String date);

  /// No description provided for @settingsAutoBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'The last backup failed. Check the folder.'**
  String get settingsAutoBackupFailed;

  /// No description provided for @settingsAutoBackupChangeFolder.
  ///
  /// In en, this message translates to:
  /// **'Change folder'**
  String get settingsAutoBackupChangeFolder;

  /// No description provided for @settingsCsvDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get settingsCsvDate;

  /// No description provided for @settingsCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get settingsCsvTitle;

  /// No description provided for @settingsCsvDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get settingsCsvDescription;

  /// No description provided for @settingsCsvCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get settingsCsvCompleted;

  /// No description provided for @settingsCsvPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get settingsCsvPriority;

  /// No description provided for @settingsCsvCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get settingsCsvCategory;

  /// No description provided for @settingsCsvTargetMinutes.
  ///
  /// In en, this message translates to:
  /// **'Target minutes'**
  String get settingsCsvTargetMinutes;

  /// No description provided for @settingsCsvTrackedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Tracked minutes'**
  String get settingsCsvTrackedMinutes;

  /// No description provided for @settingsCsvStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get settingsCsvStartTime;

  /// No description provided for @settingsCsvDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get settingsCsvDueDate;

  /// No description provided for @settingsCsvDueTime.
  ///
  /// In en, this message translates to:
  /// **'Due time'**
  String get settingsCsvDueTime;

  /// No description provided for @settingsCsvSubtasksDone.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks done'**
  String get settingsCsvSubtasksDone;

  /// No description provided for @settingsCsvSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks'**
  String get settingsCsvSubtasks;

  /// No description provided for @settingsCsvDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get settingsCsvDay;

  /// No description provided for @settingsCsvStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get settingsCsvStart;

  /// No description provided for @settingsCsvEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get settingsCsvEnd;

  /// No description provided for @settingsCsvDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get settingsCsvDurationMinutes;

  /// No description provided for @settingsCsvTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get settingsCsvTask;

  /// No description provided for @settingsCsvType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get settingsCsvType;

  /// No description provided for @settingsCsvInterruptions.
  ///
  /// In en, this message translates to:
  /// **'Interruptions'**
  String get settingsCsvInterruptions;

  /// No description provided for @settingsCsvYes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get settingsCsvYes;

  /// No description provided for @settingsCsvNo.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get settingsCsvNo;

  /// No description provided for @settingsCsvFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get settingsCsvFocus;

  /// No description provided for @settingsCsvBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get settingsCsvBreak;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
