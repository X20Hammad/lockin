// Open Library search and local reading-library screen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_components.dart';
import '../data/open_library_service.dart';
import '../data/study_hub_repository.dart';
import '../domain/open_library_models.dart';
import '../domain/saved_book.dart';

class StudyHubScreen extends ConsumerStatefulWidget {
  const StudyHubScreen({super.key});

  @override
  ConsumerState<StudyHubScreen> createState() => _StudyHubScreenState();
}

class _StudyHubScreenState extends ConsumerState<StudyHubScreen>
    with SingleTickerProviderStateMixin {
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
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _searchBooks({bool loadMore = false}) async {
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

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(savedBooksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Discovery'), Text('Study Hub')],
        ),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Discover'),
            Tab(text: 'My Library'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildDiscovery(),
          library.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(
              child: Text('Could not load the reading library.'),
            ),
            data: (books) => _buildLibrary(books),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscovery() => ListView(
    padding: const EdgeInsets.all(AppConstants.spacing16),
    children: [
      TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _searchBooks(),
        decoration: InputDecoration(
          labelText: 'Title, author, or subject',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  onPressed: () {
                    _search.clear();
                    setState(() {
                      _page = const OpenLibrarySearchPage(books: [], total: 0);
                      _error = null;
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
      const SizedBox(height: AppConstants.spacing12),
      FilledButton.icon(
        onPressed: _loading ? null : () => _searchBooks(),
        icon: const Icon(Icons.travel_explore),
        label: const Text('Search Open Library'),
      ),
      if (_error != null) ...[
        const SizedBox(height: AppConstants.spacing12),
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: AppConstants.spacing8),
        OutlinedButton.icon(
          onPressed: _loading ? null : () => _searchBooks(),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry search'),
        ),
      ],
      if (_loading)
        const Padding(
          padding: EdgeInsets.all(AppConstants.spacing24),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_search.text.trim().isNotEmpty &&
          _page.books.isEmpty &&
          _error == null)
        const Padding(
          padding: EdgeInsets.all(AppConstants.spacing24),
          child: Text('No matching books found.', textAlign: TextAlign.center),
        )
      else
        for (final book in _page.books) _SearchBookCard(book: book),
      if (_page.books.isNotEmpty && _page.books.length < _page.total)
        Padding(
          padding: const EdgeInsets.all(AppConstants.spacing12),
          child: OutlinedButton(
            onPressed: _loadingMore ? null : () => _searchBooks(loadMore: true),
            child: _loadingMore
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Load more'),
          ),
        ),
    ],
  );

  Widget _buildLibrary(List<SavedBook> books) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reading goal',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.spacing8),
                FutureBuilder<(int?, int)>(
                  future: _readingGoalProgress(),
                  builder: (context, snapshot) {
                    final target = snapshot.data?.$1;
                    final completed = snapshot.data?.$2 ?? 0;
                    if (target == null) {
                      return const Text('No monthly target set.');
                    }
                    final progress = (completed / target)
                        .clamp(0, 1)
                        .toDouble();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(value: progress),
                        const SizedBox(height: AppConstants.spacing8),
                        Text('$completed / $target books completed'),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppConstants.spacing8),
                OutlinedButton.icon(
                  onPressed: () => _showReadingGoal(context),
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Set monthly goal'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spacing8),
        if (books.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppConstants.spacing16),
              child: Text(
                'No saved books yet. Search Open Library and save a book.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          for (final book in books) _SavedBookCard(book: book),
      ],
    );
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

  Future<void> _showReadingGoal(BuildContext context) async {
    final now = DateTime.now();
    final periodKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
    final existing = await ref
        .read(studyHubRepositoryProvider)
        .getReadingGoal(periodType: 'month', periodKey: periodKey);
    final target = TextEditingController(text: existing?.toString() ?? '1');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            onPressed: () => Navigator.pop(dialogContext, true),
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
}

class _SearchBookCard extends ConsumerWidget {
  const _SearchBookCard({required this.book});

  final OpenLibraryBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacing8),
      child: ListTile(
        leading: _CoverImage(url: book.coverUrl, width: 44, height: 64),
        title: Text(book.title),
        subtitle: Text(
          '${book.authors.join(', ').isEmpty ? 'Author unavailable' : book.authors.join(', ')}'
          '${book.firstPublicationYear == null ? '' : ' · ${book.firstPublicationYear}'}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _BookDetailsSheet(book: book),
        ),
      ),
    );
  }
}

class _BookDetailsSheet extends ConsumerStatefulWidget {
  const _BookDetailsSheet({required this.book});

  final OpenLibraryBook book;

  @override
  ConsumerState<_BookDetailsSheet> createState() => _BookDetailsSheetState();
}

class _BookDetailsSheetState extends ConsumerState<_BookDetailsSheet> {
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
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing16,
          AppConstants.spacing16,
          AppConstants.spacing16,
          AppConstants.spacing32,
        ),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoverImage(url: book.coverUrl, width: 96, height: 140),
              const SizedBox(width: AppConstants.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    Text(
                      book.authors.isEmpty
                          ? 'Author unavailable'
                          : book.authors.join(', '),
                    ),
                    if (book.firstPublicationYear != null)
                      Text('First published ${book.firstPublicationYear}'),
                  ],
                ),
              ),
            ],
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(AppConstants.spacing16),
              child: LinearProgressIndicator(),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppConstants.spacing12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (book.description != null) ...[
            const LockinSectionHeading(
              title: 'Description',
              eyebrow: 'Open Library',
            ),
            Text(book.description!),
          ],
          if (book.subjects.isNotEmpty) ...[
            const LockinSectionHeading(title: 'Subjects', eyebrow: 'Topics'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final subject in book.subjects.take(10))
                  Chip(label: Text(subject)),
              ],
            ),
          ],
          const SizedBox(height: AppConstants.spacing16),
          OutlinedButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(book.openLibraryUrl),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open in Open Library'),
          ),
          const SizedBox(height: AppConstants.spacing8),
          FilledButton.icon(
            onPressed: _saved == null
                ? () async {
                    await ref.read(studyHubRepositoryProvider).saveBook(book);
                    if (mounted) {
                      setState(() => _saved = null);
                      Navigator.pop(context);
                    }
                  }
                : () async {
                    await ref
                        .read(studyHubRepositoryProvider)
                        .removeBook(book.workKey);
                    if (mounted) Navigator.pop(context);
                  },
            icon: Icon(
              _saved == null
                  ? Icons.bookmark_add_outlined
                  : Icons.bookmark_remove_outlined,
            ),
            label: Text(
              _saved == null ? 'Save to library' : 'Remove saved book',
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedBookCard extends ConsumerWidget {
  const _SavedBookCard({required this.book});

  final SavedBook book;

  Future<void> _showReadingProgress(
    BuildContext context,
    WidgetRef ref,
    SavedBook book,
  ) async {
    final progress = TextEditingController(text: book.progressPages.toString());
    final total = TextEditingController(
      text: book.totalPages?.toString() ?? '',
    );
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reading progress'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: progress,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Pages read'),
            ),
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
            onPressed: () => Navigator.pop(dialogContext, true),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final statusLabel = switch (book.status) {
      ReadingStatus.wantToRead => 'Want to read',
      ReadingStatus.currentlyReading => 'Currently reading',
      ReadingStatus.completed => 'Completed',
    };
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacing8),
      child: ExpansionTile(
        leading: _CoverImage(url: book.coverUrl, width: 44, height: 64),
        title: Text(book.title),
        subtitle: Text(statusLabel),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<ReadingStatus>(
                  initialValue: book.status,
                  items: const [
                    DropdownMenuItem(
                      value: ReadingStatus.wantToRead,
                      child: Text('Want to Read'),
                    ),
                    DropdownMenuItem(
                      value: ReadingStatus.currentlyReading,
                      child: Text('Currently Reading'),
                    ),
                    DropdownMenuItem(
                      value: ReadingStatus.completed,
                      child: Text('Completed'),
                    ),
                  ],
                  onChanged: (status) async {
                    if (status != null) {
                      await ref
                          .read(studyHubRepositoryProvider)
                          .updateSavedBook(book, status: status);
                    }
                  },
                ),
                const SizedBox(height: AppConstants.spacing12),
                Text(
                  'Progress: ${book.progressPages}'
                  '${book.totalPages == null ? ' pages' : ' / ${book.totalPages}'}',
                ),
                const SizedBox(height: AppConstants.spacing8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _showReadingProgress(context, ref, book),
                        child: const Text('Update progress'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacing8),
                TextFormField(
                  initialValue: book.notes ?? '',
                  decoration: const InputDecoration(
                    labelText: 'Personal notes',
                  ),
                  maxLines: 3,
                  onFieldSubmitted: (value) async {
                    await ref
                        .read(studyHubRepositoryProvider)
                        .updateSavedBook(book, notes: value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  const _CoverImage({
    required this.url,
    required this.width,
    required this.height,
  });

  final String? url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: url == null || url!.isEmpty
          ? ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: const Icon(Icons.menu_book_outlined),
            )
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: const Icon(Icons.menu_book_outlined),
              ),
            ),
    );
  }
}
