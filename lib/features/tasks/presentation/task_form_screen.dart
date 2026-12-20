// Full-screen create and edit form for one-off tasks.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/utils/date_labels.dart';
import '../../../core/utils/notification_log.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/empty_state.dart';
import '../../categories/presentation/category_picker.dart';
import '../../reminders/application/reminder_providers.dart';
import '../application/task_form_controller.dart';
import '../application/tasks_providers.dart';
import '../domain/task_item.dart';

/// Full-screen task editor.
class TaskFormScreen extends ConsumerStatefulWidget {
  /// Creates a new task form or loads [taskId] for editing.
  const TaskFormScreen({super.key, this.taskId, this.initialDueDate});

  /// ID of the task being edited.
  final String? taskId;
  final CalendarDate? initialDueDate;
  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _notes;
  CalendarDate? _due;
  int? _plannedStartMinutes;
  int? _plannedDurationMinutes;
  Priority _priority = Priority.none;
  String? _category;
  String? _error;
  bool _saving = false;
  bool _dirty = false;
  bool _loaded = false;
  TaskItem? _item;
  bool _reminderEnabled = false;
  DateTime? _reminderAt;

  String _formatMinutes(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0
        ? 12
        : hour > 12
        ? hour - 12
        : hour;
    return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
  }

  @override
  void initState() {
    super.initState();
    _title = TextEditingController()..addListener(_markDirty);
    _notes = TextEditingController()..addListener(_markDirty);
    _due = widget.initialDueDate;
    _loaded = widget.taskId == null;
    if (widget.taskId != null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _markDirty() {
    if (mounted) {
      setState(() {
        if (_loaded) _dirty = true;
      });
    }
  }

  Future<void> _load() async {
    try {
      await ref.read(taskFormControllerProvider.notifier).load(widget.taskId!);
      final reminder = await ref
          .read(reminderRepositoryProvider)
          .getForCommitment(widget.taskId!);
      final state = ref.read(taskFormControllerProvider);
      if (!mounted) return;
      state.whenOrNull(
        data: (item) {
          if (item != null)
            setState(() {
              _item = item;
              _title.text = item.commitment.title;
              _notes.text = item.commitment.notes ?? '';
              _due = item.commitment.dueDate;
              _plannedStartMinutes = item.commitment.plannedStartMinutes;
              _plannedDurationMinutes = item.commitment.plannedDurationMinutes;
              _priority = item.commitment.priority;
              _category = item.commitment.categoryId;
              _reminderEnabled = reminder?.enabled ?? false;
              _reminderAt = reminder?.scheduledAt?.toLocal();
              _dirty = false;
              _loaded = true;
            });
        },
        error: (error, _) => setState(
          () => _error = error is NotFoundException
              ? 'This task could not be found.'
              : 'Could not load this task.',
        ),
      );
    } on Exception {
      if (mounted) setState(() => _error = 'Could not load this task.');
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your unsaved task changes will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      setState(() => _error = 'Add a task title before saving.');
      return;
    }
    if (_reminderEnabled &&
        _reminderAt != null &&
        !_reminderAt!.isAfter(ref.read(clockProvider).now())) {
      setState(() => _error = 'Choose a reminder time in the future.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final taskId = await ref
          .read(taskFormControllerProvider.notifier)
          .save(
            id: widget.taskId,
            title: _title.text,
            notes: _notes.text,
            dueDate: _due,
            priority: _priority,
            categoryId: _category,
            plannedStartMinutes: _plannedStartMinutes,
            plannedDurationMinutes: _plannedDurationMinutes,
          );
      try {
        final reminders = ref.read(reminderRepositoryProvider);
        if (_reminderEnabled && _reminderAt != null) {
          await reminders.saveTaskReminder(taskId, _reminderAt!);
        } else if (widget.taskId != null) {
          await reminders.disable(taskId);
        }
      } on Exception catch (error) {
        NotificationLog.error('Task reminder scheduling failed: $error');
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error is ValidationException
                    ? 'Task saved, but the reminder failed: ${error.message}'
                    : 'Task saved, but its reminder could not be scheduled.',
              ),
            ),
          );
      }
      if (mounted) context.pop();
    } on Exception catch (error) {
      setState(
        () => _error = error is ValidationException
            ? error.message
            : error is NotFoundException
            ? error.message
            : 'Could not save this task.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setReminderEnabled(bool enabled) async {
    if (!enabled) {
      setState(() {
        _reminderEnabled = false;
        _dirty = true;
      });
      return;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Enable notifications?'),
        content: const Text(
          'Lockin needs notification permission to remind you about this task. You can change this later in system settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    final notifications = ref.read(localNotificationServiceProvider);
    bool granted;
    try {
      granted = await notifications.requestPermission();
    } catch (error) {
      NotificationLog.error('Task reminder permission request failed: $error');
      granted = false;
    }
    if (!granted) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Notifications are off, so this reminder cannot be delivered.',
            ),
            action: SnackBarAction(
              label: 'Open settings',
              onPressed: notifications.openNotificationSettings,
            ),
          ),
        );
      return;
    }
    final now = ref.read(clockProvider).now().toLocal();
    final suggestion = _due == null
        ? now.add(const Duration(hours: 1))
        : DateTime(_due!.year, _due!.month, _due!.day, 9);
    setState(() {
      _reminderEnabled = true;
      _reminderAt ??= suggestion;
      _dirty = true;
    });
  }

