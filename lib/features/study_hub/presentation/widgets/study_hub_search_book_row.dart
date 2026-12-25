// Quiet Ledger search result row opening the Open Library book sheet.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../domain/open_library_models.dart';
import 'study_hub_book_details_sheet.dart';
import 'study_hub_book_widgets.dart';

class StudyHubSearchBookRow extends ConsumerWidget {
  const StudyHubSearchBookRow({super.key, required this.book});

  final OpenLibraryBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final authors = book.authors.join(', ').isEmpty
        ? 'Author unavailable'
        : book.authors.join(', ');
    final meta =
        '$authors${book.firstPublicationYear == null ? '' : ' · ${book.firstPublicationYear}'}';

    void openDetails() {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => StudyHubBookDetailsSheet(book: book),
      );
    }

    return Semantics(
      button: true,
      label: '${book.title}, $meta',
      onTap: openDetails,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: openDetails,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.habitRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: LockinSpacing.space2,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  StudyHubBookCover(
                    url: book.coverUrl,
                    width: LockinDimensions.bookCoverWidth,
                    height: LockinDimensions.bookCoverHeight,
                  ),
                  const SizedBox(width: LockinSpacing.space4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: typography.bodyL.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: LockinSpacing.space1),
                        Text(
                          meta,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: typography.bodyS.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: LockinSpacing.space2),
                  SizedBox.square(
                    dimension: LockinDimensions.touchTarget,
                    child: Center(
                      child: Icon(
                        Icons.chevron_right,
                        size: LockinDimensions.iconControl,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
