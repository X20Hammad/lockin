// Full-screen Quiet Ledger create and edit form for one-off tasks.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/utils/date_labels.dart';
import '../../../core/utils/notification_log.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../categories/presentation/category_picker.dart';
import '../../reminders/application/reminder_providers.dart';
import '../../reminders/domain/reminder_time.dart';
import '../application/task_form_controller.dart';
import '../application/tasks_providers.dart';
import '../domain/task_item.dart';

/// Full-screen task editor.
class TaskFormScreen extends ConsumerStatefulWidget {
  /// Creates a new task form or loads [taskId] for editing.
  const TaskFormScreen({super.key, this.taskId, this.initialDueDate});

  /// ID of the task being edited.
  final String? taskId;

  /// Optional due date preselected for a new task.
  final CalendarDate? initialDueDate;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen>
    with WidgetsBindingObserver {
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
  bool _notificationsEnabled = true;
  bool _pendingReminderAfterSettings = false;
  DateTime? _reminderAt;
  String? _savedTaskId;
  String _persistedTitle = '';
  String _persistedNotes = '';

  bool get _hapticsEnabled =>
      ref.read(interactionPreferencesProvider).hapticsEnabled;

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
    WidgetsBinding.instance.addObserver(this);
    _title = TextEditingController()..addListener(_markDirty);
    _notes = TextEditingController()..addListener(_markDirty);
    _due = widget.initialDueDate;
    _loaded = widget.taskId == null;
    if (widget.taskId != null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _refreshNotificationPermission(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNotificationPermission();
    }
  }

  Future<void> _refreshNotificationPermission() async {
    bool allowed;
    try {
      allowed = await ref
          .read(localNotificationServiceProvider)
          .areNotificationsEnabled();
    } catch (_) {
      allowed = true;
    }
    if (!mounted) return;
    final recovered = _pendingReminderAfterSettings && allowed;
    setState(() {
      _notificationsEnabled = allowed;
      if (recovered) {
        _pendingReminderAfterSettings = false;
        _reminderEnabled = true;
        final now = ref.read(clockProvider).now().toLocal();
        final suggestion = _due == null
            ? now.add(const Duration(hours: 1))
            : DateTime(_due!.year, _due!.month, _due!.day, 9);
        _reminderAt ??= suggestion;
        _dirty = true;
      }
    });
  }

  void _markDirty() {
    if (!mounted || !_loaded || _dirty) return;
    if (_title.text == _persistedTitle && _notes.text == _persistedNotes) {
      return;
    }
    setState(() => _dirty = true);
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
              _persistedTitle = _title.text;
              _persistedNotes = _notes.text;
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
    WidgetsBinding.instance.removeObserver(this);
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.light);
    if (await _confirmDiscard() && mounted) context.pop();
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
                onPressed: () {
                  lockinHaptic(
                    enabled: _hapticsEnabled,
                    kind: LockinHapticKind.selection,
                  );
                  Navigator.pop(dialog, true);
                },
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
    final now = ref.read(clockProvider).now();
    if (_reminderEnabled && _reminderAt != null) {
      final timeError = validateTaskReminderTime(_reminderAt, now);
      if (timeError != null) {
        setState(() => _error = timeError);
        return;
      }
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final taskId = await ref
          .read(taskFormControllerProvider.notifier)
          .save(
            id: widget.taskId ?? _savedTaskId,
            title: _title.text,
            notes: _notes.text,
            dueDate: _due,
            priority: _priority,
            categoryId: _category,
            plannedStartMinutes: _plannedStartMinutes,
            plannedDurationMinutes: _plannedDurationMinutes,
          );
      _savedTaskId = taskId;
      try {
        final reminders = ref.read(reminderRepositoryProvider);
        if (_reminderEnabled && _reminderAt != null) {
          await reminders.saveTaskReminder(taskId, _reminderAt!);
        } else if (widget.taskId != null) {
          await reminders.disable(taskId);
        }
      } on Exception catch (error) {
        NotificationLog.error('Task reminder scheduling failed: $error');
        if (mounted) {
          setState(
            () => _error = error is ValidationException
                ? 'Task saved, but the reminder failed: ${error.message}'
                : 'Task saved, but its reminder could not be scheduled. Try saving again.',
          );
        }
        return;
      }
      if (mounted) {
        lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.medium);
        context.pop();
      }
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
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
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
      if (mounted) {
        setState(() {
          _notificationsEnabled = false;
          _pendingReminderAfterSettings = true;
        });
      }
      return;
    }
    final now = ref.read(clockProvider).now().toLocal();
    final suggestion = _due == null
        ? now.add(const Duration(hours: 1))
        : DateTime(_due!.year, _due!.month, _due!.day, 9);
    setState(() {
      _notificationsEnabled = true;
      _pendingReminderAfterSettings = false;
      _reminderEnabled = true;
      _reminderAt ??= suggestion;
      _dirty = true;
    });
  }

  Future<void> _openNotificationSettings() async {
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.light);
    if (!_reminderEnabled) _pendingReminderAfterSettings = true;
    await ref.read(localNotificationServiceProvider).openNotificationSettings();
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

  Future<void> _selectDueChip(CalendarDate? date) async {
    if (_due == date) return;
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    _changeDue(date);
  }

  Future<void> _pickDueDate(CalendarDate today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due == null
          ? DateTime(today.year, today.month, today.day)
          : DateTime(_due!.year, _due!.month, _due!.day),
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: DateTime(today.year + 5, today.month, today.day),
    );
    if (picked == null) return;
    final date = CalendarDate.fromDateTime(picked);
    if (date == _due) return;
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    _changeDue(date);
  }

  Future<void> _clearDueDate() async {
    if (_due == null) return;
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    _changeDue(null);
  }

  Future<void> _pickReminderDate() async {
    final current = _reminderAt!;
    final now = ref.read(clockProvider).now().toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(now)
          ? DateTime(now.year, now.month, now.day)
          : current,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    setState(() {
      _reminderAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        current.hour,
        current.minute,
      );
      _dirty = true;
    });
  }

  Future<void> _pickReminderTime() async {
    final current = _reminderAt!;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (picked == null) return;
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    setState(() {
      _reminderAt = DateTime(
        current.year,
        current.month,
        current.day,
        picked.hour,
        picked.minute,
      );
      _dirty = true;
    });
  }

  void _removeReminder() {
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    setState(() {
      _reminderEnabled = false;
      _reminderAt = null;
      _dirty = true;
    });
  }

  Future<void> _delete() async {
    final colors = Theme.of(context).extension<LockinColors>()!;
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
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
              foregroundColor: colors.onDanger,
            ),
            onPressed: () {
              lockinHaptic(
                enabled: _hapticsEnabled,
                kind: LockinHapticKind.selection,
              );
              Navigator.pop(dialog, true);
            },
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
            onPressed: () {
              lockinHaptic(
                enabled: _hapticsEnabled,
                kind: LockinHapticKind.selection,
              );
              Navigator.pop(dialog, true);
            },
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
      return LockinPage(
        contentWidth: LockinPageContentWidth.form,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        appBarTitle: 'Edit task',
        appBarLeading: IconButton(
          tooltip: 'Back',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back),
        ),
        body: LockinEmptyState(
          icon: Icons.error_outline,
          title: 'Task unavailable',
          message: _error!,
          actionLabel: 'Back to tasks',
          onAction: _handleBack,
          danger: true,
        ),
      );
    }
    if (widget.taskId != null && !_loaded && _error == null) {
      return LockinPage(
        contentWidth: LockinPageContentWidth.form,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        appBarTitle: 'Edit task',
        appBarLeading: IconButton(
          tooltip: 'Back',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back),
        ),
        body: const _TaskFormSkeleton(),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) context.pop();
      },
      child: LockinPage(
        contentWidth: LockinPageContentWidth.form,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        appBarTitle: widget.taskId == null ? 'New task' : 'Edit task',
        appBarLeading: IconButton(
          tooltip: 'Back',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back),
        ),
        appBarActions: [
          if (widget.taskId != null)
            PopupMenuButton<String>(
              tooltip: 'Task actions',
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
                } else if (value == 'delete') {
                  await _delete();
                } else {
                  final willComplete = !(_item?.isCompleted ?? false);
                  try {
                    await ref
                        .read(taskFormControllerProvider.notifier)
                        .setCompleted(widget.taskId!, willComplete);
                    lockinHaptic(
                      enabled: _hapticsEnabled,
                      success: willComplete,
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
          const SizedBox(width: 0),
        ],
        body: _buildForm(context, today),
      ),
    );
  }

  Widget _buildForm(BuildContext context, CalendarDate today) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final layout = LockinLayout.of(context);
    final topPadding = layout.windowClass == LockinWindowClass.compact
        ? LockinSpacing.space4
        : LockinSpacing.space5;
    final stacked =
        MediaQuery.sizeOf(context).width < 420 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.4;
    final timeError = _reminderEnabled && _reminderAt != null
        ? validateTaskReminderTime(_reminderAt, ref.read(clockProvider).now())
        : null;

    final startField = DropdownButtonFormField<int?>(
      initialValue: _plannedStartMinutes,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Start time'),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('No time')),
        for (var minutes = 6 * 60; minutes <= 23 * 60; minutes += 30)
          DropdownMenuItem<int?>(
            value: minutes,
            child: Text(_formatMinutes(minutes)),
          ),
      ],
      onChanged: (value) {
        if (value == _plannedStartMinutes) return;
        lockinHaptic(
          enabled: _hapticsEnabled,
          kind: LockinHapticKind.selection,
        );
        setState(() {
          _plannedStartMinutes = value;
          if (value == null) _plannedDurationMinutes = null;
          _dirty = true;
        });
      },
    );
    final durationField = DropdownButtonFormField<int?>(
      initialValue: _plannedDurationMinutes,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Duration'),
      items: const [
        DropdownMenuItem<int?>(value: null, child: Text('No duration')),
        DropdownMenuItem<int?>(value: 30, child: Text('30 min')),
        DropdownMenuItem<int?>(value: 60, child: Text('1 hour')),
        DropdownMenuItem<int?>(value: 90, child: Text('1 hr 30 min')),
        DropdownMenuItem<int?>(value: 120, child: Text('2 hours')),
      ],
      onChanged: _plannedStartMinutes == null
          ? null
          : (value) {
              if (value == _plannedDurationMinutes) return;
              lockinHaptic(
                enabled: _hapticsEnabled,
                kind: LockinHapticKind.selection,
              );
              setState(() {
                _plannedDurationMinutes = value;
                _dirty = true;
              });
            },
    );

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
            ),
            const SizedBox(height: LockinSpacing.space4),
            TextField(
              controller: _notes,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Due date'),
            const SizedBox(height: LockinSpacing.space1),
            Wrap(
              spacing: LockinSpacing.space2,
              runSpacing: LockinSpacing.space1,
              children: [
                for (final entry in <(String, CalendarDate?)>[
                  ('Today', today),
                  ('Tomorrow', today.addDays(1)),
                  ('Next week', today.addDays(7)),
                  ('No date', null),
                ])
                  lockinChoiceChip(
                    context: context,
                    label: entry.$1,
                    selected: _due == entry.$2,
                    onTap: () => _selectDueChip(entry.$2),
                  ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space2),
            Wrap(
              spacing: LockinSpacing.space2,
              runSpacing: LockinSpacing.space1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _due == null ? 'No due date' : dateLabel(_due!, today),
                  style: typography.bodyM.copyWith(color: colors.ink),
                ),
                if (_due != null)
                  IconButton(
                    tooltip: 'Clear due date',
                    onPressed: _clearDueDate,
                    icon: const Icon(Icons.clear),
                  ),
                OutlinedButton(
                  onPressed: () => _pickDueDate(today),
                  child: const Text('Pick a date'),
                ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Time block (optional)'),
            const SizedBox(height: LockinSpacing.space1),
            if (stacked) ...[
              startField,
              const SizedBox(height: LockinSpacing.space4),
              durationField,
            ] else
              Row(
                children: [
                  Expanded(child: startField),
                  const SizedBox(width: LockinSpacing.space2),
                  Expanded(child: durationField),
                ],
              ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Priority'),
            const SizedBox(height: LockinSpacing.space1),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<Priority>(
                segments: const [
                  ButtonSegment(value: Priority.none, label: Text('None')),
                  ButtonSegment(value: Priority.low, label: Text('Low')),
                  ButtonSegment(value: Priority.medium, label: Text('Medium')),
                  ButtonSegment(value: Priority.high, label: Text('High')),
                ],
                selected: {_priority},
                onSelectionChanged: (value) {
                  final next = value.first;
                  if (next == _priority) return;
                  lockinHaptic(
                    enabled: _hapticsEnabled,
                    kind: LockinHapticKind.selection,
                  );
                  setState(() {
                    _priority = next;
                    _dirty = true;
                  });
                },
              ),
            ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Category'),
            const SizedBox(height: LockinSpacing.space1),
            CategoryPicker(
              selectedId: _category,
              onSelected: (value) {
                if (value == _category) return;
                lockinHaptic(
                  enabled: _hapticsEnabled,
                  kind: LockinHapticKind.selection,
                );
                setState(() {
                  _category = value;
                  _dirty = true;
                });
              },
            ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Reminder'),
            const SizedBox(height: LockinSpacing.space3),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Task reminder',
                        style: typography.bodyL.copyWith(color: colors.ink),
                      ),
                      const SizedBox(height: LockinSpacing.space1),
                      Text(
                        _reminderEnabled && _reminderAt != null
                            ? 'Remind me on ${MaterialLocalizations.of(context).formatMediumDate(_reminderAt!)} at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_reminderAt!))}'
                            : 'Get one local notification for this task.',
                        style: typography.bodyS.copyWith(
                          color: colors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: LockinSpacing.space2),
                Switch.adaptive(
                  value: _reminderEnabled,
                  onChanged: _saving ? null : _setReminderEnabled,
                ),
              ],
            ),
            if (!_notificationsEnabled) ...[
              Padding(
                padding: const EdgeInsets.only(top: LockinSpacing.space2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: LockinDimensions.iconControl,
                      color: colors.danger,
                    ),
                    const SizedBox(width: LockinSpacing.space2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications are off, so this reminder cannot be delivered.',
                            style: typography.bodyS.copyWith(color: colors.ink),
                          ),
                          TextButton(
                            key: const ValueKey<String>(
                              'task-reminder-open-settings',
                            ),
                            onPressed: _openNotificationSettings,
                            child: const Text('Open settings'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_reminderEnabled && _reminderAt != null) ...[
              Text(
                'Follows the due date unless you change it.',
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
              const SizedBox(height: LockinSpacing.space2),
              Wrap(
                spacing: LockinSpacing.space2,
                runSpacing: LockinSpacing.space2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickReminderDate,
                    icon: const Icon(
                      Icons.calendar_today,
                      size: LockinDimensions.iconControl,
                    ),
                    label: const Text('Reminder date'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickReminderTime,
                    icon: const Icon(
                      Icons.schedule,
                      size: LockinDimensions.iconControl,
                    ),
                    label: const Text('Time'),
                  ),
                  IconButton(
                    tooltip: 'Remove reminder',
                    onPressed: _removeReminder,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              if (timeError != null)
                Padding(
                  padding: const EdgeInsets.only(top: LockinSpacing.space2),
                  child: Text(
                    timeError,
                    key: const ValueKey<String>('task-reminder-time-error'),
                    style: typography.bodyS.copyWith(color: colors.danger),
                  ),
                ),
              if (_due != null &&
                  (_reminderAt!.year != _due!.year ||
                      _reminderAt!.month != _due!.month ||
                      _reminderAt!.day != _due!.day))
                Padding(
                  padding: const EdgeInsets.only(top: LockinSpacing.space2),
                  child: Text(
                    'The reminder date differs from the task due date.',
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: LockinSpacing.space4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: LockinDimensions.iconControl,
                      color: colors.danger,
                    ),
                    const SizedBox(width: LockinSpacing.space2),
                    Expanded(
                      child: Text(
                        _error!,
                        style: typography.bodyM.copyWith(color: colors.danger),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: LockinSpacing.space8),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving…' : 'Save task'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskFormSkeleton extends StatelessWidget {
  const _TaskFormSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: LockinSpacing.space4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LockinSkeleton(height: 14, width: 90),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: 48),
        SizedBox(height: LockinSpacing.space4),
        LockinSkeleton(height: 14, width: 120),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: 96),
        SizedBox(height: LockinSpacing.space8),
        LockinSkeleton(height: 20, width: 100),
        SizedBox(height: LockinSpacing.space3),
        Row(
          children: [
            LockinSkeleton(height: 32, width: 64),
            SizedBox(width: LockinSpacing.space2),
            LockinSkeleton(height: 32, width: 88),
            SizedBox(width: LockinSpacing.space2),
            LockinSkeleton(height: 32, width: 84),
          ],
        ),
        SizedBox(height: LockinSpacing.space8),
        LockinSkeleton(height: 20, width: 120),
        SizedBox(height: LockinSpacing.space3),
        LockinSkeleton(height: 48),
      ],
    ),
  );
}
