// Open Library search and local reading-library screen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../data/open_library_service.dart';
import '../data/study_hub_repository.dart';
import '../domain/open_library_models.dart';
import '../domain/saved_book.dart';
import 'widgets/study_hub_book_widgets.dart';
import 'widgets/study_hub_saved_book_row.dart';
import 'widgets/study_hub_search_book_row.dart';

class StudyHubScreen extends ConsumerStatefulWidget {
  const StudyHubScreen({super.key});

  @override
  ConsumerState<StudyHubScreen> createState() => _StudyHubScreenState();
}

class _StudyHubScreenState extends ConsumerState<StudyHubScreen> {
  final _search = TextEditingController();
  final Map<String, OpenLibrarySearchPage> _cache = {};
  OpenLibrarySearchPage _page = const OpenLibrarySearchPage(
    books: [],
    total: 0,
  );
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _tabIndex = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _searchBooks({bool loadMore = false}) async {
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.light,
    );
    final query = _search.text.trim();
    if (query.isEmpty) {
      setState(() => _error = 'Enter a title, author, or subject.');
      return;
    }
    final page = loadMore ? _currentPage + 1 : 1;
    if (!loadMore && _cache.containsKey(query.toLowerCase())) {
      setState(() {
        _page = _cache[query.toLowerCase()]!;
        _currentPage = 1;
        _error = null;
      });
      return;
    }
    setState(() {
      if (loadMore) {
        _loadingMore = true;
      } else {
        _loading = true;
        _page = const OpenLibrarySearchPage(books: [], total: 0);
      }
      _error = null;
    });
    try {
      final result = await ref
          .read(openLibraryServiceProvider)
          .search(query: query, page: page);
      if (!mounted) return;
      setState(() {
        if (loadMore) {
          final keys = _page.books.map((book) => book.workKey).toSet();
          final unique = result.books
              .where((book) => keys.add(book.workKey))
              .toList(growable: false);
          _page = OpenLibrarySearchPage(
            books: [..._page.books, ...unique],
            total: result.total,
          );
        } else {
          _page = result;
          _cache[query.toLowerCase()] = result;
        }
        _currentPage = page;
      });
    } on OpenLibraryException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _clearSearch() {
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.light,
    );
    _search.clear();
    setState(() {
      _page = const OpenLibrarySearchPage(books: [], total: 0);
      _error = null;
    });
  }

  Future<(int?, int)> _readingGoalProgress() async {
    final now = DateTime.now();
    final periodKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
    final repository = ref.read(studyHubRepositoryProvider);
    final target = await repository.getReadingGoal(
      periodType: 'month',
      periodKey: periodKey,
    );
    final completed = await repository.completedBooksInMonth(now);
    return (target, completed);
  }

  Future<void> _showReadingGoal() async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final now = DateTime.now();
    final periodKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
    final existing = await ref
        .read(studyHubRepositoryProvider)
        .getReadingGoal(periodType: 'month', periodKey: periodKey);
    if (!mounted) return;
    final target = TextEditingController(text: existing?.toString() ?? '1');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Monthly reading goal'),
        content: TextField(
          controller: target,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Books to complete'),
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
    final parsed = int.tryParse(target.text.trim());
    if (parsed == null || parsed < 1) return;
    await ref
        .read(studyHubRepositoryProvider)
        .setReadingGoal(
          periodType: 'month',
          periodKey: periodKey,
          targetBooks: parsed,
        );
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(savedBooksProvider);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      scrollable: false,
      body: CustomScrollView(
        key: const ValueKey<String>('study_hub_scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          const SliverToBoxAdapter(child: LockinPageHeader(title: 'Study Hub')),
          SliverToBoxAdapter(child: _buildTabs(haptics)),
          const SliverToBoxAdapter(
            child: SizedBox(height: LockinSpacing.space4),
          ),
          if (_tabIndex == 0)
            ..._discoverySlivers(context)
          else
            ..._librarySlivers(library),
          const SliverPadding(
            padding: EdgeInsets.only(bottom: LockinSpacing.space8),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(bool haptics) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Discover')),
            ButtonSegment(value: 1, label: Text('My Library')),
          ],
          selected: {_tabIndex},
          onSelectionChanged: (selection) {
            final next = selection.first;
            if (next == _tabIndex) return;
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            setState(() => _tabIndex = next);
          },
        ),
      ),
    );
  }

  List<Widget> _discoverySlivers(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final slivers = <Widget>[
      SliverToBoxAdapter(
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LockinLayout.formMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchField(context),
                const SizedBox(height: LockinSpacing.space3),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: _loading ? null : () => _searchBooks(),
                    child: const Text(
                      'Search Open Library',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: LockinSpacing.space3),
                  Semantics(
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
                  const SizedBox(height: LockinSpacing.space2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton(
                      onPressed: _loading ? null : () => _searchBooks(),
                      child: const Text(
                        'Retry search',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ];

    if (_loading) {
      slivers.add(
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: LockinSpacing.space6),
            child: Center(
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: LockinSpacing.indicatorHeight,
                ),
              ),
            ),
          ),
        ),
      );
    } else if (_search.text.trim().isNotEmpty &&
        _page.books.isEmpty &&
        _error == null) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No matching books found.',
                  textAlign: TextAlign.center,
                  style: typography.bodyM.copyWith(color: colors.inkSecondary),
                ),
                const SizedBox(height: LockinSpacing.space2),
                TextButton(onPressed: _clearSearch, child: const Text('Clear')),
              ],
            ),
          ),
        ),
      );
    } else if (_page.books.isNotEmpty) {
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.only(top: LockinSpacing.space4),
          sliver: SliverList.separated(
            itemCount: _page.books.length,
            itemBuilder: (context, index) {
              final book = _page.books[index];
              return StudyHubSearchBookRow(
                key: ValueKey<String>(book.workKey),
                book: book,
              );
            },
            separatorBuilder: (_, _) => const StudyHubBookRowDivider(),
          ),
        ),
      );
    }

    if (_page.books.isNotEmpty && _page.books.length < _page.total) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: LockinSpacing.space3),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: _loadingMore
                    ? null
                    : () => _searchBooks(loadMore: true),
                child: _loadingMore
                    ? const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: LockinSpacing.indicatorHeight,
                        ),
                      )
                    : const Text('Load more', textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      );
    }
    return slivers;
  }

  Widget _buildSearchField(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _search,
      builder: (context, value, _) => TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _searchBooks(),
        style: typography.bodyL.copyWith(color: colors.ink),
        decoration: InputDecoration(
          labelText: 'Title, author, or subject',
          prefixIcon: Icon(
            Icons.search,
            size: LockinDimensions.iconControl,
            color: colors.inkSecondary,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  padding: const EdgeInsets.only(right: LockinSpacing.space1),
                  constraints: const BoxConstraints(
                    minWidth: LockinDimensions.touchTarget,
                    minHeight: LockinDimensions.touchTarget,
                  ),
                  onPressed: _clearSearch,
                  icon: Icon(
                    Icons.close,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
        ),
      ),
    );
  }

  List<Widget> _librarySlivers(AsyncValue<List<SavedBook>> library) {
    return library.when(
      loading: () => [
        SliverList.builder(
          itemCount: 3,
          itemBuilder: (context, index) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StudyHubBookRowSkeleton(),
              if (index < 2) const StudyHubBookRowDivider(),
            ],
          ),
        ),
      ],
      error: (_, _) => const [
        SliverToBoxAdapter(
          child: LockinEmptyState(
            icon: Icons.error_outline,
            title: 'Could not load the reading library.',
            danger: true,
          ),
        ),
      ],
      data: _buildLibrarySlivers,
    );
  }

  List<Widget> _buildLibrarySlivers(List<SavedBook> books) {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final slivers = <Widget>[
      SliverToBoxAdapter(child: _buildReadingGoalSection()),
    ];
    if (books.isEmpty) {
      slivers.add(
        SliverToBoxAdapter(
          child: LockinEmptyState(
            icon: Icons.menu_book_outlined,
            title: 'No saved books yet.',
            message: 'Search Open Library and save a book.',
            actionLabel: 'Search Open Library',
            onAction: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
              setState(() => _tabIndex = 0);
            },
          ),
        ),
      );
    } else {
      slivers.addAll([
        const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space8)),
        const SliverToBoxAdapter(
          child: StudyHubSectionHeader(title: 'Saved books'),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space3)),
        SliverList.separated(
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            return StudyHubSavedBookRow(
              key: ValueKey<String>(book.workKey),
              book: book,
            );
          },
          separatorBuilder: (_, _) => const StudyHubBookRowDivider(),
        ),
      ]);
    }
    return slivers;
  }

  Widget _buildReadingGoalSection() {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StudyHubSectionHeader(title: 'Reading goal'),
        const SizedBox(height: LockinSpacing.space3),
        FutureBuilder<(int?, int)>(
          future: _readingGoalProgress(),
          builder: (context, snapshot) {
            final target = snapshot.data?.$1;
            final completed = snapshot.data?.$2 ?? 0;
            if (target == null) {
              return Text(
                'No monthly target set.',
                style: typography.bodyM.copyWith(color: colors.inkSecondary),
              );
            }
            final progress = (completed / target).clamp(0, 1).toDouble();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  minHeight: LockinSpacing.indicatorHeight,
                  backgroundColor: colors.progressTrack,
                  color: colors.progressFill,
                ),
                const SizedBox(height: LockinSpacing.space2),
                Text(
                  '$completed / $target books completed',
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: LockinSpacing.space2),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              _showReadingGoal();
            },
            child: const Text('Set monthly goal', textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
