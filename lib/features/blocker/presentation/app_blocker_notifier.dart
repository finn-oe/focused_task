import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/services/focus_guard.dart';

/// The permissions and installed apps the app blocker settings show.
class AppBlockerState {
  const AppBlockerState({this.usageAccess = false, this.overlayAccess = false, this.dndAccess = false, this.apps, this.query = ''});

  final bool usageAccess;
  final bool overlayAccess;
  final bool dndAccess;

  /// `null` while loading.
  final List<LaunchableApp>? apps;
  final String query;

  /// The apps matching [query], in the order of [apps].
  List<LaunchableApp> get visibleApps {
    final needle = query.trim().toLowerCase();
    return [
      for (final app in apps ?? const <LaunchableApp>[])
        if (needle.isEmpty || app.name.toLowerCase().contains(needle)) app,
    ];
  }

  AppBlockerState copyWith({bool? usageAccess, bool? overlayAccess, bool? dndAccess, List<LaunchableApp>? apps, String? query}) {
    return AppBlockerState(
      usageAccess: usageAccess ?? this.usageAccess,
      overlayAccess: overlayAccess ?? this.overlayAccess,
      dndAccess: dndAccess ?? this.dndAccess,
      apps: apps ?? this.apps,
      query: query ?? this.query,
    );
  }
}

class AppBlockerNotifier extends Notifier<AppBlockerState> {
  late FocusGuard _guard;

  @override
  AppBlockerState build() {
    _guard = ref.watch(focusGuardProvider);
    _load();
    return const AppBlockerState();
  }

  Future<void> _load() async {
    // Providers must not change their state while they are being built.
    await Future<void>.value();
    await refreshAccess();
    final apps = await _guard.listLaunchableApps();
    if (!ref.mounted) return;
    state = state.copyWith(apps: [...apps]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())));
  }

  /// Permissions are granted in the system settings, so they are checked again when the user comes back.
  Future<void> refreshAccess() async {
    final usage = await _guard.hasUsageAccess();
    final overlay = await _guard.hasOverlayAccess();
    final dnd = await _guard.hasDndAccess();
    if (!ref.mounted) return;
    state = state.copyWith(usageAccess: usage, overlayAccess: overlay, dndAccess: dnd);
  }

  void search(String query) => state = state.copyWith(query: query);

  Future<void> openUsageAccessSettings() => _guard.openUsageAccessSettings();
  Future<void> openOverlaySettings() => _guard.openOverlaySettings();
  Future<void> openDndAccessSettings() => _guard.openDndAccessSettings();
}
