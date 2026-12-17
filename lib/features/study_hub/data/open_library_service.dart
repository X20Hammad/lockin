// Open Library public REST API client with categorized diagnostics.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/open_library_models.dart';

enum OpenLibraryFailureCategory {
  network,
  timeout,
  badRequest,
  notFound,
  rateLimited,
  server,
  invalidJson,
  invalidResponse,
  noResults,
  unknown,
}

final class OpenLibraryException implements Exception {
  const OpenLibraryException(
    this.message, {
    this.category = OpenLibraryFailureCategory.unknown,
    this.statusCode,
    this.resultCount = 0,
  });

  final String message;
  final OpenLibraryFailureCategory category;
  final int? statusCode;
  final int resultCount;

  @override
  String toString() => message;
}

final class OpenLibraryDiagnostics {
  const OpenLibraryDiagnostics({
    required this.endpointHost,
    required this.requestDuration,
    required this.statusCode,
    required this.resultCount,
    required this.category,
  });

  final String endpointHost;
  final Duration requestDuration;
  final int? statusCode;
  final int resultCount;
  final OpenLibraryFailureCategory category;
}

final class OpenLibraryService {
  OpenLibraryService({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration requestTimeout;

  OpenLibraryDiagnostics? lastDiagnostics;

  Future<OpenLibrarySearchPage> search({
    required String query,
    required int page,
    int limit = 20,
  }) async {
    final clean = query.trim();
    if (clean.isEmpty) {
      return const OpenLibrarySearchPage(books: [], total: 0);
    }
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? 1 : (limit > 100 ? 100 : limit);
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': clean,
      'page': '$safePage',
      'limit': '$safeLimit',
      'fields': 'key,title,author_name,first_publish_year,subject,cover_i,isbn',
    });
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'Lockin-Flutter/1.0',
            },
          )
          .timeout(requestTimeout);
      stopwatch.stop();
      lastDiagnostics = OpenLibraryDiagnostics(
        endpointHost: uri.host,
        requestDuration: stopwatch.elapsed,
        statusCode: response.statusCode,
        resultCount: 0,
        category: _statusCategory(response.statusCode),
      );
      if (response.statusCode == 400) {
        throw OpenLibraryException(
          'Open Library could not understand the search.',
          category: OpenLibraryFailureCategory.badRequest,
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode == 404) {
        throw OpenLibraryException(
          'The Open Library search service was not found.',
          category: OpenLibraryFailureCategory.notFound,
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode == 429) {
        throw OpenLibraryException(
          'Open Library is rate limiting requests. Wait briefly and retry.',
          category: OpenLibraryFailureCategory.rateLimited,
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode >= 500) {
        throw OpenLibraryException(
          'Open Library is unavailable right now. Try again shortly.',
          category: OpenLibraryFailureCategory.server,
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw OpenLibraryException(
          'Open Library returned HTTP ${response.statusCode}.',
          category: OpenLibraryFailureCategory.unknown,
          statusCode: response.statusCode,
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const OpenLibraryException(
          'Open Library returned an unexpected response.',
          category: OpenLibraryFailureCategory.invalidResponse,
        );
      }
      final docs = decoded['docs'];
      if (docs is! List) {
        throw const OpenLibraryException(
          'Open Library returned an unexpected search response.',
          category: OpenLibraryFailureCategory.invalidResponse,
        );
      }
      final books = <OpenLibraryBook>[];
      final seen = <String>{};
      for (var index = 0; index < docs.length; index++) {
        final item = docs[index];
        if (item is! Map) continue;
        final title = item['title'];
        if (title is! String || title.trim().isEmpty) continue;
        final rawKey = item['key'];
        final key = rawKey is String && rawKey.startsWith('/works/')
            ? rawKey
            : '/works/lockin-${Uri.encodeComponent(title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'))}-$index';
        if (!seen.add(key)) continue;
        final authors = item['author_name'] is List
            ? (item['author_name'] as List).whereType<String>().toList(
                growable: false,
              )
            : const <String>[];
        final subjects = item['subject'] is List
            ? (item['subject'] as List)
                  .take(8)
                  .whereType<String>()
                  .toList(growable: false)
            : const <String>[];
        final isbnValues = item['isbn'] is List
            ? (item['isbn'] as List).whereType<String>()
            : const Iterable<String>.empty();
        final year = item['first_publish_year'];
        final cover = item['cover_i'];
        books.add(
          OpenLibraryBook(
            workKey: key,
            title: title.trim(),
            authors: authors,
            firstPublicationYear: year is int ? year : null,
            subjects: subjects,
            coverId: cover is int ? cover : null,
            isbn: isbnValues.isEmpty ? null : isbnValues.first,
          ),
        );
      }
      final totalValue = decoded['numFound'];
      final total = totalValue is int ? totalValue : books.length;
      lastDiagnostics = OpenLibraryDiagnostics(
        endpointHost: uri.host,
        requestDuration: stopwatch.elapsed,
        statusCode: response.statusCode,
        resultCount: books.length,
        category: books.isEmpty
            ? OpenLibraryFailureCategory.noResults
            : OpenLibraryFailureCategory.unknown,
      );
      return OpenLibrarySearchPage(books: books, total: total);
    } on OpenLibraryException {
      rethrow;
    } on TimeoutException {
      stopwatch.stop();
      lastDiagnostics = OpenLibraryDiagnostics(
        endpointHost: uri.host,
        requestDuration: stopwatch.elapsed,
        statusCode: null,
        resultCount: 0,
        category: OpenLibraryFailureCategory.timeout,
      );
      throw const OpenLibraryException(
        'Open Library timed out. Check your connection and try again.',
        category: OpenLibraryFailureCategory.timeout,
      );
    } on FormatException {
      throw const OpenLibraryException(
        'Open Library returned invalid JSON.',
        category: OpenLibraryFailureCategory.invalidJson,
      );
    } on http.ClientException {
      throw const OpenLibraryException(
        'Could not reach Open Library. Check your network connection.',
        category: OpenLibraryFailureCategory.network,
      );
    } catch (_) {
      throw const OpenLibraryException(
        'Open Library request failed unexpectedly.',
        category: OpenLibraryFailureCategory.unknown,
      );
    }
  }

  OpenLibraryFailureCategory _statusCategory(int statusCode) {
    if (statusCode == 400) return OpenLibraryFailureCategory.badRequest;
    if (statusCode == 404) return OpenLibraryFailureCategory.notFound;
    if (statusCode == 429) return OpenLibraryFailureCategory.rateLimited;
    if (statusCode >= 500) return OpenLibraryFailureCategory.server;
    return OpenLibraryFailureCategory.unknown;
  }

  Future<OpenLibraryBook> fetchWork(OpenLibraryBook book) async {
    final key = book.workKey.startsWith('/works/')
        ? book.workKey
        : '/works/${book.workKey.replaceAll('/works/', '')}';
    final uri = Uri.https('openlibrary.org', '$key.json');
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'Lockin-Flutter/1.0',
            },
          )
          .timeout(requestTimeout);
      stopwatch.stop();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw OpenLibraryException(
          'Open Library returned HTTP ${response.statusCode}.',
          category: _statusCategory(response.statusCode),
          statusCode: response.statusCode,
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const OpenLibraryException(
          'Open Library returned an invalid work response.',
          category: OpenLibraryFailureCategory.invalidResponse,
        );
      }
      final descriptionValue = decoded['description'];
      String? description;
      if (descriptionValue is String) {
        description = descriptionValue;
      } else if (descriptionValue is Map &&
          descriptionValue['value'] is String) {
        description = descriptionValue['value'] as String;
      }
      final subjects = decoded['subjects'] is List
          ? (decoded['subjects'] as List)
                .take(12)
                .whereType<String>()
                .toList(growable: false)
          : book.subjects;
      return OpenLibraryBook(
        workKey: book.workKey,
        title: decoded['title'] is String
            ? decoded['title'] as String
            : book.title,
        authors: book.authors,
        firstPublicationYear: book.firstPublicationYear,
        subjects: subjects,
        coverId: book.coverId,
        isbn: book.isbn,
        description: description,
      );
    } on OpenLibraryException {
      rethrow;
    } on TimeoutException {
      throw const OpenLibraryException(
        'Open Library timed out while loading this record.',
        category: OpenLibraryFailureCategory.timeout,
      );
    } on http.ClientException {
      throw const OpenLibraryException(
        'Could not load this Open Library record.',
        category: OpenLibraryFailureCategory.network,
      );
    } on FormatException {
      throw const OpenLibraryException(
        'Open Library returned invalid JSON.',
        category: OpenLibraryFailureCategory.invalidJson,
      );
    } catch (_) {
      throw const OpenLibraryException(
        'Could not load this Open Library record.',
        category: OpenLibraryFailureCategory.unknown,
      );
    }
  }

  void close() => _client.close();
}
