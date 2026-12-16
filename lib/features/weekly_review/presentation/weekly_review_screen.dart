// Weekly activity summary, saved reflections, and next-week priorities.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/today_provider.dart';
import '../application/weekly_review_providers.dart';
import '../domain/weekly_review.dart';
import '../domain/weekly_review_stats.dart';

/// Dedicated weekly review and planning screen.
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  /// Creates the review screen.
  const WeeklyReviewScreen({super.key});

  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  final _winsController = TextEditingController();
  final _improvementsController = TextEditingController();
  bool _reflectionEdited = false;
  CalendarDate? _reflectionWeek;

  @override
  void dispose() {
    _winsController.dispose();
    _improvementsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final week = ref.watch(selectedReviewWeekProvider);
    final review = ref.watch(weeklyReviewProvider(week));
    final priorities = ref.watch(weeklyPrioritiesProvider(week));
    final stats = ref.watch(weeklyReviewStatsProvider);
    if (_reflectionWeek != week) {
      _reflectionWeek = week;
      _reflectionEdited = false;
    }
    review.whenData((value) {
      if (!_reflectionEdited) _setReflection(value);
    });
    final today = ref.watch(todayProvider);
    final currentMonday = today.addDays(1 - today.weekday);
    final isCurrentWeek = week == currentMonday;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly review')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppConstants.spacing16, AppConstants.spacing8, AppConstants.spacing16, AppConstants.spacing32),
        children: [
          _WeekHeader(week: week, isCurrent: isCurrentWeek),
          const SizedBox(height: AppConstants.spacing16),
          stats.when(
            loading: () => const Center(child: Padding(padding: EdgeInsets.all(AppConstants.spacing24), child: CircularProgressIndicator())),
            error: (error, _) => const _InlineMessage(message: 'Weekly activity could not load.'),
            data: (value) => _WeeklyOverview(stats: value),
          ),
          const SizedBox(height: AppConstants.spacing24),
          Text('Reflect on your week', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppConstants.spacing8),
          TextField(controller: _winsController, onChanged: (_) => _reflectionEdited = true, minLines: 3, maxLines: 5, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'What went well?', hintText: 'Write down the wins you want to remember.', border: OutlineInputBorder(), alignLabelWithHint: true)),
          const SizedBox(height: AppConstants.spacing12),
          TextField(controller: _improvementsController, onChanged: (_) => _reflectionEdited = true, minLines: 3, maxLines: 5, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'What could be improved?', hintText: 'Note what you want to try differently.', border: OutlineInputBorder(), alignLabelWithHint: true)),
          const SizedBox(height: AppConstants.spacing8),
          Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: () => _saveReflection(week), child: const Text('Save reflections'))),
          const SizedBox(height: AppConstants.spacing24),
          Text("Next week's priorities", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppConstants.spacing4),
          Text('Choose a few things to focus on. They stay here and are not added as tasks.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppConstants.spacing8),
          priorities.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => const _InlineMessage(message: 'Priorities could not load.'),
            data: (items) => items.isEmpty
                ? const _InlineMessage(message: 'No priorities saved for this week yet.')
                : _PriorityList(week: week, items: items),
          ),
          const SizedBox(height: AppConstants.spacing8),
          OutlinedButton.icon(onPressed: () => _editPriority(week), icon: const Icon(Icons.add), label: const Text('Add a priority')),
        ],
      ),
    );
  }

  void _setReflection(WeeklyReview? review) {
    _winsController.text = review?.wins ?? '';
    _improvementsController.text = review?.improvements ?? '';
  }

  Future<void> _saveReflection(CalendarDate week) async {
    try {
      await ref.read(weeklyReviewRepositoryProvider).saveReflection(week, _winsController.text, _improvementsController.text);
      if (!mounted) return;
      setState(() => _reflectionEdited = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reflections saved.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save reflections. Try again.')));
    }
  }

  Future<void> _editPriority(CalendarDate week, [WeeklyPriority? priority]) async {
    final controller = TextEditingController(text: priority?.title ?? '');
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: Text(priority == null ? 'Add a priority' : 'Edit priority'),
      content: TextField(controller: controller, autofocus: true, maxLength: 160, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'What matters next week?')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save'))],
    ));
    controller.dispose();
    if (value == null || value.trim().isEmpty) return;
    try {
      final repository = ref.read(weeklyReviewRepositoryProvider);
      if (priority == null) {
        await repository.addPriority(week, value);
      } else {
        await repository.updatePriority(priority.id, value);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save this priority.')));
    }
  }
}

