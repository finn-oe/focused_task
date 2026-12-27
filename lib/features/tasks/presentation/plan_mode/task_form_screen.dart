import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/routing/app_router.dart';
import 'package:focused_task/core/ui/keyboard.dart';
import 'package:focused_task/core/ui/layout.dart';
import 'package:focused_task/core/utils/date_utils.dart';
import 'package:focused_task/core/utils/duration_extensions.dart';
import 'package:focused_task/features/recurrence/domain/repeat_pattern.dart';
import 'package:focused_task/features/recurrence/presentation/repeat_labels.dart';
import 'package:focused_task/features/recurrence/presentation/task_repeat_screen.dart';
import 'package:focused_task/features/tasks/domain/entities/task.dart';
import 'package:focused_task/features/tasks/domain/entities/task_draft.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/plan_notifier.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/task_schedule_screen.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/widgets/task_form/category_picker.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/widgets/task_form/duration_picker.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/widgets/task_form/sub_task_editor.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/widgets/schedule_labels.dart';
import 'package:focused_task/features/tasks/presentation/plan_mode/widgets/task_form/task_form_fields.dart';

/// Adds a task, or edits [task] (also past ones).
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.task, this.onClose});

  final TaskEntity? task;

  /// Set when the form is a pane beside the plan instead of its own page: called instead of popping.
  final VoidCallback? onClose;

  @override
  ConsumerState<TaskFormScreen> createState() => TaskFormScreenState();
}

