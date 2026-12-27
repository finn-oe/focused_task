import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/core/services/desktop_shell.dart';
import 'package:focused_task/core/utils/duration_extensions.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_notifier.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/widgets/timer_box.dart';

/// The tray / menu bar icon (#29): Show, Start/Pause focus, Complete task and Quit; while focusing the tooltip shows
/// the time left.
class DesktopTrayNotifier extends Notifier<void> {
  /// Windows cuts tooltips off; the time must stay visible.
  static const _titleLength = 60;

  late DesktopShell _shell;
  List<TrayMenuEntry>? _menu;
  String? _tooltip;

  @override
  void build() {
    _shell = ref.watch(desktopShellProvider);
    _menu = null;
    _tooltip = null;
    if (!_shell.isSupported) return;

    _shell.onTrayAction = handle;
    ref.onDispose(() => _shell.onTrayAction = null);
    ref.listen(focusModeNotifierProvider, (_, focus) => _update(focus, ref.read(appLocalizationsProvider)));
    ref.listen(appLocalizationsProvider, (_, l10n) => _update(ref.read(focusModeNotifierProvider), l10n));
    _update(ref.read(focusModeNotifierProvider), ref.read(appLocalizationsProvider));
  }

  /// Completing during a break would start a second session next to the break's.
  static bool _canComplete(FocusModeState focus) => focus.currentTask != null && !focus.isOnBreak && !focus.isBreakOver;

  static bool _isWorking(FocusModeState focus) => focus.currentTask != null && !focus.isPaused;

  void _update(FocusModeState focus, AppLocalizations l10n) {
    final menu = [
      TrayMenuEntry(TrayAction.show, l10n.trayShow),
      TrayMenuEntry(TrayAction.toggleFocus, _isWorking(focus) ? l10n.trayPauseFocus : l10n.trayStartFocus),
      TrayMenuEntry(TrayAction.completeTask, l10n.focusCompleteTask, enabled: _canComplete(focus)),
      TrayMenuEntry(TrayAction.quit, l10n.trayQuit),
    ];
    if (!listEquals(menu, _menu)) {
      _menu = menu;
      _shell.setTrayMenu(menu);
    }

    final tooltip = _tooltipFor(focus, l10n);
    if (tooltip != _tooltip) {
      _tooltip = tooltip;
      _shell.setTrayTooltip(tooltip);
    }
  }

  String _tooltipFor(FocusModeState focus, AppLocalizations l10n) {
    final task = focus.currentTask;
    if (focus.intervals case final intervals? when focus.isOnBreak) return l10n.trayTooltipBreak(intervals.remaining(focus.now).toClockString());
    if (task == null) return l10n.appTitle;

    final title = task.title.length > _titleLength ? '${task.title.characters.take(_titleLength)}…' : task.title;
    if (focus.isPaused) return l10n.trayTooltipPaused(title);
    final (time, overdue) = focusTimerText(focus);
    if (task.targetDurationMinutes == null) return l10n.trayTooltipElapsed(title, time);
    return overdue ? l10n.trayTooltipOver(title, time.substring(1)) : l10n.trayTooltipRemaining(title, time);
  }

  Future<void> handle(TrayAction action) async {
    switch (action) {
      case TrayAction.show:
        await _shell.showWindow();
      case TrayAction.toggleFocus:
        await _toggleFocus();
      case TrayAction.completeTask:
        await _completeTask();
      case TrayAction.quit:
        // Ends the running session, so no time is counted while the app is closed.
        await ref.read(focusModeNotifierProvider.notifier).exitFocus();
        await _shell.quit();
    }
  }

  String get _location => ref.read(appRouterProvider).routerDelegate.currentConfiguration.uri.path;

  /// The mini timer stays where it is; the full window follows what happened.
  void _goUnlessMini(String location) {
    if (!ref.read(miniTimerProvider)) ref.read(appRouterProvider).go(location);
  }

  Future<void> _toggleFocus() async {
    final focus = ref.read(focusModeNotifierProvider);
    final notifier = ref.read(focusModeNotifierProvider.notifier);
    final request = focus.request;
    final focusLocation = request == null ? AppRoutes.focus : AppRoutes.focusFor(request);

    if (focus.isOnBreak || focus.isBreakOver) {
      await _shell.showWindow();
      _goUnlessMini(AppRoutes.breakTime);
    } else if (_isWorking(focus)) {
      await notifier.pauseSession();
      _goUnlessMini(AppRoutes.pause);
    } else if (focus.currentTask != null) {
      await notifier.resumeSession();
      _goUnlessMini(focusLocation);
    } else {
      await _shell.showWindow();
      // Leaving the task form would drop what was typed there.
      if (!_location.startsWith('/task')) ref.read(appRouterProvider).go(AppRoutes.focus);
    }
  }

  Future<void> _completeTask() async {
    if (!_canComplete(ref.read(focusModeNotifierProvider))) return;
    final notifier = ref.read(focusModeNotifierProvider.notifier);
    await notifier.completeCurrentTask();
    // The focus screen reacts itself; from the pause screen (or elsewhere) go to what comes next.
    if (_location == AppRoutes.focus) return;
    final focus = ref.read(focusModeNotifierProvider);
    final request = focus.request;
    if (focus.shouldShowFinishedForToday) {
      notifier.clearFinishedForToday();
      ref.read(appRouterProvider).go(AppRoutes.finishedForToday);
    } else if (request != null) {
      ref.read(appRouterProvider).go(AppRoutes.focusFor(request));
    }
  }
}
