// Quiet Ledger saved-library book row with expandable reading controls.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../data/study_hub_repository.dart';
import '../../domain/saved_book.dart';
import 'study_hub_book_widgets.dart';

class StudyHubSavedBookRow extends ConsumerStatefulWidget {
  const StudyHubSavedBookRow({super.key, required this.book});

  final SavedBook book;

  @override
  ConsumerState<StudyHubSavedBookRow> createState() =>
      _StudyHubSavedBookRowState();
}

class _StudyHubSavedBookRowState extends ConsumerState<StudyHubSavedBookRow> {
  bool _expanded = false;

  Future<void> _showReadingProgress(SavedBook book) async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final progress = TextEditingController(text: book.progressPages.toString());
    final total = TextEditingController(
      text: book.totalPages?.toString() ?? '',
    );
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Reading progress'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: progress,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Pages read'),
            ),
            const SizedBox(height: LockinSpacing.space3),
            TextField(
              controller: total,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total pages (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != true) return;
    final pages = int.tryParse(progress.text.trim()) ?? 0;
    final totalPages = int.tryParse(total.text.trim());
    if (pages < 0) return;
    await ref
        .read(studyHubRepositoryProvider)
        .updateSavedBook(book, progressPages: pages, totalPages: totalPages);
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final statusLabel = switch (book.status) {
      ReadingStatus.wantToRead => 'Want to read',
      ReadingStatus.currentlyReading => 'Currently reading',
      ReadingStatus.completed => 'Completed',
    };

    void toggleExpanded() {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
      setState(() => _expanded = !_expanded);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          label: '${book.title}, $statusLabel',
          onTap: toggleExpanded,
          child: ExcludeSemantics(
            child: InkWell(
              onTap: toggleExpanded,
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
                              style: typography.bodyL.copyWith(
                                color: colors.ink,
                              ),
                            ),
                            const SizedBox(height: LockinSpacing.space1),
                            Text(
                              statusLabel,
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
                            _expanded ? Icons.expand_less : Icons.expand_more,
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
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(
              top: LockinSpacing.space2,
              bottom: LockinSpacing.space4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Reading status',
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
                const SizedBox(height: LockinSpacing.space1),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<ReadingStatus>(
                    segments: const [
                      ButtonSegment(
                        value: ReadingStatus.wantToRead,
                        label: Text('Want to Read'),
                      ),
                      ButtonSegment(
                        value: ReadingStatus.currentlyReading,
                        label: Text('Currently Reading'),
                      ),
                      ButtonSegment(
                        value: ReadingStatus.completed,
                        label: Text('Completed'),
                      ),
                    ],
                    selected: {book.status},
                    onSelectionChanged: (selection) async {
                      final status = selection.first;
                      if (status == book.status) return;
                      lockinHaptic(
                        enabled: haptics,
                        kind: LockinHapticKind.selection,
                      );
                      await ref
                          .read(studyHubRepositoryProvider)
                          .updateSavedBook(book, status: status);
                    },
                  ),
                ),
                const SizedBox(height: LockinSpacing.space3),
                Text(
                  'Progress: ${book.progressPages}'
                  '${book.totalPages == null ? ' pages' : ' / ${book.totalPages}'}',
                  style: typography.bodyM.copyWith(color: colors.ink),
                ),
                const SizedBox(height: LockinSpacing.space2),
                OutlinedButton(
                  onPressed: () {
                    lockinHaptic(
                      enabled: haptics,
                      kind: LockinHapticKind.light,
                    );
                    _showReadingProgress(book);
                  },
                  child: const Text(
                    'Update progress',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: LockinSpacing.space2),
                TextFormField(
                  initialValue: book.notes ?? '',
                  decoration: const InputDecoration(
                    labelText: 'Personal notes',
                  ),
                  maxLines: 3,
                  onFieldSubmitted: (value) async {
                    lockinHaptic(
                      enabled: haptics,
                      kind: LockinHapticKind.selection,
                    );
                    await ref
                        .read(studyHubRepositoryProvider)
                        .updateSavedBook(book, notes: value);
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}
