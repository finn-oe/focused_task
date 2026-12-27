import 'package:material_ui/material_ui.dart';

/// [duration], or none when the system asks to reduce motion.
Duration motionDuration(BuildContext context, Duration duration) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

/// Switches pages without a transition while the system asks to reduce motion. Used in `MaterialApp.builder`.
class ReducedMotion extends StatelessWidget {
  const ReducedMotion({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    // Always a Theme, so switching the setting doesn't rebuild the app's state from scratch.
    return Theme(
      data: reduce
          ? theme.copyWith(
              pageTransitionsTheme: PageTransitionsTheme(builders: {for (final platform in TargetPlatform.values) platform: const _NoTransitionsBuilder()}),
              splashFactory: NoSplash.splashFactory,
            )
          : theme,
      child: child,
    );
  }
}

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) => child;
}
