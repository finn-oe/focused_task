import 'package:focused_task/core/services/focus_guard.dart';

/// Records what the app asks of the blocker; [blocks] plays blocked apps and the access flags the system settings.
class FakeFocusGuard implements FocusGuard {
  FakeFocusGuard({this.apps = const [], this.usageAccess = true, this.overlayAccess = true, this.dndAccess = true});

  List<LaunchableApp> apps;
  bool usageAccess;
  bool overlayAccess;
  bool dndAccess;

  /// The running blocker, or `null` if it is stopped.
  BlockingRequest? blocking;
  bool isDnd = false;

  /// Blocks not yet taken.
  int blocks = 0;
  final List<String> openedSettings = [];

  @override
  bool get isSupported => true;
  @override
  Future<List<LaunchableApp>> listLaunchableApps() async => apps;
  @override
  Future<bool> hasUsageAccess() async => usageAccess;
  @override
  Future<void> openUsageAccessSettings() async => openedSettings.add('usage');
  @override
  Future<bool> hasOverlayAccess() async => overlayAccess;
  @override
  Future<void> openOverlaySettings() async => openedSettings.add('overlay');
  @override
  Future<bool> hasDndAccess() async => dndAccess;
  @override
  Future<void> openDndAccessSettings() async => openedSettings.add('dnd');
  @override
  Future<void> startBlocking(BlockingRequest request) async => blocking = request;
  @override
  Future<void> stopBlocking() async => blocking = null;

  @override
  Future<int> takeBlockCount() async {
    final taken = blocks;
    blocks = 0;
    return taken;
  }

  @override
  Future<void> setDnd(bool enabled) async => isDnd = enabled;
}
