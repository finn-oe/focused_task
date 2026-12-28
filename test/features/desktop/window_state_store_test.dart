import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:focused_task/core/services/window_state_store.dart';

import '../../helpers/fake_preferences.dart';

void main() {
  test('remembers size, position and maximized across restarts', () async {
    final preferences = await fakePreferences();
    expect(WindowStateStore(preferences).bounds, isNull);

    await WindowStateStore(preferences).saveBounds(const Rect.fromLTWH(20, 30, 900, 700));
    await WindowStateStore(preferences).saveMaximized(true);

    final restored = WindowStateStore(preferences);
    expect(restored.bounds, const Rect.fromLTWH(20, 30, 900, 700));
    expect(restored.isMaximized, isTrue);
  });

  test('a window of the size of the mini timer is not restored', () async {
    final store = WindowStateStore(await fakePreferences());

    await store.saveBounds(const Rect.fromLTWH(0, 0, 320, 120));

    expect(store.bounds, isNull);
  });

  test('a window on a monitor that is gone is off screen', () {
    const displays = [Rect.fromLTWH(0, 0, 1920, 1040)];

    expect(WindowStateStore.isOnScreen(const Rect.fromLTWH(100, 100, 800, 600), displays), isTrue);
    expect(WindowStateStore.isOnScreen(const Rect.fromLTWH(2500, 100, 800, 600), displays), isFalse);
    expect(WindowStateStore.isOnScreen(const Rect.fromLTWH(100, -500, 800, 600), displays), isFalse);
    expect(WindowStateStore.isOnScreen(const Rect.fromLTWH(1900, 100, 800, 600), displays), isFalse);
  });
}
