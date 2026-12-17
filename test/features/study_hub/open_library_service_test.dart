// Deterministic tests for the Open Library REST API client.

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lockin/features/study_hub/data/open_library_service.dart';

void main() {
  test('successful search parses books and pagination total', () async {
    final service = OpenLibraryService(
      client: MockClient((request) async {
        expect(request.url.queryParameters['q'], 'atomic habits');
        expect(request.url.queryParameters['page'], '2');
        expect(request.url.host, 'openlibrary.org');
        return http.Response(
          '{"numFound":21,"docs":[{"key":"/works/OL1W","title":"Atomic Habits","author_name":["James Clear"],"first_publish_year":2018,"cover_i":123,"isbn":["9780735211292"]}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final page = await service.search(query: 'atomic habits', page: 2);
    expect(page.total, 21);
    expect(page.books, hasLength(1));
    expect(page.books.single.title, 'Atomic Habits');
    expect(page.books.single.coverUrl, contains('123'));
  });

  test('empty search results are represented explicitly', () async {
    final service = OpenLibraryService(
      client: MockClient(
        (_) async => http.Response('{"numFound":0,"docs":[]}', 200),
      ),
    );
    final page = await service.search(query: 'zzzz-no-result', page: 1);
    expect(page.total, 0);
    expect(page.books, isEmpty);
  });

  test('malformed JSON is categorized as invalid JSON', () async {
    final service = OpenLibraryService(
      client: MockClient((_) async => http.Response('{bad', 200)),
    );
    await expectLater(
      service.search(query: 'test', page: 1),
      throwsA(
        isA<OpenLibraryException>().having(
          (error) => error.category,
          'category',
          OpenLibraryFailureCategory.invalidJson,
        ),
      ),
    );
  });

  test('unexpected response structure is invalid response', () async {
    final service = OpenLibraryService(
      client: MockClient(
        (_) async => http.Response('{"unexpected":true}', 200),
      ),
    );
    await expectLater(
      service.search(query: 'test', page: 1),
      throwsA(
        isA<OpenLibraryException>().having(
          (error) => error.category,
          'category',
          OpenLibraryFailureCategory.invalidResponse,
        ),
      ),
    );
  });

  for (final spec in [
    (400, OpenLibraryFailureCategory.badRequest),
    (404, OpenLibraryFailureCategory.notFound),
    (429, OpenLibraryFailureCategory.rateLimited),
    (500, OpenLibraryFailureCategory.server),
  ]) {
    test('HTTP ${spec.$1} is categorized correctly', () async {
      final service = OpenLibraryService(
        client: MockClient((_) async => http.Response('error', spec.$1)),
      );
      await expectLater(
        service.search(query: 'test', page: 1),
        throwsA(
          isA<OpenLibraryException>().having(
            (error) => error.category,
            'category',
            spec.$2,
          ),
        ),
      );
    });
  }

  test('request timeout is categorized as timeout', () async {
    final service = OpenLibraryService(
      requestTimeout: const Duration(milliseconds: 5),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('{}', 200);
      }),
    );
    await expectLater(
      service.search(query: 'test', page: 1),
      throwsA(
        isA<OpenLibraryException>().having(
          (error) => error.category,
          'category',
          OpenLibraryFailureCategory.timeout,
        ),
      ),
    );
  });

  test('network exception is categorized as network', () async {
    final service = OpenLibraryService(
      client: MockClient((_) async {
        throw http.ClientException('offline');
      }),
    );
    await expectLater(
      service.search(query: 'test', page: 1),
      throwsA(
        isA<OpenLibraryException>().having(
          (error) => error.category,
          'category',
          OpenLibraryFailureCategory.network,
        ),
      ),
    );
  });

  test('missing fields and cover are handled safely', () async {
    final service = OpenLibraryService(
      client: MockClient(
        (_) async => http.Response(
          '{"numFound":1,"docs":[{"key":"/works/OL1W","title":"Known title","author_name":null,"subject":"not-a-list","cover_i":"missing"}]}',
          200,
        ),
      ),
    );
    final page = await service.search(query: 'known', page: 1);
    expect(page.books.single.authors, isEmpty);
    expect(page.books.single.subjects, isEmpty);
    expect(page.books.single.coverUrl, isNull);
  });

  test('query is URL encoded and safe pagination is enforced', () async {
    final service = OpenLibraryService(
      client: MockClient((request) async {
        expect(request.url.queryParameters['q'], 'C++ & data');
        expect(request.url.queryParameters['page'], '1');
        expect(request.url.queryParameters['limit'], '100');
        return http.Response('{"numFound":0,"docs":[]}', 200);
      }),
    );
    await service.search(query: 'C++ & data', page: 0, limit: 999);
  });

  test('diagnostics record host, status, duration, and count', () async {
    final service = OpenLibraryService(
      client: MockClient(
        (_) async => http.Response(
          '{"numFound":1,"docs":[{"key":"/works/OL1W","title":"One"}]}',
          200,
        ),
      ),
    );
    await service.search(query: 'one', page: 1);
    expect(service.lastDiagnostics?.endpointHost, 'openlibrary.org');
    expect(service.lastDiagnostics?.statusCode, 200);
    expect(service.lastDiagnostics?.resultCount, 1);
  });
}
