import 'package:shared_preferences/shared_preferences.dart';

import 'package:focused_task/core/services/desktop_shell.dart';

/// The web has no window to control.
DesktopShell createDesktopShell(SharedPreferences preferences) => const NoDesktopShell();
