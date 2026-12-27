import 'package:flutter/foundation.dart';

/// Whether the app runs as a native desktop app (Windows, macOS, Linux). `false` on the web, also in a desktop browser.
bool get isDesktop {
  if (kIsWeb) return false;
  return switch (defaultTargetPlatform) {
    TargetPlatform.windows || TargetPlatform.macOS || TargetPlatform.linux => true,
    TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia => false,
  };
}
