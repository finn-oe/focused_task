import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:focused_task/core/platform/desktop.dart';
import 'package:focused_task/core/services/desktop_shell.dart';
import 'package:focused_task/core/services/window_state_store.dart';

/// Android and iOS also have `dart:io`, but no window to control.
DesktopShell createDesktopShell(SharedPreferences preferences) => isDesktop ? WindowDesktopShell(WindowStateStore(preferences)) : const NoDesktopShell();

/// Windows, macOS and Linux, through `window_manager` and `tray_manager`.
class WindowDesktopShell with WindowListener, TrayListener implements DesktopShell {
  WindowDesktopShell(this._store);

  final WindowStateStore _store;

  static const _title = 'Focused Task';
  static const _miniSize = Size(320, 120);

  /// Window events arrive continuously while resizing; only the end of them is saved.
  static const _saveDelay = Duration(milliseconds: 400);

  Timer? _saveTimer;
  bool _isMini = false;
  Rect? _fullBounds;
  bool _wasMaximized = false;
  Offset? _miniPosition;
  void Function(TrayAction action)? _onTrayAction;

  bool get _isWindows => defaultTargetPlatform == TargetPlatform.windows;
  bool get _isMacOS => defaultTargetPlatform == TargetPlatform.macOS;
  bool get _isLinux => defaultTargetPlatform == TargetPlatform.linux;

  @override
  bool get isSupported => true;

  @override
  set onTrayAction(void Function(TrayAction action)? handler) => _onTrayAction = handler;

  /// A missing desktop feature (e.g. a tray on some Linux desktops) must never stop the app.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Desktop integration failed: $error');
    }
  }

  @override
  Future<void> init() async {
    await _guard(() async {
      await windowManager.ensureInitialized();
      await windowManager.setTitle(_title);
      await _restoreWindow();
      windowManager.addListener(this);
    });
    await _guard(() async {
      await trayManager.setIcon(_isWindows ? 'assets/tray/tray_icon.ico' : 'assets/tray/tray_icon.png');
      trayManager.addListener(this);
    });
    // Not implemented on Linux.
    await setTrayTooltip(_title);
  }

  Future<void> _restoreWindow() async {
    final bounds = _store.bounds;
    if (bounds != null) {
      final displays = await screenRetriever.getAllDisplays();
      final areas = [for (final display in displays) (display.visiblePosition ?? Offset.zero) & (display.visibleSize ?? display.size)];
      if (WindowStateStore.isOnScreen(bounds, areas)) {
        await windowManager.setBounds(bounds);
      } else {
        await windowManager.setSize(bounds.size);
        await windowManager.center();
      }
    }
    if (_store.isMaximized) await windowManager.maximize();
  }

  @override
  void onWindowResize() => _scheduleSave();

  @override
  void onWindowMove() => _scheduleSave();

  @override
  void onWindowMaximize() => _scheduleSave();

  @override
  void onWindowUnmaximize() => _scheduleSave();

  void _scheduleSave() {
    if (_isMini) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, () => _guard(_save));
  }

  /// Saves the normal window; maximized, minimized and full screen keep the size to return to.
  Future<void> _save() async {
    if (_isMini || await windowManager.isMinimized() || await windowManager.isFullScreen()) return;
    final maximized = await windowManager.isMaximized();
    await _store.saveMaximized(maximized);
    if (!maximized) await _store.saveBounds(await windowManager.getBounds());
  }

  @override
  Future<void> enterMiniMode() => _guard(() async {
    if (_isMini) return;
    _saveTimer?.cancel();
    await _save();
    _isMini = true;
    if (await windowManager.isFullScreen()) await windowManager.setFullScreen(false);
    _wasMaximized = await windowManager.isMaximized();
    if (_wasMaximized) await windowManager.unmaximize();
    final full = _fullBounds = await windowManager.getBounds();
    if (_isMacOS) {
      await windowManager.setTitleBarStyle(TitleBarStyle.hidden, windowButtonVisibility: false);
    } else {
      await windowManager.setAsFrameless();
    }
    // A GTK window that is not resizable shrinks to its natural size, so Linux keeps it resizable.
    if (!_isLinux) {
      await windowManager.setResizable(false);
      await windowManager.setMaximizable(false);
    }
    final position = _miniPosition ?? Offset(full.right - _miniSize.width, full.top);
    await windowManager.setBounds(position & _miniSize);
    await windowManager.setAlwaysOnTop(true);
  });

  @override
  Future<void> exitMiniMode() => _guard(() async {
    if (!_isMini) return;
    _miniPosition = await windowManager.getPosition();
    await windowManager.setAlwaysOnTop(false);
    await windowManager.setTitleBarStyle(TitleBarStyle.normal);
    if (!_isLinux) {
      await windowManager.setResizable(true);
      await windowManager.setMaximizable(true);
    }
    if (_fullBounds case final bounds?) await windowManager.setBounds(bounds);
    if (_wasMaximized) await windowManager.maximize();
    _isMini = false;
  });

  @override
  Future<void> startDragging() => _guard(windowManager.startDragging);

  @override
  Future<void> showWindow() => _guard(() async {
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  });

  @override
  Future<void> quit() async {
    _saveTimer?.cancel();
    await _guard(_save);
    await _guard(trayManager.destroy);
    await _guard(windowManager.destroy);
  }

  @override
  Future<void> setTrayMenu(List<TrayMenuEntry> entries) => _guard(
    () => trayManager.setContextMenu(
      Menu(
        items: [
          for (final entry in entries) ...[
            if (entry.action == TrayAction.quit) MenuItem.separator(),
            MenuItem(key: entry.action.name, label: entry.label, disabled: !entry.enabled),
          ],
        ],
      ),
    ),
  );

  @override
  Future<void> setTrayTooltip(String tooltip) async {
    if (_isLinux) return;
    await _guard(() => trayManager.setToolTip(tooltip));
  }

  @override
  void onTrayIconMouseDown() {
    // macOS menu bar icons open their menu; on Windows a click shows the app.
    if (_isMacOS) {
      _guard(trayManager.popUpContextMenu);
    } else {
      _onTrayAction?.call(TrayAction.show);
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    // Without bringing the app forward the Windows menu doesn't close on a click elsewhere.
    // ignore: deprecated_member_use
    _guard(() => trayManager.popUpContextMenu(bringAppToFront: _isWindows));
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    final action = TrayAction.values.where((action) => action.name == menuItem.key).firstOrNull;
    if (action != null) _onTrayAction?.call(action);
  }
}
