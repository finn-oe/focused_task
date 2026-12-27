import 'package:focused_task/core/services/desktop_shell.dart';

/// Records what the app asks of the desktop window and tray; [choose] plays a click in the tray menu.
class FakeDesktopShell implements DesktopShell {
  bool isMini = false;
  bool hasQuit = false;
  int showCount = 0;
  int dragCount = 0;
  List<TrayMenuEntry> menu = const [];
  String tooltip = '';
  void Function(TrayAction action)? _handler;

  Future<void> choose(TrayAction action) async => _handler?.call(action);

  TrayMenuEntry entry(TrayAction action) => menu.singleWhere((entry) => entry.action == action);

  @override
  bool get isSupported => true;

  @override
  Future<void> init() async {}

  @override
  set onTrayAction(void Function(TrayAction action)? handler) => _handler = handler;

  @override
  Future<void> setTrayMenu(List<TrayMenuEntry> entries) async => menu = entries;

  @override
  Future<void> setTrayTooltip(String tooltip) async => this.tooltip = tooltip;

  @override
  Future<void> enterMiniMode() async => isMini = true;

  @override
  Future<void> exitMiniMode() async => isMini = false;

  @override
  Future<void> startDragging() async => dragCount++;

  @override
  Future<void> showWindow() async => showCount++;

  @override
  Future<void> quit() async => hasQuit = true;
}
