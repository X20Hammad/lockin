// Replaceable demo content repository contract.

import 'demo_content.dart';

abstract interface class ContentRepository {
  Future<List<DemoContentItem>> load();
  Future<List<DemoContentItem>> search({
    required String query,
    DemoContentType? type,
    DemoContentStatus? status,
    required DemoContentSort sort,
  });
  Future<DemoContentItem> create(DemoContentItem item);
  Future<DemoContentItem> update(DemoContentItem item);
  Future<DemoContentItem?> get(String id);
  Future<void> delete(String id);
}
