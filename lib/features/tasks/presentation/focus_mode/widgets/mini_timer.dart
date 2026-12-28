import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/focus_notifier.dart';
import 'package:focused_task/features/tasks/presentation/focus_mode/widgets/timer_box.dart';

/// Content of the 320×120 always-on-top window: task, timer, pause, complete and the way back.
class MiniTimer extends ConsumerWidget {
  const MiniTimer({super.key, required this.state, required this.onExpand, required this.onPauseResume, required this.onComplete});

  final FocusModeState state;
  final VoidCallback onExpand;
  final VoidCallback onPauseResume;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final task = state.currentTask;
    final (timer, overdue) = focusTimerText(state);
    final color = overdue ? theme.colorScheme.error : (state.isPaused ? theme.colorScheme.onSurfaceVariant : null);

    // The window has no title bar, so any free spot moves it.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => ref.read(desktopShellProvider).startDragging(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(task?.title ?? l10n.focusNoUnfinishedTasks, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                  ),
                  IconButton(tooltip: l10n.focusMiniExpand, visualDensity: VisualDensity.compact, iconSize: 20, onPressed: onExpand, icon: const Icon(Icons.open_in_full)),
                ],
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        label: focusTimerSemanticsLabel(l10n, state),
                        excludeSemantics: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            timer,
                            key: const Key('focusMiniTimer'),
                            style: theme.textTheme.headlineLarge?.copyWith(color: color),
                          ),
                        ),
                      ),
                    ),
                    if (task != null) ...[
                      IconButton.filledTonal(
                        tooltip: state.isPaused ? l10n.focusResume : l10n.focusPause,
                        onPressed: onPauseResume,
                        icon: Icon(state.isPaused ? Icons.play_arrow : Icons.pause),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(tooltip: l10n.focusCompleteTask, onPressed: onComplete, icon: const Icon(Icons.check)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
