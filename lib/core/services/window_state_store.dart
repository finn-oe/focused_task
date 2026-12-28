import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

/// Size and position of the desktop window, kept in the preferences across restarts.
class WindowStateStore {
  WindowStateStore(this._preferences);

  final SharedPreferences _preferences;

  static const _x = 'window.x';
  static const _y = 'window.y';
  static const _width = 'window.width';
  static const _height = 'window.height';
  static const _maximized = 'window.maximized';

  /// Smaller windows are not restored; no layout is made for them.
  static const minimumSize = Size(360, 400);

  /// How much of the window's title area must be on a display, so the window can still be grabbed.
  static const _grabWidth = 100.0;
  static const _titleHeight = 40.0;

  /// The last saved window, or `null` if there is none (or it is unusably small).
  Rect? get bounds {
    final x = _preferences.getDouble(_x);
    final y = _preferences.getDouble(_y);
    final width = _preferences.getDouble(_width);
    final height = _preferences.getDouble(_height);
    if (x == null || y == null || width == null || height == null) return null;
    if (width < minimumSize.width || height < minimumSize.height) return null;
    return Rect.fromLTWH(x, y, width, height);
  }

  bool get isMaximized => _preferences.getBool(_maximized) ?? false;

  Future<void> saveBounds(Rect bounds) async {
    await _preferences.setDouble(_x, bounds.left);
    await _preferences.setDouble(_y, bounds.top);
    await _preferences.setDouble(_width, bounds.width);
    await _preferences.setDouble(_height, bounds.height);
  }

  Future<void> saveMaximized(bool maximized) => _preferences.setBool(_maximized, maximized);

  /// Whether a window at [bounds] can be reached on one of the [displays] (e.g. not on a monitor that was unplugged).
  static bool isOnScreen(Rect bounds, Iterable<Rect> displays) {
    final title = Rect.fromLTWH(bounds.left, bounds.top, bounds.width, _titleHeight);
    return displays.any((display) {
      final visible = title.intersect(display);
      return visible.width >= _grabWidth && visible.height > 0;
    });
  }
}
