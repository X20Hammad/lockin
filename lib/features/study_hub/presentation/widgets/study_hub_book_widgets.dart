// Shared Quiet Ledger book cover, divider, skeleton, and section header widgets.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';

/// Book cover corner radius from FOUNDATIONS.md section 4.7 (`radius4`).
const double _bookCoverRadius = 4;

/// Flat bordered book cover with a stable placeholder while loading or failed.
class StudyHubBookCover extends StatelessWidget {
  /// Creates a fixed-size book cover image.
  const StudyHubBookCover({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.iconSize = LockinDimensions.iconControl,
  });

  /// Cover image URL, or null/empty to show the placeholder.
  final String? url;

  /// Fixed cover width.
  final double width;

  /// Fixed cover height.
  final double height;

  /// Placeholder icon size.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final placeholder = ColoredBox(
      color: colors.surfaceMuted,
      child: Center(
        child: Icon(
          Icons.menu_book_outlined,
          size: iconSize,
          color: colors.inkSecondary,
        ),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_bookCoverRadius),
            border: Border.all(
              color: colors.border,
              width: LockinSpacing.hairline,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_bookCoverRadius),
            child: ColoredBox(
              color: colors.surfaceMuted,
              child: url == null || url!.isEmpty
                  ? placeholder
                  : Image.network(
                      url!,
                      width: width,
                      height: height,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) =>
                          progress == null ? child : placeholder,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hairline divider inset past the book cover and its 16px text gap.
class StudyHubBookRowDivider extends StatelessWidget {
  const StudyHubBookRowDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Padding(
      padding: const EdgeInsets.only(
        left: LockinDimensions.bookCoverWidth + LockinSpacing.space4,
      ),
      child: SizedBox(
        height: LockinSpacing.hairline,
        child: ColoredBox(color: colors.border),
      ),
    );
  }
}

/// Flat skeleton row matching the 72px book row geometry while loading.
class StudyHubBookRowSkeleton extends StatelessWidget {
  const StudyHubBookRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: LockinDimensions.habitRowMinHeight,
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: LockinSpacing.space2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              LockinSkeleton(
                width: LockinDimensions.bookCoverWidth,
                height: LockinDimensions.bookCoverHeight,
              ),
              SizedBox(width: LockinSpacing.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.65,
                      child: LockinSkeleton(height: LockinSpacing.space4),
                    ),
                    SizedBox(height: LockinSpacing.space2),
                    FractionallySizedBox(
                      widthFactor: 0.4,
                      child: LockinSkeleton(height: LockinSpacing.space3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flat `titleL` section header used inside Study Hub content.
class StudyHubSectionHeader extends StatelessWidget {
  /// Creates a section header.
  const StudyHubSectionHeader({super.key, required this.title});

  /// Section title.
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Semantics(
      header: true,
      child: Text(title, style: typography.titleL.copyWith(color: colors.ink)),
    );
  }
}
