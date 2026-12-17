// Dedicated focus timer screen with task choice, durable controls, and history.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/utils/notification_log.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../reminders/application/reminder_providers.dart';
import '../application/focus_controller.dart';
import '../application/focus_providers.dart';
import '../domain/focus_session.dart';
import '../domain/focus_timer.dart';
import 'widgets/focus_controls.dart';
import 'widgets/focus_duration_selector.dart';
import 'widgets/focus_blocking_summary.dart';
import 'widgets/focus_session_summary.dart';
import 'widgets/focus_task_selector.dart';
import 'widgets/focus_timer_display.dart';
import '../application/enhanced_focus_preferences.dart';
import '../../profile/application/profile_providers.dart';

/// Full-screen task-linked focus timer.
class FocusScreen extends ConsumerStatefulWidget {
  /// Creates a focus screen, optionally preselecting a task.
  const FocusScreen({super.key, this.taskId});

  /// Optional task selected by a task tile or Today action.
  final String? taskId;
  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _customDuration;
  late String? _taskId = widget.taskId;
  int _minutes = 25;
  bool _busy = false;
  String? _error;
  Timer? _breakTicker;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;
  int _longBreakAfter = 4;
  String _mode = 'Deep work';
  int _breakTotalSeconds = 0;
  int _breakRemainingSeconds = 0;
  bool _breakActive = false;
  bool _enhancedLoaded = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _customDuration = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadEnhancedSettings(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _breakTicker?.cancel();
    _customDuration.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshBreak();
  }

  void _loadEnhancedSettings() {
    if (!mounted) return;
    final preferences = ref.read(enhancedFocusPreferencesProvider);
    setState(() {
      _shortBreakMinutes = preferences.shortBreakMinutes;
      _longBreakMinutes = preferences.longBreakMinutes;
      _longBreakAfter = preferences.longBreakAfter;
      _mode = preferences.mode;
      _enhancedLoaded = true;
      _minutes =
          ref.read(personalizationProvider).value?.preferredFocusMinutes ??
          _minutes;
    });
    _refreshBreak();
  }

