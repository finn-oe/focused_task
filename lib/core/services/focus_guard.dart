import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// An app with a launcher icon, as offered in the blocker's app picker.
class LaunchableApp {
  const LaunchableApp({required this.packageName, required this.name, this.icon});

  final String packageName;
  final String name;

  /// PNG bytes, or `null` if the system gave none.
  final Uint8List? icon;
}

/// What the blocker shows and blocks while it runs. All texts are already localized.
class BlockingRequest {
  const BlockingRequest({
    required this.packages,
    required this.channelName,
    required this.alertChannelName,
    required this.notificationTitle,
    required this.notificationText,
    required this.blockedMessage,
    required this.closeLabel,
    required this.backLabel,
  });

  /// Stands for the name of the blocked app in [blockedMessage].
  static const appPlaceholder = '\u0001';

  /// Packages to block; empty keeps the service alive without blocking anything (during a break).
  final List<String> packages;
  final String channelName;
  final String alertChannelName;
  final String notificationTitle;
  final String notificationText;
  final String blockedMessage;
  final String closeLabel;
  final String backLabel;

  Map<String, Object> toMap() => {
    'packages': packages,
    'channelName': channelName,
    'alertChannelName': alertChannelName,
    'notificationTitle': notificationTitle,
    'notificationText': notificationText,
    'blockedMessage': blockedMessage,
    'closeLabel': closeLabel,
    'backLabel': backLabel,
  };
}

/// App blocker and Do Not Disturb during focus (#7). Android only; elsewhere [NoFocusGuard].
abstract interface class FocusGuard {
  bool get isSupported;

  Future<List<LaunchableApp>> listLaunchableApps();

  /// "Usage access": needed to see which app is in front.
  Future<bool> hasUsageAccess();
  Future<void> openUsageAccessSettings();

  /// "Display over other apps": Android 10+ only lets an app in the background open the block screen with it.
  Future<bool> hasOverlayAccess();
  Future<void> openOverlaySettings();

  Future<bool> hasDndAccess();
  Future<void> openDndAccessSettings();

  /// Starts the blocker, or updates the running one.
  Future<void> startBlocking(BlockingRequest request);
  Future<void> stopBlocking();

  /// How often an app was blocked since the last call.
  Future<int> takeBlockCount();

  /// Turns Do Not Disturb on, or back off if this app turned it on.
  Future<void> setDnd(bool enabled);
}

/// The implementation for the current platform.
FocusGuard createFocusGuard() => !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? const MethodChannelFocusGuard() : const NoFocusGuard();

/// Platforms without an app blocker.
class NoFocusGuard implements FocusGuard {
  const NoFocusGuard();

  @override
  bool get isSupported => false;
  @override
  Future<List<LaunchableApp>> listLaunchableApps() async => const [];
  @override
  Future<bool> hasUsageAccess() async => false;
  @override
  Future<void> openUsageAccessSettings() async {}
  @override
  Future<bool> hasOverlayAccess() async => false;
  @override
  Future<void> openOverlaySettings() async {}
  @override
  Future<bool> hasDndAccess() async => false;
  @override
  Future<void> openDndAccessSettings() async {}
  @override
  Future<void> startBlocking(BlockingRequest request) async {}
  @override
  Future<void> stopBlocking() async {}
  @override
  Future<int> takeBlockCount() async => 0;
  @override
  Future<void> setDnd(bool enabled) async {}
}

/// Talks to `FocusGuardChannel.kt`. A failing platform call never breaks focus mode.
class MethodChannelFocusGuard implements FocusGuard {
  const MethodChannelFocusGuard();

  static const channel = MethodChannel('focused_task/focus_guard');

  @override
  bool get isSupported => true;

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      debugPrint('Focus guard $method failed: $error');
    } on MissingPluginException catch (error) {
      debugPrint('Focus guard $method is not available: $error');
    }
    return null;
  }

  @override
  Future<List<LaunchableApp>> listLaunchableApps() async {
    final apps = await _invoke<List<Object?>>('listLaunchableApps') ?? const [];
    return [
      for (final app in apps.cast<Map<Object?, Object?>>()) LaunchableApp(packageName: app['package']! as String, name: app['name']! as String, icon: app['icon'] as Uint8List?),
    ];
  }

  @override
  Future<bool> hasUsageAccess() async => await _invoke<bool>('hasUsageAccess') ?? false;
  @override
  Future<void> openUsageAccessSettings() => _invoke<void>('openUsageAccessSettings');
  @override
  Future<bool> hasOverlayAccess() async => await _invoke<bool>('hasOverlayAccess') ?? false;
  @override
  Future<void> openOverlaySettings() => _invoke<void>('openOverlaySettings');
  @override
  Future<bool> hasDndAccess() async => await _invoke<bool>('hasDndAccess') ?? false;
  @override
  Future<void> openDndAccessSettings() => _invoke<void>('openDndAccessSettings');
  @override
  Future<void> startBlocking(BlockingRequest request) => _invoke<void>('startBlocking', request.toMap());
  @override
  Future<void> stopBlocking() => _invoke<void>('stopBlocking');
  @override
  Future<int> takeBlockCount() async => await _invoke<int>('takeBlockCount') ?? 0;
  @override
  Future<void> setDnd(bool enabled) => _invoke<void>('setDnd', {'enabled': enabled});
}
