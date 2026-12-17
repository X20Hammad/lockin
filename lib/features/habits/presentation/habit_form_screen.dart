// Create, edit, and inspect recurring habits and their consistency details.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/domain/recurrence.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/utils/notification_log.dart';
import '../../reminders/application/reminder_providers.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../categories/presentation/category_picker.dart';
import '../application/habit_form_controller.dart';
import '../application/habits_providers.dart';
import '../domain/habit_item.dart';
import '../domain/habit_streak.dart';

/// Full-screen recurring habit editor and consistency details.
class HabitFormScreen extends ConsumerStatefulWidget {
  /// Creates a habit form or opens the habit identified by [habitId].
  const HabitFormScreen({super.key, this.habitId});

  /// Optional existing habit ID.
  final String? habitId;
  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _target;
  late final TextEditingController _frequency;
  CalendarDate? _start;
  String? _categoryId;
  Priority _priority = Priority.none;
  RecurrenceType _type = RecurrenceType.daily;
  Set<int> _weekdays = {1, 2, 3, 4, 5};
  HabitItem? _item;
  String? _error;
  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  bool _reminderEnabled = false;
  bool _removeReminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    _title = TextEditingController()..addListener(_markDirty);
    _notes = TextEditingController()..addListener(_markDirty);
    _target = TextEditingController(text: '1')..addListener(_markDirty);
    _frequency = TextEditingController(text: '3')..addListener(_markDirty);
    _start = ref.read(todayProvider);
    if (widget.habitId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  void _markDirty() {
    if (mounted && !_loading) setState(() => _dirty = true);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final item = await ref.read(habitDetailsProvider(widget.habitId!).future);
      final reminder = await ref
          .read(reminderRepositoryProvider)
          .getForCommitment(widget.habitId!);
      if (!mounted) return;
      if (item == null) {
        setState(() {
          _loading = false;
          _error = 'This habit is unavailable.';
        });
        return;
      }
      setState(() {
        _item = item;
        _title.text = item.commitment.title;
        _notes.text = item.commitment.notes ?? '';
        _target.text = '${item.commitment.targetCount}';
        _frequency.text =
            '${item.commitment.recurrence.timesPerWeek ?? item.commitment.recurrence.intervalDays ?? 3}';
        _start = item.commitment.startDate;
        _categoryId = item.commitment.categoryId;
        _priority = item.commitment.priority;
        _type = item.commitment.recurrence.type;
        _weekdays = {...item.commitment.recurrence.daysOfWeek};
        _reminderEnabled = reminder?.enabled ?? false;
        if (reminder?.hour != null && reminder?.minute != null) {
          _reminderTime = TimeOfDay(
            hour: reminder!.hour!,
            minute: reminder.minute!,
          );
        }
        _loading = false;
        _dirty = false;
      });
    } on Exception {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not load this habit.';
        });
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _target.dispose();
    _frequency.dispose();
    super.dispose();
  }

  Recurrence _recurrence() => switch (_type) {
    RecurrenceType.daily => Recurrence.daily(),
    RecurrenceType.weekdays => Recurrence.onWeekdays(_weekdays),
    RecurrenceType.timesPerWeek => Recurrence.timesPerWeek(
      int.tryParse(_frequency.text) ?? 0,
    ),
    RecurrenceType.everyNDays => Recurrence.everyNDays(
      int.tryParse(_frequency.text) ?? 0,
    ),
    _ => Recurrence.none(),
  };

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_type == RecurrenceType.weekdays && _weekdays.isEmpty) {
      setState(() => _error = 'Select at least one weekday.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final controller = ref.read(habitFormControllerProvider);
      final recurrence = _recurrence();
      final target = int.parse(_target.text);
      final String habitId;
      if (_item == null) {
        final created = await controller.create(
          title: _title.text,
          notes: _notes.text,
          startDate: _start!,
          recurrence: recurrence,
          targetCount: target,
          priority: _priority,
          categoryId: _categoryId,
        );
        habitId = created.id;
      } else {
        final old = _item!.commitment;
        final updated = await controller.update(
          old.copyWith(
            title: _title.text,
            notes: _notes.text,
            clearNotes: _notes.text.trim().isEmpty,
            startDate: _start!,
            recurrence: recurrence,
            targetCount: target,
            priority: _priority,
            categoryId: _categoryId,
            clearCategoryId: _categoryId == null,
          ),
        );
        habitId = updated.id;
      }
      try {
        final reminders = ref.read(reminderRepositoryProvider);
        if (_removeReminder) {
          await reminders.remove(habitId);
        } else if (_reminderEnabled) {
          await reminders.saveHabitReminder(
            habitId,
            _reminderTime.hour,
            _reminderTime.minute,
          );
        } else if (_item != null) {
          await reminders.disable(habitId);
        }
      } on Exception catch (error) {
        NotificationLog.error('Habit reminder scheduling failed: $error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error is ValidationException
                    ? 'Habit saved, but the reminder failed: ${error.message}'
                    : 'Habit saved, but its reminder could not be scheduled.',
              ),
            ),
          );
        }
      }
      if (mounted) context.pop();
    } on ValidationException catch (error) {
      setState(() => _error = error.message);
    } on Exception catch (_) {
      setState(
        () => _error =
            'Could not save this habit. Check the details and try again.',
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
          'Lockin needs notification permission to remind you when this habit is scheduled.',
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
      NotificationLog.error('Habit reminder permission request failed: $error');
      granted = false;
    }
    if (!granted) {
      if (mounted) {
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
      }
      return;
    }
    setState(() {
      _reminderEnabled = true;
      _removeReminder = false;
      _dirty = true;
    });
  }

  Future<void> _confirmDiscard() async {
    if (!_dirty) {
      context.pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your unsaved habit changes will be lost.'),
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
    );
    if (discard == true && mounted) context.pop();
  }

  Future<void> _destructiveAction(bool archive) async {
    final title = archive
        ? 'Archive habit?'
        : 'Delete ${_item?.commitment.title ?? 'habit'}?';
    final message = archive
        ? 'Archived habits leave your active list. Their history remains saved.'
        : 'This habit and its completion history will be deleted.';
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(archive ? 'Archive' : 'Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      try {
        if (archive) {
          await ref.read(habitRepositoryProvider).archive(widget.habitId!);
        } else {
          await ref.read(habitRepositoryProvider).delete(widget.habitId!);
        }
        if (mounted) context.pop();
      } on Exception {
        if (mounted) {
          setState(
            () => _error = archive
                ? 'Could not archive this habit.'
                : 'Could not delete this habit.',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (widget.habitId != null &&
        !_loading &&
        _item == null &&
        _error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.error_outline,
          title: _error == 'This habit is unavailable.'
              ? 'Habit unavailable'
              : 'Could not load habit',
          message: _error,
          actionLabel: _error == 'This habit is unavailable.'
              ? 'Back to habits'
              : 'Try again',
          onAction: () {
            if (_error == 'This habit is unavailable.') {
              context.pop();
            } else {
              _load();
            }
          },
        ),
      );
    }
    final today = ref.watch(todayProvider);
    final streak = _item == null
        ? null
        : calculateHabitStreak(
            habit: _item!.commitment,
            completions: _item!.completions,
            today: today,
          );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const LockinEyebrow('Consistency system'),
              Text(widget.habitId == null ? 'New habit' : 'Habit details'),
            ],
          ),
          leading: IconButton(
            tooltip: 'Back',
            onPressed: _confirmDiscard,
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            if (_item != null)
              PopupMenuButton<String>(
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'archive', child: Text('Archive')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
                onSelected: (value) => _destructiveAction(value == 'archive'),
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
                autofocus: widget.habitId == null,
                maxLength: 120,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'A habit name is required.'
                    : value.trim().length > 120
                    ? 'Use 120 characters or fewer.'
                    : null,
                decoration: const InputDecoration(labelText: 'Habit name'),
              ),
              TextField(
                controller: _notes,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Start date',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_start!.format()),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: DateTime(
                      _start!.year,
                      _start!.month,
                      _start!.day,
                    ),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(today.year + 5),
                  );
                  if (selected != null) {
                    setState(() {
                      _start = CalendarDate.fromDateTime(selected);
                      _dirty = true;
                    });
                  }
                },
              ),
              Text('Schedule', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<RecurrenceType>(
                segments: const [
                  ButtonSegment(
                    value: RecurrenceType.daily,
                    label: Text('Daily'),
                  ),
                  ButtonSegment(
                    value: RecurrenceType.weekdays,
                    label: Text('Days'),
                  ),
                  ButtonSegment(
                    value: RecurrenceType.timesPerWeek,
                    label: Text('Weekly'),
                  ),
                  ButtonSegment(
                    value: RecurrenceType.everyNDays,
                    label: Text('Interval'),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) => setState(() {
                  _type = selection.first;
                  _dirty = true;
                }),
              ),
              if (_type == RecurrenceType.weekdays)
                Wrap(
                  spacing: 4,
                  children: [
                    for (var day = 1; day <= 7; day++)
                      FilterChip(
                        label: Text(
                          const [
                            '',
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun',
                          ][day],
                        ),
                        selected: _weekdays.contains(day),
                        onSelected: (enabled) => setState(() {
                          enabled ? _weekdays.add(day) : _weekdays.remove(day);
                          _dirty = true;
                        }),
                      ),
                  ],
                ),
              if (_type == RecurrenceType.timesPerWeek ||
                  _type == RecurrenceType.everyNDays)
                TextFormField(
                  controller: _frequency,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final n = int.tryParse(value ?? '');
                    if (n == null) return 'Enter a number.';
                    if (_type == RecurrenceType.timesPerWeek &&
                        (n < 1 || n > 7)) {
                      return 'Choose between 1 and 7 times.';
                    }
                    if (_type == RecurrenceType.everyNDays && n < 2) {
                      return 'Choose at least 2 days.';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: _type == RecurrenceType.timesPerWeek
                        ? 'Times per week (1–7)'
                        : 'Days between (minimum 2)',
                  ),
                ),
              TextFormField(
                controller: _target,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final n = int.tryParse(value ?? '');
                  return n == null || n < 1
                      ? 'Daily target must be at least 1.'
                      : null;
                },
                decoration: const InputDecoration(
                  labelText: 'Daily target count',
                ),
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 16),
              Text('Category', style: Theme.of(context).textTheme.titleMedium),
              CategoryPicker(
                selectedId: _categoryId,
                onSelected: (value) => setState(() {
                  _categoryId = value;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Habit reminder'),
                subtitle: Text(
                  'Remind me at ${_reminderTime.format(context)} on scheduled days.',
                ),
                value: _reminderEnabled,
                onChanged: _saving ? null : _setReminderEnabled,
              ),
              if (_reminderEnabled)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: _reminderTime,
                          );
                          if (time != null) {
                            setState(() {
                              _reminderTime = time;
                              _dirty = true;
                            });
                          }
                        },
                        icon: const Icon(Icons.schedule),
                        label: const Text('Change reminder time'),
                      ),
                    ),
                    if (_item != null)
                      IconButton(
                        tooltip: 'Remove reminder',
                        onPressed: () => setState(() {
                          _reminderEnabled = false;
                          _removeReminder = true;
                          _dirty = true;
                        }),
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              if (streak != null) ...[
                _StreakSummary(streak: streak),
                const SizedBox(height: 16),
                Text(
                  'Recent history',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final completion in _item!.completions.reversed.take(14))
                  Text(
                    '${completion.date.format()} · ${completion.count} / ${_item!.commitment.targetCount}',
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save habit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakSummary extends StatelessWidget {
  const _StreakSummary({required this.streak});
  final HabitStreak streak;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Consistency', style: Theme.of(context).textTheme.titleLarge),
        Text('Current streak: ${streak.current} · Longest: ${streak.longest}'),
        Text(
          'Completed days: ${streak.totalCompletedDays} · ${streak.completionPercent.toStringAsFixed(0)}% completion',
        ),
        Text(
          'Weekly consistency: ${streak.weeklyConsistency.toStringAsFixed(0)}%',
        ),
        Text(
          streak.graceDate == null
              ? 'One missed scheduled day per Monday–Sunday week can be forgiven without adding a completion.'
              : 'Grace day used on ${streak.graceDate!.format()}. It preserves the streak without counting as a completion.',
        ),
      ],
    ),
  );
}
