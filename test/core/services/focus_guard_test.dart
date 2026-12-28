import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focused_task/core/services/focus_guard.dart';

const _request = BlockingRequest(
  packages: ['com.example.social'],
  channelName: 'App blocker',
  alertChannelName: 'Blocked apps',
  notificationTitle: 'Focus active – Write',
  notificationText: 'Blocked',
  blockedMessage: '${BlockingRequest.appPlaceholder} is blocked',
  closeLabel: 'Close app',
  backLabel: 'Back',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const guard = MethodChannelFocusGuard();
  final calls = <MethodCall>[];
  Object? Function(MethodCall call) answer = (_) => null;

  setUp(() {
    calls.clear();
    answer = (_) => null;
    messenger.setMockMethodCallHandler(MethodChannelFocusGuard.channel, (call) async {
      calls.add(call);
      return answer(call);
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(MethodChannelFocusGuard.channel, null));

  test('uses the focused_task/focus_guard channel', () => expect(MethodChannelFocusGuard.channel.name, 'focused_task/focus_guard'));

  test('lists launchable apps with their icons', () async {
    final icon = Uint8List.fromList([1, 2, 3]);
    answer = (_) => [
      {'package': 'com.example.social', 'name': 'Social', 'icon': icon},
      {'package': 'com.example.plain', 'name': 'Plain', 'icon': null},
    ];
    final apps = await guard.listLaunchableApps();
    expect([for (final app in apps) (app.packageName, app.name)], [('com.example.social', 'Social'), ('com.example.plain', 'Plain')]);
    expect(apps.first.icon, icon);
    expect(apps.last.icon, isNull);
  });

  test('passes the blocking request and Do Not Disturb to Android', () async {
    await guard.startBlocking(_request);
    await guard.setDnd(true);
    await guard.stopBlocking();
    expect([for (final call in calls) call.method], ['startBlocking', 'setDnd', 'stopBlocking']);
    expect(calls[0].arguments, _request.toMap());
    expect((calls[0].arguments as Map<Object?, Object?>)['packages'], ['com.example.social']);
    expect(calls[1].arguments, {'enabled': true});
  });

  test('reads the permissions and the block count', () async {
    answer = (call) => call.method == 'takeBlockCount' ? 2 : true;
    expect(await guard.hasUsageAccess(), isTrue);
    expect(await guard.hasOverlayAccess(), isTrue);
    expect(await guard.hasDndAccess(), isTrue);
    expect(await guard.takeBlockCount(), 2);
    await guard.openUsageAccessSettings();
    await guard.openOverlaySettings();
    await guard.openDndAccessSettings();
    expect([for (final call in calls.skip(4)) call.method], ['openUsageAccessSettings', 'openOverlaySettings', 'openDndAccessSettings']);
  });

  test('a failing platform call is harmless', () async {
    answer = (_) => throw PlatformException(code: 'nope');
    expect(await guard.hasUsageAccess(), isFalse);
    expect(await guard.takeBlockCount(), 0);
    expect(await guard.listLaunchableApps(), isEmpty);
    await guard.startBlocking(_request);
  });

  test('a missing native side is harmless', () async {
    messenger.setMockMethodCallHandler(MethodChannelFocusGuard.channel, null);
    expect(await guard.hasDndAccess(), isFalse);
    await guard.stopBlocking();
  });

  test('only Android gets a blocker', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(createFocusGuard().isSupported, platform == TargetPlatform.android, reason: '$platform');
    }
  });
}
