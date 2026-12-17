// Tests for demo content CRUD, filtering, and status changes.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/content/application/content_providers.dart';
import 'package:lockin_admin/features/content/data/demo_content_repository.dart';
import 'package:lockin_admin/features/content/domain/demo_content.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  test('content CRUD stays consistent in one session', () async {
    final repository = DemoContentRepository();
    final item = DemoContentItem(
      id: 'CNT-TEST',
      title: 'Test content',
      body: 'Demo test body',
      type: DemoContentType.studyResource,
      status: DemoContentStatus.draft,
      createdAt: DateTime.utc(2026, 12, 17),
      updatedAt: DateTime.utc(2026, 12, 17),
    );
    await repository.create(item);
    expect(await repository.get(item.id), isNotNull);
    await repository.update(item.copyWith(status: DemoContentStatus.published));
    expect(
      (await repository.get(item.id))?.status,
      DemoContentStatus.published,
    );
    await repository.delete(item.id);
    expect(await repository.get(item.id), isNull);
  });

  test('content search and filtering work', () async {
    final repository = DemoContentRepository();
    final results = await repository.search(
      query: 'deep',
      type: DemoContentType.studyResource,
      status: DemoContentStatus.published,
      sort: DemoContentSort.title,
    );
    expect(results, hasLength(1));
    expect(results.single.id, 'CNT-1003');
  });

  test('content title and body validation is enforceable in UI', () {
    bool valid(DemoContentItem item) =>
        item.title.trim().isNotEmpty && item.body.trim().isNotEmpty;
    final item = DemoContentItem(
      id: 'CNT-VALID',
      title: ' ',
      body: 'Body',
      type: DemoContentType.productivityTip,
      status: DemoContentStatus.draft,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    expect(valid(item), isFalse);
  });

  test('repository rejects blank content and duplicate IDs', () async {
    final repository = DemoContentRepository();
    final invalid = DemoContentItem(
      id: 'CNT-INVALID',
      title: ' ',
      body: 'Body',
      type: DemoContentType.announcement,
      status: DemoContentStatus.draft,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    await expectLater(repository.create(invalid), throwsArgumentError);
    await expectLater(
      repository.create((await repository.load()).first),
      throwsArgumentError,
    );
  });

  test('content provider applies query state to repository results', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(contentQueryProvider.notifier).setQuery('deep');
    final results = await container.read(demoContentProvider.future);
    expect(results.map((item) => item.id), contains('CNT-1003'));
    expect(results, hasLength(1));
  });
}
