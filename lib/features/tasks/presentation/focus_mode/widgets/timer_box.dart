import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/utils/duration_extensions.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_notifier.dart';

/// The single timer of the minimal layout, the mini timer and the tray: the time left until the target (`+` when over),
/// or the time spent on a task without one.
(String text, bool overdue) focusTimerText(FocusModeState state) {
  final target = state.currentTask?.targetDurationMinutes;
  final elapsed = state.currentTaskDuration;
  if (target == null) return (elapsed.toClockString(), false);
  final remaining = Duration(minutes: target) - elapsed;
  return remaining.isNegative ? ('+${remaining.toClockString()}', true) : (remaining.toClockString(), false);
}

/// Labeled timer value used in focus mode.
class TimerBox extends StatelessWidget {
  const TimerBox({super.key, required this.label, required this.value, required this.semanticsLabel, this.color, this.outlined = false});

  final String label;
  final String value;

  /// Read by screen readers instead of [label] and [value]. In whole minutes, so it changes at most once a minute.
  final String semanticsLabel;

  /// Overrides text and border colour, e.g. to highlight an overdue task.
  final Color? color;

  /// Outlined boxes use the surface colour with a border; filled boxes use a container colour.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contentColor = color ?? theme.colorScheme.onSurface;

    return Semantics(
      label: semanticsLabel,
      container: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: outlined ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: outlined ? Border.all(color: color ?? theme.colorScheme.outlineVariant) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelMedium?.copyWith(color: contentColor)),
            const SizedBox(height: 4),
            // Shrinks instead of breaking the digits apart with large text.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: theme.textTheme.titleLarge?.copyWith(color: contentColor)),
            ),
          ],
        ),
      ),
    );
  }
}

/// What screen readers hear instead of the single timer of [focusTimerText]; it changes at most once a minute.
String focusTimerSemanticsLabel(AppLocalizations l10n, FocusModeState state) {
  final target = state.currentTask?.targetDurationMinutes;
  final elapsed = state.currentTaskDuration;
  if (target == null) return l10n.focusSemanticsTask(elapsed.inMinutes);
  final remaining = Duration(minutes: target) - elapsed;
  return remaining.isNegative ? l10n.focusSemanticsOverdue((-remaining).inMinutes) : l10n.focusSemanticsRemaining(wholeMinutesLeft(remaining));
}

/// Minutes of a countdown as they are read out: a started minute still counts.
int wholeMinutesLeft(Duration remaining) => (remaining.inSeconds / Duration.secondsPerMinute).ceil();

/// Total time of the current focus session.
class SessionTimer extends StatelessWidget {
  const SessionTimer({super.key, required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TimerBox(label: l10n.focusTimerSession, value: duration.toClockString(), semanticsLabel: l10n.focusSemanticsSession(duration.inMinutes));
  }
}

/// Time spent on the current task, or the time remaining until / exceeding its target.
class TaskTimer extends StatelessWidget {
  const TaskTimer({super.key, required this.elapsed, this.targetMinutes});

  final Duration elapsed;
  final int? targetMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final target = targetMinutes;
    if (target == null) {
      return TimerBox(label: l10n.focusTimerTask, value: elapsed.toClockString(), semanticsLabel: l10n.focusSemanticsTask(elapsed.inMinutes), outlined: true);
    }

    final remaining = Duration(minutes: target) - elapsed;
    if (remaining.isNegative) {
      return TimerBox(
        label: l10n.focusTimerOverdue,
        value: '+${remaining.toClockString()}',
        semanticsLabel: l10n.focusSemanticsOverdue((-remaining).inMinutes),
        color: Theme.of(context).colorScheme.error,
        outlined: true,
      );
    }
    return TimerBox(label: l10n.focusTimerRemaining, value: remaining.toClockString(), semanticsLabel: l10n.focusSemanticsRemaining(wholeMinutesLeft(remaining)), outlined: true);
  }
}
