// Stable bottom sheet showing Open Library details and library actions.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_layout.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../data/open_library_service.dart';
import '../../data/study_hub_repository.dart';
import '../../domain/open_library_models.dart';
import '../../domain/saved_book.dart';
import 'study_hub_book_widgets.dart';

class StudyHubBookDetailsSheet extends ConsumerStatefulWidget {
  const StudyHubBookDetailsSheet({super.key, required this.book});

  final OpenLibraryBook book;

  @override
  ConsumerState<StudyHubBookDetailsSheet> createState() =>
      _StudyHubBookDetailsSheetState();
}

class _StudyHubBookDetailsSheetState
    extends ConsumerState<StudyHubBookDetailsSheet> {
  OpenLibraryBook? _detail;
  bool _loading = true;
  String? _error;
  SavedBook? _saved;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final detail = await ref
          .read(openLibraryServiceProvider)
          .fetchWork(widget.book);
      final saved = await ref
          .read(studyHubRepositoryProvider)
          .getSavedBook(widget.book.workKey);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _saved = saved;
        _loading = false;
      });
    } on OpenLibraryException catch (error) {
      if (!mounted) return;
      setState(() {
        _detail = widget.book;
        _error = error.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = _detail ?? widget.book;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final layout = LockinLayout.of(context);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    Future<void> toggleLibrary() async {
      final save = _saved == null;
      lockinHaptic(
        enabled: haptics,
        kind: save ? LockinHapticKind.medium : LockinHapticKind.light,
      );
      final repository = ref.read(studyHubRepositoryProvider);
      if (save) {
        await repository.saveBook(book);
        if (!mounted || !context.mounted) return;
        setState(() => _saved = null);
        Navigator.pop(context);
      } else {
        await repository.removeBook(book.workKey);
        if (!mounted || !context.mounted) return;
        Navigator.pop(context);
      }
    }

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LockinLayout.bottomSheetMaxWidth,
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              layout.pageMargin,
              LockinSpacing.space5,
              layout.pageMargin,
              LockinSpacing.space8,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StudyHubBookCover(
                    url: book.coverUrl,
                    width: 96,
                    height: 140,
                    iconSize: LockinDimensions.iconEmptyState,
                  ),
                  const SizedBox(width: LockinSpacing.space4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: typography.titleL.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: LockinSpacing.space2),
                        Text(
                          book.authors.isEmpty
                              ? 'Author unavailable'
                              : book.authors.join(', '),
                          style: typography.bodyM.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                        if (book.firstPublicationYear != null) ...[
                          const SizedBox(height: LockinSpacing.space1),
                          Text(
                            'First published ${book.firstPublicationYear}',
                            style: typography.bodyS.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: LockinSpacing.space4),
                  child: LinearProgressIndicator(
                    minHeight: LockinSpacing.indicatorHeight,
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: LockinSpacing.space3),
                  child: Semantics(
                    liveRegion: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.error_outline,
                            size: LockinDimensions.iconControl,
                            color: colors.danger,
                          ),
                        ),
                        const SizedBox(width: LockinSpacing.space2),
                        Expanded(
                          child: Text(
                            _error!,
                            style: typography.bodyS.copyWith(
                              color: colors.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (book.description != null) ...[
                const SizedBox(height: LockinSpacing.space6),
                const StudyHubSectionHeader(title: 'Description'),
                const SizedBox(height: LockinSpacing.space3),
                Text(
                  book.description!,
                  style: typography.bodyM.copyWith(color: colors.ink),
                ),
              ],
              if (book.subjects.isNotEmpty) ...[
                const SizedBox(height: LockinSpacing.space6),
                const StudyHubSectionHeader(title: 'Subjects'),
                const SizedBox(height: LockinSpacing.space3),
                Wrap(
                  spacing: LockinSpacing.space2,
                  runSpacing: LockinSpacing.space2,
                  children: [
                    for (final subject in book.subjects.take(10))
                      Chip(label: Text(subject)),
                  ],
                ),
              ],
              const SizedBox(height: LockinSpacing.space4),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    lockinHaptic(
                      enabled: haptics,
                      kind: LockinHapticKind.light,
                    );
                    launchUrl(
                      Uri.parse(book.openLibraryUrl),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                  child: const Text(
                    'Open in Open Library',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: LockinSpacing.space2),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: toggleLibrary,
                  child: Text(
                    _saved == null ? 'Save to library' : 'Remove saved book',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
