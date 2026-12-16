// Dedicated focus timer screen with task choice, durable controls, and history.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/clock_provider.dart';
import '../../reminders/application/reminder_providers.dart';
import '../application/focus_controller.dart';
import '../application/focus_providers.dart';
import '../domain/focus_session.dart';
import '../domain/focus_timer.dart';
import 'widgets/focus_controls.dart';
import 'widgets/focus_duration_selector.dart';
import 'widgets/focus_session_summary.dart';
import 'widgets/focus_task_selector.dart';
import 'widgets/focus_timer_display.dart';

/// Full-screen task-linked focus timer.
class FocusScreen extends ConsumerStatefulWidget {
  /// Creates a focus screen, optionally preselecting a task.
  const FocusScreen({super.key, this.taskId});

  /// Optional task selected by a task tile or Today action.
  final String? taskId;
  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  late final TextEditingController _customDuration;
  late String? _taskId = widget.taskId;
  int _minutes = 25;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _customDuration = TextEditingController();
  }

  @override
  void dispose() {
    _customDuration.dispose();
    super.dispose();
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
      try {
        final allowed = await ref
            .read(localNotificationServiceProvider)
            .requestPermission();
        if (!allowed && mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notifications are off. The timer will still run while Lockin is open.',
              ),
            ),
          );
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notifications are unavailable. The timer will still run.',
              ),
            ),
          );
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await ref
        .read(focusControllerProvider.notifier)
        .start(focusDurationSeconds(minutes), taskId: _taskId);
    if (mounted)
      setState(() {
        _busy = false;
        _error = ref.read(focusControllerProvider).error;
      });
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
        title: const Text('Focus'),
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
            const SizedBox(height: 12),
            if (active || session?.status == FocusSessionStatus.completed)
              Center(
                child: FocusTimerDisplay(
                  remainingSeconds: active ? remaining : 0,
                  totalSeconds: session!.plannedDurationSeconds,
                ),
              ),
            if (active) ...[
              const SizedBox(height: 20),
              Center(
                child: Text(
                  session!.taskTitle ?? 'General focus',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              Center(
                child: Text(
                  session.status == FocusSessionStatus.paused
                      ? 'Paused'
                      : 'Stay with this task.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
            if (session?.status == FocusSessionStatus.completed ||
                session?.status == FocusSessionStatus.cancelled) ...[
              FocusSessionSummary(session: session!),
              const SizedBox(height: 24),
            ],
            if (!active) ...[
              if (session == null ||
                  session.status == FocusSessionStatus.cancelled)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Choose a task or begin a general focus session.',
                    ),
                  ),
                ),
              FocusTaskSelector(
                selectedId: _taskId,
                enabled: !active,
                onSelected: (id) => setState(() => _taskId = id),
              ),
              const SizedBox(height: 20),
              FocusDurationSelector(
                minutes: _minutes,
                customController: _customDuration,
                enabled: !active,
                onSelected: (value) => setState(() {
                  _minutes = value;
                  _customDuration.clear();
                }),
              ),
            ],
            const SizedBox(height: 24),
            Center(
              child: FocusControls(
                session: session,
                busy: _busy,
                onStart: _start,
                onPause: controller.pause,
                onResume: controller.resume,
                onFinish: controller.finish,
                onCancel: () => _cancel(controller),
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
            const SizedBox(height: 28),
            Text(
              'Recent sessions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            ref
                .watch(focusHistoryProvider)
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) =>
                      const Text('Session history could not load.'),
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
