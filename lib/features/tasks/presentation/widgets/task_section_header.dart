// Quiet Ledger overline label for a grouped task section.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/widgets/lockin_components.dart';

/// Displays a due-date group section heading.
class TaskSectionHeader extends StatelessWidget {
  /// Creates a section heading.
  const TaskSectionHeader(this.title, {super.key, this.first = false});

  /// Section heading.
  final String title;

  /// Whether this is the first group after the filter bar.
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      top: first ? 0 : LockinSpacing.space6,
      bottom: LockinSpacing.space2,
    ),
    child: Semantics(header: true, child: LockinEyebrow(title)),
  );
}