class _WeekHeader extends ConsumerWidget {
  const _WeekHeader({required this.week, required this.isCurrent});
  final CalendarDate week;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final end = week.addDays(6);
    final today = ref.watch(todayProvider);
    final currentWeek = today.addDays(1 - today.weekday);
    return Row(children: [
      IconButton(tooltip: 'Previous week', onPressed: () => ref.read(selectedReviewWeekProvider.notifier).previous(), icon: const Icon(Icons.chevron_left)),
      Expanded(child: Column(children: [Text('${week.format()} – ${end.format()}', style: Theme.of(context).textTheme.titleMedium), if (!isCurrent) TextButton(onPressed: () => ref.read(selectedReviewWeekProvider.notifier).current(), child: const Text('Return to this week'))])),
      IconButton(tooltip: 'Next week', onPressed: week < currentWeek ? () => ref.read(selectedReviewWeekProvider.notifier).next() : null, icon: const Icon(Icons.chevron_right)),
    ]);
  }
}

class _WeeklyOverview extends StatelessWidget {
  const _WeeklyOverview({required this.stats});
  final WeeklyReviewStats stats;

  @override
  Widget build(BuildContext context) {
    final hasActivity = stats.tasksCompleted + stats.habitCompletions + stats.completedFocusSessions > 0;
    if (!hasActivity) return const Card(child: Padding(padding: EdgeInsets.all(AppConstants.spacing16), child: Text('A quiet week is still part of the process. When you complete tasks, habits, or focus sessions, they will show up here.')));
    final bestDay = stats.bestDay?.format() ?? '—';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Card(child: Padding(padding: const EdgeInsets.all(AppConstants.spacing16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Your week at a glance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppConstants.spacing12),
        Wrap(spacing: AppConstants.spacing24, runSpacing: AppConstants.spacing12, children: [
          _StatValue(label: 'Tasks', value: '${stats.tasksCompleted}'),
          _StatValue(label: 'Habit days', value: '${stats.habitCompletions}'),
          _StatValue(label: 'Activity items', value: '${stats.tasksCompleted + stats.habitCompletions}'),
          _StatValue(label: 'Best day', value: bestDay),
          _StatValue(label: 'Focus time', value: _duration(stats.totalFocusSeconds)),
          _StatValue(label: 'Focus sessions', value: '${stats.completedFocusSessions}'),
        ]),
      ]))),
      const SizedBox(height: AppConstants.spacing8),
      Text('Daily breakdown', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: AppConstants.spacing4),
      Card(child: Column(children: [for (var index = 0; index < stats.days.length; index++) ...[
        if (index > 0) const Divider(height: 1),
        _DayRow(day: stats.days[index]),
      ]])),
    ]);
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => SizedBox(width: 96, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: Theme.of(context).textTheme.titleMedium), Text(label, style: Theme.of(context).textTheme.bodySmall)]));
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});
  final WeeklyDayStats day;
  @override
  Widget build(BuildContext context) => ListTile(dense: true, title: Text(day.date.format()), subtitle: Wrap(spacing: AppConstants.spacing12, runSpacing: AppConstants.spacing4, children: [Text('Tasks ${day.tasks}'), Text('Habits ${day.habits}'), Text('Focus ${_duration(day.focusSeconds)}')]));
}

class _PriorityList extends ConsumerWidget {
  const _PriorityList({required this.week, required this.items});
  final CalendarDate week;
  final List<WeeklyPriority> items;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(child: Column(children: [for (var index = 0; index < items.length; index++) ...[
    if (index > 0) const Divider(height: 1),
    ListTile(leading: Checkbox(value: items[index].completed, onChanged: (value) => ref.read(weeklyReviewRepositoryProvider).setPriorityCompleted(items[index].id, value ?? false)), title: Text(items[index].title, style: items[index].completed ? TextStyle(decoration: TextDecoration.lineThrough, color: Theme.of(context).colorScheme.onSurfaceVariant) : null), trailing: PopupMenuButton<String>(tooltip: 'Priority actions', onSelected: (action) { if (action == 'edit') _edit(context, ref, items[index]); if (action == 'delete') ref.read(weeklyReviewRepositoryProvider).deletePriority(items[index].id); }, itemBuilder: (context) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))])),
  ]]));
}

Future<void> _edit(BuildContext context, WidgetRef ref, WeeklyPriority priority) async {
  final controller = TextEditingController(text: priority.title);
  final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(title: const Text('Edit priority'), content: TextField(controller: controller, autofocus: true, maxLength: 160, decoration: const InputDecoration(hintText: 'What matters next week?')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save'))]));
  controller.dispose();
  if (value != null && value.trim().isNotEmpty) await ref.read(weeklyReviewRepositoryProvider).updatePriority(priority.id, value);
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: AppConstants.spacing12), child: Text(message, style: Theme.of(context).textTheme.bodyMedium));
}

String _duration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
}
