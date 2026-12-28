// Full-screen Quiet Ledger create, edit, and details form for recurring habits.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/domain/recurrence.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/utils/notification_log.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../categories/presentation/category_picker.dart';
import '../../reminders/application/reminder_providers.dart';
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
  bool _saving = false;
  bool _dirty = false;
  bool _loaded = false;
  bool _reminderEnabled = false;
  bool _removeReminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  String _persistedTitle = '';
  String _persistedNotes = '';

  bool get _hapticsEnabled =>
      ref.read(interactionPreferencesProvider).hapticsEnabled;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController()..addListener(_markDirty);
    _notes = TextEditingController()..addListener(_markDirty);
    _target = TextEditingController(text: '1')..addListener(_markDirty);
    _frequency = TextEditingController(text: '3')..addListener(_markDirty);
    _start = ref.read(todayProvider);
    _loaded = widget.habitId == null;
    if (widget.habitId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  void _markDirty() {
    if (!mounted || !_loaded || _dirty) return;
    if (_title.text == _persistedTitle && _notes.text == _persistedNotes) {
      return;
    }
    setState(() => _dirty = true);
  }

  Future<void> _load() async {
    if (widget.habitId == null) return;
    if (mounted && _error != null) {
      setState(() => _error = null);
    }
    ref.invalidate(habitDetailsProvider(widget.habitId!));
    try {
      final item = await ref.read(habitDetailsProvider(widget.habitId!).future);
      final reminder = await ref
          .read(reminderRepositoryProvider)
          .getForCommitment(widget.habitId!);
      if (!mounted) return;
      if (item == null) {
        setState(() => _error = 'This habit is unavailable.');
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
        _persistedTitle = _title.text;
        _persistedNotes = _notes.text;
        _loaded = true;
        _dirty = false;
      });
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Could not load this habit.');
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
      if (mounted) {
        lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.medium);
        context.pop();
      }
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

  Future<void> _pickStartDate(CalendarDate today) async {
    final current = _start ?? today;
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(current.year, current.month, current.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 5),
    );
    if (selected == null) return;
    final date = CalendarDate.fromDateTime(selected);
    if (date == _start) return;
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.selection);
    setState(() {
      _start = date;
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return await showDialog<bool>(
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

  Future<void> _handleBack() async {
    lockinHaptic(enabled: _hapticsEnabled, kind: LockinHapticKind.light);
    if (await _confirmDiscard() && mounted) context.pop();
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
      builder: (dialog) {
        final colors = Theme.of(dialog).extension<LockinColors>()!;
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: archive
                  ? null
                  : FilledButton.styleFrom(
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
              child: Text(archive ? 'Archive' : 'Delete'),
            ),
          ],
        );
      },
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
    final today = ref.watch(todayProvider);
    final pageTitle = widget.habitId == null ? 'New habit' : 'Habit details';
    final backButton = IconButton(
      tooltip: 'Back',
      onPressed: _handleBack,
      icon: const Icon(Icons.arrow_back),
    );
    if (widget.habitId != null && !_loaded && _error != null) {
      final unavailable = _error == 'This habit is unavailable.';
      return LockinPage(
        contentWidth: LockinPageContentWidth.form,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        appBarTitle: pageTitle,
        appBarLeading: backButton,
        body: LockinEmptyState(
          icon: Icons.error_outline,
          title: unavailable ? 'Habit unavailable' : 'Could not load habit',
          message: _error!,
          actionLabel: unavailable ? 'Back to habits' : 'Try again',
          onAction: () {
            lockinHaptic(
              enabled: _hapticsEnabled,
              kind: unavailable
                  ? LockinHapticKind.light
                  : LockinHapticKind.selection,
            );
            if (unavailable) {
              context.pop();
            } else {
              _load();
            }
          },
          danger: true,
        ),
      );
    }
    if (widget.habitId != null && !_loaded && _error == null) {
      return LockinPage(
        contentWidth: LockinPageContentWidth.form,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        appBarTitle: pageTitle,
        appBarLeading: backButton,
        body: const _HabitFormSkeleton(),
      );
    }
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
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) context.pop();
      },
      child: LockinPage(
        contentWidth: LockinPageContentWidth.form,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        appBarTitle: pageTitle,
        appBarLeading: backButton,
        appBarActions: [
          if (_item != null)
            PopupMenuButton<String>(
              tooltip: 'Habit actions',
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'archive', child: Text('Archive')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
              onSelected: (value) => _destructiveAction(value == 'archive'),
            ),
        ],
        body: _buildForm(context, today, streak),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    CalendarDate today,
    HabitStreak? streak,
  ) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final layout = LockinLayout.of(context);
    final topPadding = layout.windowClass == LockinWindowClass.compact
        ? LockinSpacing.space4
        : LockinSpacing.space5;
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              autofocus: widget.habitId == null,
              maxLength: 120,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'A habit name is required.'
                  : value.trim().length > 120
                  ? 'Use 120 characters or fewer.'
                  : null,
              decoration: const InputDecoration(labelText: 'Habit name'),
            ),
            const SizedBox(height: LockinSpacing.space4),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Start date'),
            const SizedBox(height: LockinSpacing.space1),
            Material(
              color: colors.inputBackground,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: colors.inputBorder),
              ),
              child: InkWell(
                onTap: () => _pickStartDate(today),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: LockinDimensions.fieldHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: LockinSpacing.space3,
                      vertical: LockinSpacing.space3,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _start!.format(),
                            style: typography.bodyL.copyWith(color: colors.ink),
                          ),
                        ),
                        const SizedBox(width: LockinSpacing.space2),
                        Icon(
                          Icons.calendar_today,
                          size: LockinDimensions.iconControl,
                          color: colors.inkSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: LockinSpacing.space8),
            const LockinFormSectionLabel('Schedule'),
            const SizedBox(height: LockinSpacing.space1),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<RecurrenceType>(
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
                onSelectionChanged: (selection) {
                  final next = selection.first;
                  if (next == _type) return;
                  lockinHaptic(
                    enabled: _hapticsEnabled,
                    kind: LockinHapticKind.selection,
                  );
                  setState(() {
                    _type = next;
                    _dirty = true;
                  });
                },
              ),
            ),
            if (_type == RecurrenceType.weekdays) ...[
              const SizedBox(height: LockinSpacing.space4),
              Wrap(
                spacing: LockinSpacing.space2,
                runSpacing: LockinSpacing.space1,
                children: [
                  for (var day = 1; day <= 7; day++)
                    _weekdayChip(
                      day,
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
                ],
              ),
            ],
            if (_type == RecurrenceType.timesPerWeek ||
                _type == RecurrenceType.everyNDays) ...[
              const SizedBox(height: LockinSpacing.space4),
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
            ],
            const SizedBox(height: LockinSpacing.space4),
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
              selectedId: _categoryId,
              onSelected: (value) {
                if (value == _categoryId) return;
                lockinHaptic(
                  enabled: _hapticsEnabled,
                  kind: LockinHapticKind.selection,
                );
                setState(() {
                  _categoryId = value;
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
                        'Habit reminder',
                        style: typography.bodyL.copyWith(color: colors.ink),
                      ),
                      const SizedBox(height: LockinSpacing.space1),
                      Text(
                        'Remind me at ${_reminderTime.format(context)} on scheduled days.',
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
            if (_reminderEnabled) ...[
              const SizedBox(height: LockinSpacing.space2),
              Wrap(
                spacing: LockinSpacing.space2,
                runSpacing: LockinSpacing.space2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _reminderTime,
                      );
                      if (time == null ||
                          (time.hour == _reminderTime.hour &&
                              time.minute == _reminderTime.minute)) {
                        return;
                      }
                      lockinHaptic(
                        enabled: _hapticsEnabled,
                        kind: LockinHapticKind.selection,
                      );
                      setState(() {
                        _reminderTime = time;
                        _dirty = true;
                      });
                    },
                    icon: const Icon(
                      Icons.schedule,
                      size: LockinDimensions.iconControl,
                    ),
                    label: const Text('Change reminder time'),
                  ),
                  if (_item != null)
                    IconButton(
                      tooltip: 'Remove reminder',
                      onPressed: () {
                        lockinHaptic(
                          enabled: _hapticsEnabled,
                          kind: LockinHapticKind.selection,
                        );
                        setState(() {
                          _reminderEnabled = false;
                          _removeReminder = true;
                          _dirty = true;
                        });
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
            ],
            if (streak != null) ...[
              const SizedBox(height: LockinSpacing.space8),
              const LockinFormSectionLabel('Consistency'),
              const SizedBox(height: LockinSpacing.space2),
              _StreakSummary(streak: streak),
              const SizedBox(height: LockinSpacing.space8),
              const LockinFormSectionLabel('Recent history'),
              const SizedBox(height: LockinSpacing.space2),
              for (final completion in _item!.completions.reversed.take(14))
                Padding(
                  padding: const EdgeInsets.only(bottom: LockinSpacing.space1),
                  child: Text(
                    '${completion.date.format()} · ${completion.count} / ${_item!.commitment.targetCount}',
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
              child: Text(_saving ? 'Saving…' : 'Save habit'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekdayChip(int day, String label) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final selected = _weekdays.contains(day);
    return FilterChip(
      key: ValueKey('habit-weekday-$day'),
      label: Text(label),
      selected: selected,
      onSelected: (enabled) {
        lockinHaptic(
          enabled: _hapticsEnabled,
          kind: LockinHapticKind.selection,
        );
        setState(() {
          enabled ? _weekdays.add(day) : _weekdays.remove(day);
          _dirty = true;
        });
      },
      showCheckmark: false,
      backgroundColor: colors.canvas,
      selectedColor: colors.ink,
      disabledColor: colors.disabledSurface,
      side: BorderSide(color: colors.borderInteractive),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: typography.labelM.copyWith(
        color: selected ? colors.onPrimary : colors.ink,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

class _HabitFormSkeleton extends StatelessWidget {
  const _HabitFormSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: LockinSpacing.space4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LockinSkeleton(height: 48),
        SizedBox(height: LockinSpacing.space4),
        LockinSkeleton(height: 96),
        SizedBox(height: LockinSpacing.space8),
        LockinSkeleton(height: 20, width: 100),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: 48),
        SizedBox(height: LockinSpacing.space8),
        LockinSkeleton(height: 20, width: 110),
        SizedBox(height: LockinSpacing.space3),
        Wrap(
          spacing: LockinSpacing.space2,
          runSpacing: LockinSpacing.space2,
          children: [
            LockinSkeleton(height: 32, width: 64),
            LockinSkeleton(height: 32, width: 88),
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

class _StreakSummary extends StatelessWidget {
  const _StreakSummary({required this.streak});
  final HabitStreak streak;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final body = typography.bodyM.copyWith(color: colors.ink);
    final note = typography.bodyS.copyWith(color: colors.inkSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current streak: ${streak.current} · Longest: ${streak.longest}',
          style: body,
        ),
        const SizedBox(height: LockinSpacing.space1),
        Text(
          'Completed days: ${streak.totalCompletedDays} · ${streak.completionPercent.toStringAsFixed(0)}% completion',
          style: body,
        ),
        const SizedBox(height: LockinSpacing.space1),
        Text(
          'Weekly consistency: ${streak.weeklyConsistency.toStringAsFixed(0)}%',
          style: body,
        ),
        const SizedBox(height: LockinSpacing.space2),
        Text(
          streak.graceDate == null
              ? 'One missed scheduled day per Monday–Sunday week can be forgiven without adding a completion.'
              : 'Grace day used on ${streak.graceDate!.format()}. It preserves the streak without counting as a completion.',
          style: note,
        ),
      ],
    );
  }
}
