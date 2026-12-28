import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/services/desktop_shell.dart';

/// Whether focus mode shows the mini timer (#29): the same window, shrunk and always on top.
class MiniTimerNotifier extends Notifier<bool> {
  late DesktopShell _shell;

  @override
  bool build() {
    _shell = ref.watch(desktopShellProvider);
    return false;
  }

  Future<void> enter() async {
    if (state || !_shell.isSupported) return;
    // The layout changes first, so the full one is never squeezed into the small window.
    state = true;
    await _shell.enterMiniMode();
  }

  Future<void> exit() async {
    if (!state) return;
    await _shell.exitMiniMode();
    state = false;
  }
}
