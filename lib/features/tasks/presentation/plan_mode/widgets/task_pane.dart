import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/features/tasks/domain/entities/task.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/plan_notifier.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/task_form_screen.dart';

/// Which task the plan's side pane shows. `null` = nothing selected.
class TaskPaneSelection {
  const TaskPaneSelection._(this.task, this.formKey);

  /// `null` = a new task.
  final TaskEntity? task;

  /// Reaches the form's unsaved-changes state; a new key per selection, so another task starts with a fresh form.
  final GlobalKey<TaskFormScreenState> formKey;

  bool get hasChanges => formKey.currentState?.hasChanges ?? false;
}

/// Owns the side pane of the two-pane plan. The task tiles find it with [TaskPaneScope.maybeOf].
class TaskPaneController extends ValueNotifier<TaskPaneSelection?> {
  TaskPaneController() : super(null);

  /// Shows [task] (`null` = a new one), after asking about unsaved changes to the shown one.
  Future<void> open(TaskEntity? task) async {
    final shown = value;
    if (shown != null && task != null && shown.task?.id == task.id) return;
    if (!await close()) return;
    value = TaskPaneSelection._(task, GlobalKey<TaskFormScreenState>());
  }

  /// Empties the pane. `false` when the user keeps editing.
  Future<bool> close() async {
    final form = value?.formKey.currentState;
    if (form != null && !await form.confirmDiscardChanges()) return false;
    value = null;
    return true;
  }

  void clear() => value = null;
}

/// Present while the plan shows the task form beside the list.
class TaskPaneScope extends InheritedWidget {
  const TaskPaneScope({super.key, required this.controller, required super.child});

  final TaskPaneController controller;

  static TaskPaneController? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<TaskPaneScope>()?.controller;

  @override
  bool updateShouldNotify(TaskPaneScope oldWidget) => oldWidget.controller != controller;
}

/// Opens [task] in the side pane if there is one, otherwise on the full-screen form.
void openTaskForm(BuildContext context, TaskEntity? task) {
  final pane = TaskPaneScope.maybeOf(context);
  if (pane != null) {
    pane.open(task);
  } else {
    context.push(AppRoutes.taskForm, extra: task);
  }
}

/// Goes to [location] (which leaves the plan); asks first when the side pane has unsaved changes.
Future<void> leavePlanFor(BuildContext context, String location) async {
  final router = GoRouter.of(context);
  final pane = TaskPaneScope.maybeOf(context);
  if (pane != null && !await pane.close()) return;
  router.go(location);
}

/// The side pane: the selected task's form, or a hint.
class TaskPane extends ConsumerWidget {
  const TaskPane({super.key, required this.selection, required this.onClose});

  final TaskPaneSelection? selection;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = this.selection;
    if (selection == null) {
      final theme = Theme.of(context);
      return Scaffold(
        key: const Key('planPaneEmpty'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.planPaneHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    final id = selection.task?.id;
    // Moved away or deleted from the list: saving a form without changes would bring the old values back.
    ref.listen(planModeNotifierProvider, (previous, next) {
      bool contains(PlanModeState? state) => state?.tasks.any((task) => task.id == id) ?? false;
      if (id != null && !next.isLoading && contains(previous) && !contains(next) && !selection.hasChanges) onClose();
    });
    // The newest version of the task, so a form without changes follows what happens in the list.
    final current = id == null ? null : ref.watch(planModeNotifierProvider.select((state) => state.tasks.where((task) => task.id == id).firstOrNull));
    return TaskFormScreen(key: selection.formKey, task: current ?? selection.task, onClose: onClose);
  }
}