/// Public so the plan's side pane can ask about unsaved changes.
class TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TaskDraft _initial;
  late TaskDraft _draft;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  /// Set once the form saved or the user confirmed discarding, so leaving doesn't ask again.
  bool _leaving = false;

  bool get _isEditMode => widget.task != null;

  bool get hasChanges => !_leaving && _draft != _initial;

  /// Bumped when the form reloads its task, so the fields with their own state start over.
  int _revision = 0;

  bool get _isPane => widget.onClose != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _initial = TaskDraft.fromTask(task);
    } else {
      // New tasks go to the day shown in the plan, but never into the past, and into the category the list is
      // filtered by.
      final today = clock.now().dateOnly;
      final plan = ref.read(planModeNotifierProvider);
      final planDay = plan.selectedDay;
      _initial = TaskDraft.empty(planDay.isBefore(today) ? today : planDay, categoryId: plan.view == PlanView.list ? plan.categoryFilter : null);
    }
    _draft = _initial;
    _titleController = TextEditingController(text: _initial.title);
    _descriptionController = TextEditingController(text: _initial.description);
    if (task != null && task.isRecurring) _loadRepeat(task);
  }

  /// In the side pane the task can change while the form is open (ticked, moved): a form without changes follows.
  @override
  void didUpdateWidget(TaskFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final task = widget.task;
    final old = oldWidget.task;
    if (task == null || old == null || _draft != _initial) return;
    final next = TaskDraft.fromTask(task).copyWith(repeat: _initial.repeat);
    if (next == _initial && task.timeSpent == old.timeSpent) return;
    _initial = next;
    _draft = next;
    _titleController.text = next.title;
    _descriptionController.text = next.description;
    _revision++;
  }

  /// The repeat of an occurrence comes from its recurring task (#24).
  Future<void> _loadRepeat(TaskEntity task) async {
    final repeat = await ref.read(planModeNotifierProvider.notifier).repeatOf(task);
    if (!mounted || repeat == null) return;
    setState(() {
      _initial = _initial.copyWith(repeat: repeat);
      if (_draft.repeat == null) _draft = _draft.copyWith(repeat: repeat);
    });
  }

  Future<void> _editRepeat() async {
    final request = TaskRepeatRequest(repeat: _draft.repeat, day: _draft.date, isOccurrence: widget.task?.isRecurring ?? false);
    final result = await context.push<TaskRepeatResult>(AppRoutes.taskRepeat, extra: request);
    if (result != null && mounted) _update(result.repeat == null ? _draft.copyWith(clearRepeat: true) : _draft.copyWith(repeat: result.repeat));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _update(TaskDraft draft) => setState(() => _draft = draft);

  void _leave() {
    setState(() => _leaving = true);
    if (widget.onClose case final onClose?) {
      onClose();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _editSchedule() async {
    final task = widget.task;
    final request = TaskScheduleRequest(
      schedule: _draft.schedule,
      day: _draft.date,
      targetMinutes: _draft.targetMinutes,
      timeSpent: task == null ? Duration.zero : Duration(milliseconds: task.timeSpent),
    );
    final schedule = await context.push<TaskSchedule>(AppRoutes.taskSchedule, extra: request);
    if (schedule != null && mounted) _update(_draft.copyWith(schedule: schedule));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    var scope = RepeatScope.onlyThis;
    // An edited occurrence (#24): only this one, or this and the following ones? A changed repeat always applies to
    // the following ones.
    if ((widget.task?.isRecurring ?? false) && hasChanges) {
      if (_draft.repeat != _initial.repeat) {
        scope = RepeatScope.thisAndFuture;
      } else {
        final chosen = await showDialog<RepeatScope>(context: context, builder: (context) => const _RepeatScopeDialog());
        if (chosen == null || !mounted) return;
        scope = chosen;
      }
    }
    await ref.read(planModeNotifierProvider.notifier).saveDraft(_draft, id: widget.task?.id, scope: scope);
    if (mounted) _leave();
  }

  Future<void> _duplicate() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(planModeNotifierProvider.notifier).duplicateDraft(_draft);
    if (mounted) _leave();
  }

  Future<void> _delete() async {
    final task = widget.task!;
    if (task.isRecurring) {
      final scope = await showDialog<RepeatScope>(
        context: context,
        builder: (context) => _DeleteOccurrenceDialog(task: task),
      );
      if (scope == null || !mounted) return;
      final notifier = ref.read(planModeNotifierProvider.notifier);
      await (scope == RepeatScope.onlyThis ? notifier.deleteTask(task.id) : notifier.deleteTaskAndFuture(task));
      if (mounted) _leave();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteTaskDialog(task: task),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(planModeNotifierProvider.notifier).deleteTask(task.id);
    if (mounted) _leave();
  }

  /// `true` without unsaved changes, or once the user agreed to lose them.
  Future<bool> confirmDiscardChanges() async {
    if (!hasChanges) return true;
    final discard = await showDialog<bool>(context: context, builder: (context) => const _DiscardChangesDialog());
    return discard == true;
  }

  Future<void> _confirmDiscard() async {
    if (await confirmDiscardChanges() && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = widget.task;

    return PopScope(
      canPop: _leaving || !hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !_isPane,
          leading: _isPane ? IconButton(key: const Key('taskPaneClose'), tooltip: l10n.commonClose, icon: const Icon(Icons.close), onPressed: _confirmDiscard) : null,
          title: Text(_isEditMode ? l10n.taskFormEditTitle : l10n.taskFormAddTitle),
          actions: [
            if (_isEditMode) ...[
              IconButton(tooltip: l10n.taskFormDuplicateTooltip, icon: const Icon(Icons.copy_outlined), onPressed: _duplicate),
              IconButton(
                tooltip: l10n.taskFormDeleteTooltip,
                icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                onPressed: _delete,
              ),
            ],
            // Reachable while the keyboard covers the bottom button (#56).
            IconButton(key: const Key('taskFormSaveAction'), tooltip: l10n.taskFormSave, icon: const Icon(Icons.check), onPressed: _save),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            key: ValueKey(_revision),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            children: [
              TaskTitleField(
                controller: _titleController,
                autofocus: !_isEditMode,
                onChanged: (value) => _update(_draft.copyWith(title: value)),
              ),
              const SizedBox(height: 16),
              TaskDateField(
                date: _draft.date,
                onChanged: (date) => _update(_draft.copyWith(date: date)),
              ),
              _Section(title: l10n.taskFormDurationLabel),
              DurationPicker(
                minutes: _draft.targetMinutes,
                onChanged: (minutes) => _update(minutes == null ? _draft.copyWith(clearTarget: true) : _draft.copyWith(targetMinutes: minutes)),
              ),
              _Section(title: l10n.taskFormCategory),
              CategoryPicker(
                categoryId: _draft.categoryId,
                onChanged: (id) => _update(id == null ? _draft.copyWith(clearCategory: true) : _draft.copyWith(categoryId: id)),
              ),
              _Section(title: l10n.taskFormPriority),
              PrioritySelector(
                priority: _draft.priority,
                onChanged: (priority) => _update(_draft.copyWith(priority: priority)),
              ),
              _Section(title: l10n.taskFormSubTasks),
              SubTaskEditor(
                initialTodos: _initial.todos,
                onChanged: (todos) => _update(_draft.copyWith(todos: todos)),
              ),
              const SizedBox(height: 24),
              TextFormField(
                onTapOutside: unfocusOnTapOutside,
                controller: _descriptionController,
                decoration: InputDecoration(labelText: l10n.taskFormDescriptionLabel, border: const OutlineInputBorder()),
                maxLines: 4,
                minLines: 2,
                onChanged: (value) => _update(_draft.copyWith(description: value)),
              ),
              const SizedBox(height: 16),
              // Optional extras behind one tap, so the basics above stay quick to reach (#10).
              _ScheduleTile(schedule: _draft.schedule, onTap: _editSchedule),
              const SizedBox(height: 8),
              _RepeatTile(repeat: _draft.repeat, onTap: _editRepeat),
              if (task != null) ...[const SizedBox(height: 16), _TrackedTimeTile(task: task)],
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: _save,
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.taskFormSave)),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Schedule & reminder" with a one-line summary; opens the sub-page.
class _ScheduleTile extends ConsumerWidget {
  const _ScheduleTile({required this.schedule, required this.onTap});

  final TaskSchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(reminderSettingsProvider);
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListTile(
        key: const Key('taskFormSchedule'),
        leading: const Icon(Icons.event_note_outlined),
        title: Text(context.l10n.taskFormSchedule),
        subtitle: Text(scheduleSummary(context, schedule, settings, now: clock.now())),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// "Repeat" with a one-line summary; opens the sub-page (#24).
class _RepeatTile extends StatelessWidget {
  const _RepeatTile({required this.repeat, required this.onTap});

  final RepeatPattern? repeat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListTile(
        key: const Key('taskFormRepeat'),
        leading: const Icon(Icons.repeat),
        title: Text(context.l10n.taskFormRepeat),
        subtitle: Text(repeatSummary(context, repeat)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// Asks whether a change to an occurrence applies only to it or also to the following ones.
class _RepeatScopeDialog extends StatelessWidget {
  const _RepeatScopeDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.taskRepeatScopeTitle),
      content: Text(l10n.taskRepeatScopeMessage),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        TextButton(key: const Key('repeatScopeFuture'), onPressed: () => Navigator.of(context).pop(RepeatScope.thisAndFuture), child: Text(l10n.taskRepeatScopeThisAndFuture)),
        FilledButton(key: const Key('repeatScopeOnlyThis'), onPressed: () => Navigator.of(context).pop(RepeatScope.onlyThis), child: Text(l10n.taskRepeatScopeOnlyThis)),
      ],
    );
  }
}

/// Asks whether to delete only this occurrence or also the following ones.
class _DeleteOccurrenceDialog extends StatelessWidget {
  const _DeleteOccurrenceDialog({required this.task});

  final TaskEntity task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final destructive = FilledButton.styleFrom(backgroundColor: colorScheme.error, foregroundColor: colorScheme.onError);
    return AlertDialog(
      title: Text(l10n.taskRepeatDeleteTitle),
      content: Text(l10n.taskRepeatDeleteMessage(task.title)),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        TextButton(key: const Key('repeatDeleteFuture'), onPressed: () => Navigator.of(context).pop(RepeatScope.thisAndFuture), child: Text(l10n.taskRepeatScopeThisAndFuture)),
        FilledButton(
          key: const Key('repeatDeleteOnlyThis'),
          style: destructive,
          onPressed: () => Navigator.of(context).pop(RepeatScope.onlyThis),
          child: Text(l10n.taskRepeatScopeOnlyThis),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

/// Asks before deleting; names the tracked time, which stays in the statistics.
class _DeleteTaskDialog extends StatelessWidget {
  const _DeleteTaskDialog({required this.task});

  final TaskEntity task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tracked = task.elapsedAt(clock.now());
    return AlertDialog(
      title: Text(l10n.taskFormDeleteTitle),
      content: Text(tracked > Duration.zero ? l10n.taskFormDeleteMessageTracked(task.title, tracked.toFormattedString()) : l10n.taskFormDeleteMessage(task.title)),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, foregroundColor: Theme.of(context).colorScheme.onError),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.commonDelete),
        ),
      ],
    );
  }
}

class _DiscardChangesDialog extends StatelessWidget {
  const _DiscardChangesDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.taskFormDiscardTitle),
      content: Text(l10n.taskFormDiscardMessage),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.taskFormKeepEditing)),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.taskFormDiscard)),
      ],
    );
  }
}