  void _refreshBreak() {
    final preferences = ref.read(enhancedFocusPreferencesProvider);
    final endsAt = preferences.breakEndsAtEpochMillis;
    final total = preferences.breakTotalSeconds;
    if (endsAt <= 0 || total <= 0) {
      _breakTicker?.cancel();
      _breakActive = false;
      _breakRemainingSeconds = 0;
      return;
    }
    final remaining =
        ((endsAt - DateTime.now().millisecondsSinceEpoch + 999) ~/ 1000).clamp(
          0,
          total,
        );
    if (remaining == 0) {
      preferences.clearBreak();
      preferences.saveBreakPhase('Focus');
      _breakTicker?.cancel();
      if (mounted) {
        setState(() {
          _breakActive = false;
          _breakRemainingSeconds = 0;
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _breakActive = true;
        _breakTotalSeconds = total;
        _breakRemainingSeconds = remaining;
      });
    }
    _breakTicker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      _refreshBreak();
    });
  }

  Future<void> _startBreak() async {
    final preferences = ref.read(enhancedFocusPreferencesProvider);
    await preferences.incrementCompletedIntervals();
    final completed = preferences.completedIntervals;
    final isLong = completed % _longBreakAfter == 0;
    final minutes = isLong ? _longBreakMinutes : _shortBreakMinutes;
    final total = minutes * 60;
    final endsAt = DateTime.now().millisecondsSinceEpoch + total * 1000;
    await preferences.saveBreak(totalSeconds: total, endsAtEpochMillis: endsAt);
    await preferences.saveBreakPhase(isLong ? 'Long break' : 'Short break');
    if (mounted) {
      setState(() {
        _breakActive = true;
        _breakTotalSeconds = total;
        _breakRemainingSeconds = total;
      });
      _refreshBreak();
    }
  }

  Future<void> _skipBreak() async {
    final preferences = ref.read(enhancedFocusPreferencesProvider);
    await preferences.clearBreak();
    await preferences.saveBreakPhase('Focus');
    _breakTicker?.cancel();
    _breakTicker = null;
    if (mounted) {
      setState(() {
        _breakActive = false;
        _breakRemainingSeconds = 0;
      });
    }
  }

  Future<void> _start() async {
    final custom = int.tryParse(_customDuration.text);
    final minutes = custom ?? _minutes;
    if (minutes < 1 || minutes > 240) {
      setState(() => _error = 'Choose a duration from 1 to 240 minutes.');
      return;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Focus completion alert'),
        content: const Text(
          'Allow Lockin to send a local notification when this focus session ends?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Continue without alerts'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Enable alert'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (accepted == true) {
      final notifications = ref.read(localNotificationServiceProvider);
      try {
        final allowed = await notifications.requestPermission();
        if (!allowed && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Notifications are off. The timer will still run while Lockin is open.',
              ),
              action: SnackBarAction(
                label: 'Open settings',
                onPressed: notifications.openNotificationSettings,
              ),
            ),
          );
        }
      } catch (error) {
        NotificationLog.error('Focus alert permission request failed: $error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notifications are unavailable. The timer will still run.',
              ),
            ),
          );
        }
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await ref
        .read(enhancedFocusPreferencesProvider)
        .save(
          shortBreakMinutes: _shortBreakMinutes,
          longBreakMinutes: _longBreakMinutes,
          longBreakAfter: _longBreakAfter,
          mode: _mode,
        );
    await ref
        .read(focusControllerProvider.notifier)
        .start(focusDurationSeconds(minutes), taskId: _taskId);
    if (mounted) {
      setState(() {
        _busy = false;
        _error = ref.read(focusControllerProvider).error;
      });
    }
  }

  Future<void> _cancel(FocusController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cancel this focus session?'),
        content: const Text('The session will be saved as cancelled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep focusing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Cancel session'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(focusControllerProvider);
    final session = state.session;
    final active =
        session?.status == FocusSessionStatus.running ||
        session?.status == FocusSessionStatus.paused;
    final controller = ref.read(focusControllerProvider.notifier);
    final remaining =
        session?.remainingSeconds(ref.watch(clockProvider).now()) ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Immersive timer'), Text('Focus')],
        ),
        leading: IconButton(
          tooltip: 'Close focus screen',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey('focus-screen'),
          padding: const EdgeInsets.all(AppConstants.spacing24),
          children: [
            if (active || session?.status == FocusSessionStatus.completed)
              LockinPanel(
                accent: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacing16,
                  vertical: AppConstants.spacing24,
                ),
                child: Column(
                  children: [
                    const LockinEyebrow('Deep work mode'),
                    const SizedBox(height: AppConstants.spacing8),
                    FocusTimerDisplay(
                      remainingSeconds: active ? remaining : 0,
                      totalSeconds: session!.plannedDurationSeconds,
                      label: _mode,
                    ),
                    if (active) ...[
                      const SizedBox(height: AppConstants.spacing8),
                      Text(
                        session.taskTitle ?? 'General focus',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppConstants.spacing4),
                      Text(
                        session.status == FocusSessionStatus.paused
                            ? 'Session paused'
                            : 'Stay with this task.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            if (session?.status == FocusSessionStatus.completed ||
                session?.status == FocusSessionStatus.cancelled) ...[
              const SizedBox(height: AppConstants.spacing16),
              FocusSessionSummary(session: session!),
            ],
            if (_breakActive) ...[
              const SizedBox(height: AppConstants.spacing16),
              LockinPanel(
                accent: true,
                padding: const EdgeInsets.all(AppConstants.spacing24),
                child: Column(
                  children: [
                    FocusTimerDisplay(
                      remainingSeconds: _breakRemainingSeconds,
                      totalSeconds: _breakTotalSeconds,
                      label: ref
                          .read(enhancedFocusPreferencesProvider)
                          .breakPhase,
                    ),
                    const SizedBox(height: AppConstants.spacing16),
                    OutlinedButton.icon(
                      onPressed: _skipBreak,
                      icon: const Icon(Icons.skip_next),
                      label: const Text('Skip break'),
                    ),
                  ],
                ),
              ),
            ] else if (session?.status == FocusSessionStatus.completed) ...[
              const SizedBox(height: AppConstants.spacing16),
              LockinPanel(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Start a short or long break, or continue with another Focus session.',
                      ),
                    ),
                    FilledButton(
                      onPressed: _startBreak,
                      child: const Text('Start break'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppConstants.spacing8),
            FocusBlockingSummary(session: session),
            if (!active) ...[
              if (session == null ||
                  session.status == FocusSessionStatus.cancelled)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: AppConstants.spacing16,
                  ),
                  child: LockinEyebrow('Choose your next session'),
                ),
              LockinPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FocusTaskSelector(
                      selectedId: _taskId,
                      enabled: !active,
                      onSelected: (id) => setState(() => _taskId = id),
                    ),
                    const SizedBox(height: AppConstants.spacing20),
                    FocusDurationSelector(
                      minutes: _minutes,
                      customController: _customDuration,
                      enabled: !active,
                      onSelected: (value) => setState(() {
                        _minutes = value;
                        _customDuration.clear();
                      }),
                    ),
                    const SizedBox(height: AppConstants.spacing16),
                    DropdownButtonFormField<String>(
                      initialValue: _mode,
                      decoration: const InputDecoration(
                        labelText: 'Session mode',
                        prefixIcon: Icon(Icons.auto_awesome_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Deep work',
                          child: Text('Deep work'),
                        ),
                        DropdownMenuItem(value: 'Study', child: Text('Study')),
                        DropdownMenuItem(
                          value: 'Creative',
                          child: Text('Creative'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _mode = value);
                      },
                    ),
                    const SizedBox(height: AppConstants.spacing12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _shortBreakMinutes,
                            decoration: const InputDecoration(
                              labelText: 'Short break',
                            ),
                            items: const [
                              DropdownMenuItem(value: 5, child: Text('5 min')),
                              DropdownMenuItem(
                                value: 10,
                                child: Text('10 min'),
                              ),
                              DropdownMenuItem(
                                value: 15,
                                child: Text('15 min'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _shortBreakMinutes = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacing12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _longBreakMinutes,
                            decoration: const InputDecoration(
                              labelText: 'Long break',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 15,
                                child: Text('15 min'),
                              ),
                              DropdownMenuItem(
                                value: 20,
                                child: Text('20 min'),
                              ),
                              DropdownMenuItem(
                                value: 30,
                                child: Text('30 min'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _longBreakMinutes = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacing12),
                    DropdownButtonFormField<int>(
                      initialValue: _longBreakAfter,
                      decoration: const InputDecoration(
                        labelText: 'Long break after',
                      ),
                      items: const [
                        DropdownMenuItem(value: 2, child: Text('2 sessions')),
                        DropdownMenuItem(value: 4, child: Text('4 sessions')),
                        DropdownMenuItem(value: 6, child: Text('6 sessions')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _longBreakAfter = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Center(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: FocusControls(
                  key: ValueKey(session?.status),
                  session: session,
                  busy: _busy,
                  onStart: _start,
                  onPause: controller.pause,
                  onResume: controller.resume,
                  onFinish: controller.finish,
                  onCancel: () => _cancel(controller),
                ),
              ),
            ),
            if (_error != null || state.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error ?? state.error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (state.blockingWarning != null)
              Padding(
                padding: const EdgeInsets.only(top: AppConstants.spacing8),
                child: Text(
                  state.blockingWarning!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 28),
            const LockinSectionHeading(
              title: 'Recent sessions',
              eyebrow: 'History',
            ),
            ref
                .watch(focusHistoryProvider)
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => TextButton.icon(
                    onPressed: () => ref.invalidate(focusHistoryProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Session history could not load. Retry'),
                  ),
                  data: (sessions) => sessions.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('Completed sessions will appear here.'),
                        )
                      : Column(
                          children: [
                            for (final item in sessions)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  item.status == FocusSessionStatus.completed
                                      ? Icons.check_circle_outline
                                      : Icons.cancel_outlined,
                                ),
                                title: Text(item.taskTitle ?? 'General focus'),
                                subtitle: Text(
                                  '${MaterialLocalizations.of(context).formatMediumDate(item.createdAt.toLocal())} · ${item.elapsedSeconds ~/ 60} min',
                                ),
                                trailing: Text(item.status.name),
                              ),
                          ],
                        ),
                ),
          ],
        ),
      ),
    );
  }
}
