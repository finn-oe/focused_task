import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/features/tasks/domain/entities/task.dart';

/// Round "done" checkbox of a task, with a 48 dp target on every platform.
class TaskDoneCheckbox extends ConsumerWidget {
  const TaskDoneCheckbox({super.key, required this.task});

  final TaskEntity task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Checkbox(
      value: task.isCompleted,
      shape: const CircleBorder(),
      // Desktop themes shrink and compact controls; keep the full target.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      semanticLabel: task.isCompleted ? l10n.taskMarkNotDone(task.title) : l10n.taskMarkDone(task.title),
      onChanged: (_) => ref.read(planModeNotifierProvider.notifier).toggleTaskCompletion(task),
    );
  }
}