/// Tracked time of [task] with a button to add time manually (e.g. work done without the app).
class _TrackedTimeTile extends ConsumerStatefulWidget {
  const _TrackedTimeTile({required this.task});

  final TaskEntity task;

  @override
  ConsumerState<_TrackedTimeTile> createState() => _TrackedTimeTileState();
}

class _TrackedTimeTileState extends ConsumerState<_TrackedTimeTile> {
  late Duration _tracked = widget.task.elapsedAt(clock.now());

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 0, minute: 30),
      helpText: context.l10n.taskFormAddTimeTitle,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked == null) return;
    final duration = Duration(hours: picked.hour, minutes: picked.minute);
    if (duration == Duration.zero) return;

    await ref.read(planModeNotifierProvider.notifier).addManualTime(task: widget.task, duration: duration);
    if (mounted) setState(() => _tracked += duration);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final add = TextButton.icon(onPressed: _addTime, icon: const Icon(Icons.more_time), label: Text(l10n.taskFormAddTime));
    // With large text the button doesn't fit beside the time.
    final stacked = textScaleOf(context) > 1.3;
    final tracked = Text(_tracked.toFormattedString());
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListTile(
        title: Text(l10n.taskFormTrackedTime),
        subtitle: stacked ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tracked, add]) : tracked,
        trailing: stacked ? null : add,
      ),
    );
  }
}
