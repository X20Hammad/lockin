// Label for a grouped task section.

import 'package:material_ui/material_ui.dart';

/// Displays a named task group section.
class TaskSectionHeader extends StatelessWidget {
  /// Creates a section heading.
  const TaskSectionHeader(this.title, {super.key});

  /// Section heading.
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