  void _changeDue(CalendarDate? date) {
    setState(() {
      _due = date;
      if (_reminderEnabled && date != null && _reminderAt != null) {
        _reminderAt = DateTime(
          date.year,
          date.month,
          date.day,
          _reminderAt!.hour,
          _reminderAt!.minute,
        );
      }
      _dirty = true;
    });
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Delete ${_item?.commitment.title ?? 'task'}?'),
        content: const Text(
          'This task and its completion history will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref
            .read(taskFormControllerProvider.notifier)
            .delete(widget.taskId!);
        if (mounted) context.pop();
      } on Exception {
        if (mounted) setState(() => _error = 'Could not delete this task.');
      }
    }
  }

  Future<void> _archive() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Archive task?'),
        content: const Text(
          'The task will leave your active lists. Its history will remain saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(taskRepositoryProvider).archive(widget.taskId!);
      if (mounted) context.pop();
    } on Exception {
      if (mounted) setState(() => _error = 'Could not archive this task.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    if (widget.taskId != null && !_loaded && _error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.error_outline,
          title: 'Task unavailable',
          message: _error,
          actionLabel: 'Back to tasks',
          onAction: () => context.pop(),
        ),
      );
    }
    if (widget.taskId != null && !_loaded && _error == null)
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const LockinEyebrow('Mission control'),
              Text(widget.taskId == null ? 'New task' : 'Edit task'),
            ],
          ),
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () async {
              if (await _confirmDiscard() && context.mounted) context.pop();
            },
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            if (widget.taskId != null)
              PopupMenuButton<String>(
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'archive',
                    child: Text('Archive task'),
                  ),
                  PopupMenuItem(
                    value: 'completion',
                    child: Text(
                      _item?.isCompleted == true
                          ? 'Mark as open'
                          : 'Mark as completed',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete task'),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'archive') {
                    await _archive();
                  } else if (value == 'delete')
                    await _delete();
                  else {
                    try {
                      await ref
                          .read(taskFormControllerProvider.notifier)
                          .setCompleted(
                            widget.taskId!,
                            !(_item?.isCompleted ?? false),
                          );
                      await _load();
                    } on Exception {
                      if (mounted) {
                        setState(() => _error = 'Could not update this task.');
                      }
                    }
                  }
                },
              ),
            TextButton(
              onPressed: _saving ? null : _save,
              child: const Text('Save'),
            ),
          ],
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(AppConstants.spacing24),
            children: [
              TextFormField(
                controller: _title,
                autofocus: widget.taskId == null,
                maxLength: 120,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'A title is required.'
                    : value.trim().length > 120
                    ? 'Use 120 characters or fewer.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  counterText: '',
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_title.text.length}/120',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notes,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Text('Due date', style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final entry in <(String, CalendarDate?)>[
                    ('Today', today),
                    ('Tomorrow', today.addDays(1)),
                    ('Next week', today.addDays(7)),
                    ('No date', null),
                  ])
                    ChoiceChip(
                      label: Text(entry.$1),
                      selected: _due == entry.$2,
                      onSelected: (_) => _changeDue(entry.$2),
                    ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _due == null ? 'No due date' : dateLabel(_due!, today),
                    ),
                  ),
                  if (_due != null)
                    IconButton(
                      tooltip: 'Clear due date',
                      onPressed: () => _changeDue(null),
                      icon: const Icon(Icons.clear),
                    ),
                  OutlinedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _due == null
                            ? DateTime(today.year, today.month, today.day)
                            : DateTime(_due!.year, _due!.month, _due!.day),
                        firstDate: DateTime(
                          today.year - 1,
                          today.month,
                          today.day,
                        ),
                        lastDate: DateTime(
                          today.year + 5,
                          today.month,
                          today.day,
                        ),
                      );
                      if (picked != null)
                        _changeDue(CalendarDate.fromDateTime(picked));
                    },
                    child: const Text('Pick a date'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Time block (optional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: _plannedStartMinutes,
                      decoration: const InputDecoration(
                        labelText: 'Start time',
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('No time'),
                        ),
                        for (
                          var minutes = 6 * 60;
                          minutes <= 23 * 60;
                          minutes += 30
                        )
                          DropdownMenuItem<int?>(
                            value: minutes,
                            child: Text(_formatMinutes(minutes)),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _plannedStartMinutes = value;
                          if (value == null) _plannedDurationMinutes = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: _plannedDurationMinutes,
                      decoration: const InputDecoration(labelText: 'Duration'),
                      items: const [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text('No duration'),
                        ),
                        DropdownMenuItem<int?>(
                          value: 30,
                          child: Text('30 min'),
                        ),
                        DropdownMenuItem<int?>(
                          value: 60,
                          child: Text('1 hour'),
                        ),
                        DropdownMenuItem<int?>(
                          value: 90,
                          child: Text('1 hr 30 min'),
                        ),
                        DropdownMenuItem<int?>(
                          value: 120,
                          child: Text('2 hours'),
                        ),
                      ],
                      onChanged: _plannedStartMinutes == null
                          ? null
                          : (value) =>
                                setState(() => _plannedDurationMinutes = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Priority', style: Theme.of(context).textTheme.titleMedium),
              SegmentedButton<Priority>(
                segments: const [
                  ButtonSegment(value: Priority.none, label: Text('None')),
                  ButtonSegment(value: Priority.low, label: Text('Low')),
                  ButtonSegment(value: Priority.medium, label: Text('Medium')),
                  ButtonSegment(value: Priority.high, label: Text('High')),
                ],
                selected: {_priority},
                onSelectionChanged: (value) => setState(() {
                  _priority = value.first;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: 24),
              Text('Category', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              CategoryPicker(
                selectedId: _category,
                onSelected: (value) => setState(() {
                  _category = value;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Task reminder'),
                subtitle: Text(
                  _reminderEnabled && _reminderAt != null
                      ? 'Remind me on ${MaterialLocalizations.of(context).formatMediumDate(_reminderAt!)} at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_reminderAt!))}'
                      : 'Get one local notification for this task.',
                ),
                value: _reminderEnabled,
                onChanged: _saving ? null : _setReminderEnabled,
              ),
              if (_reminderEnabled && _reminderAt != null) ...[
                const Text(
                  'The reminder date follows changes to the task due date. Adjust it here if needed.',
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final now = ref.read(clockProvider).now().toLocal();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _reminderAt!.isBefore(now)
                                ? DateTime(now.year, now.month, now.day)
                                : _reminderAt!,
                            firstDate: DateTime(now.year, now.month, now.day),
                            lastDate: DateTime(now.year + 5),
                          );
                          if (picked != null)
                            setState(() {
                              _reminderAt = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                _reminderAt!.hour,
                                _reminderAt!.minute,
                              );
                              _dirty = true;
                            });
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: const Text('Reminder date'),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(_reminderAt!),
                        );
                        if (picked != null)
                          setState(() {
                            _reminderAt = DateTime(
                              _reminderAt!.year,
                              _reminderAt!.month,
                              _reminderAt!.day,
                              picked.hour,
                              picked.minute,
                            );
                            _dirty = true;
                          });
                      },
                      child: const Text('Time'),
                    ),
                    IconButton(
                      tooltip: 'Remove reminder',
                      onPressed: () => setState(() {
                        _reminderEnabled = false;
                        _reminderAt = null;
                        _dirty = true;
                      }),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                if (_due != null &&
                    (_reminderAt!.year != _due!.year ||
                        _reminderAt!.month != _due!.month ||
                        _reminderAt!.day != _due!.day))
                  const Text(
                    'The reminder date differs from the task due date.',
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
