// Deterministic in-memory demo content repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/content_repository.dart';
import '../domain/demo_content.dart';

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => DemoContentRepository(),
);

final class DemoContentRepository implements ContentRepository {
  DemoContentRepository();

  final List<DemoContentItem> _items = [
    DemoContentItem(
      id: 'CNT-1001',
      title: 'Welcome to the new Focus Week',
      body: 'A fictional announcement about using Focus sessions consistently.',
      type: DemoContentType.announcement,
      status: DemoContentStatus.published,
      createdAt: DateTime.utc(2026, 11, 20),
      updatedAt: DateTime.utc(2026, 12, 1),
      scheduledAt: null,
    ),
    DemoContentItem(
      id: 'CNT-1002',
      title: 'Break work into smaller steps',
      body: 'A sample productivity tip for completing large commitments.',
      type: DemoContentType.productivityTip,
      status: DemoContentStatus.draft,
      createdAt: DateTime.utc(2026, 12, 8),
      updatedAt: DateTime.utc(2026, 12, 10),
    ),
    DemoContentItem(
      id: 'CNT-1003',
      title: 'Deep Work Reading List',
      body: 'A fictional resource collection for intentional reading.',
      type: DemoContentType.studyResource,
      status: DemoContentStatus.published,
      createdAt: DateTime.utc(2026, 10, 14),
      updatedAt: DateTime.utc(2026, 11, 22),
    ),
    DemoContentItem(
      id: 'CNT-1004',
      title: 'Small progress still counts',
      body: 'A motivational message for a future in-app announcement.',
      type: DemoContentType.motivationalMessage,
      status: DemoContentStatus.archived,
      createdAt: DateTime.utc(2026, 9, 5),
      updatedAt: DateTime.utc(2026, 10, 2),
    ),
  ];

  @override
  Future<List<DemoContentItem>> load() async => List.unmodifiable(_items);

  @override
  Future<List<DemoContentItem>> search({
    required String query,
    DemoContentType? type,
    DemoContentStatus? status,
    required DemoContentSort sort,
  }) async {
    var result = List<DemoContentItem>.of(_items);
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.title.toLowerCase().contains(needle) ||
                item.body.toLowerCase().contains(needle),
          )
          .toList();
    }
    if (type != null) {
      result = result.where((item) => item.type == type).toList();
    }
    if (status != null) {
      result = result.where((item) => item.status == status).toList();
    }
    result.sort(switch (sort) {
      DemoContentSort.newest => (a, b) => b.createdAt.compareTo(a.createdAt),
      DemoContentSort.title => (a, b) => a.title.toLowerCase().compareTo(
        b.title.toLowerCase(),
      ),
    });
    return List.unmodifiable(result);
  }

  @override
  Future<DemoContentItem> create(DemoContentItem item) async {
    _validate(item);
    if (_items.any((existing) => existing.id == item.id)) {
      throw ArgumentError('Demo content ID already exists.');
    }
    _items.insert(0, item);
    return item;
  }

  @override
  Future<DemoContentItem> update(DemoContentItem item) async {
    _validate(item);
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index < 0) throw ArgumentError('Demo content not found.');
    _items[index] = item;
    return item;
  }

  @override
  Future<DemoContentItem?> get(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((item) => item.id == id);
  }

  void _validate(DemoContentItem item) {
    if (item.title.trim().isEmpty) {
      throw ArgumentError('Content title is required.');
    }
    if (item.body.trim().isEmpty) {
      throw ArgumentError('Content body is required.');
    }
  }
}
