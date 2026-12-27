import 'package:shared_preferences/shared_preferences.dart';

import 'package:focused_task/core/services/desktop_shell_stub.dart' if (dart.library.io) 'package:focused_task/core/services/desktop_shell_io.dart' as platform;

/// What can be chosen in the tray / menu bar menu.
enum TrayAction { show, toggleFocus, completeTask, quit }

/// One entry of the tray menu.
class TrayMenuEntry {
  const TrayMenuEntry(this.action, this.label, {this.enabled = true});

  final TrayAction action;
  final String label;
  final bool enabled;

  @override
  bool operator ==(Object other) => other is TrayMenuEntry && other.action == action && other.label == label && other.enabled == enabled;

  @override
  int get hashCode => Object.hash(action, label, enabled);
}

/// The desktop window and tray icon. On phones and on the web this does nothing ([NoDesktopShell]).
abstract interface class DesktopShell {
  /// Whether there is a window that can be changed and a tray icon.
  bool get isSupported;

  /// Restores the window of the last run and shows the tray icon. Never throws.
  Future<void> init();

  /// Called when an entry of the tray menu is chosen (or the icon is clicked: [TrayAction.show]).
  set onTrayAction(void Function(TrayAction action)? handler);

  Future<void> setTrayMenu(List<TrayMenuEntry> entries);

  Future<void> setTrayTooltip(String tooltip);

  /// Turns the window into a small frameless one that stays on top.
  Future<void> enterMiniMode();

  /// Restores the window as it was before [enterMiniMode].
  Future<void> exitMiniMode();

  /// Lets the user move the frameless window with the pointer that is currently down.
  Future<void> startDragging();

  Future<void> showWindow();

  Future<void> quit();
}

/// Phones and the web: no window to control and no tray.
class NoDesktopShell implements DesktopShell {
  const NoDesktopShell();

  @override
  bool get isSupported => false;

  @override
  Future<void> init() async {}

  @override
  set onTrayAction(void Function(TrayAction action)? handler) {}

  @override
  Future<void> setTrayMenu(List<TrayMenuEntry> entries) async {}

  @override
  Future<void> setTrayTooltip(String tooltip) async {}

  @override
  Future<void> enterMiniMode() async {}

  @override
  Future<void> exitMiniMode() async {}

  @override
  Future<void> startDragging() async {}

  @override
  Future<void> showWindow() async {}

  @override
  Future<void> quit() async {}
}

/// The implementation for the current platform, without touching `dart:io` on the web.
DesktopShell createDesktopShell(SharedPreferences preferences) => platform.createDesktopShell(preferences);
