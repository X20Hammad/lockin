// Open Library public REST API client.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/open_library_models.dart';

final class OpenLibraryException implements Exception {
  const OpenLibraryException(this.message);
  final String message;
  @override
  String toString() => message;
}

final class OpenLibraryService {
  OpenLibraryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<OpenLibrarySearchPage> search({
    required String query,
    required int page,
    int limit = 20,
  }) async {
    final clean = query.trim();
    if (clean.isEmpty) {
      return const OpenLibrarySearchPage(books: [], total: 0);
    }

    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': clean,
      'page': '$page',
      'limit': '$limit',
      'fields': 'key,title,author_name,first_publish_year,subject,cover_i,isbn',
    });
    try {
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw OpenLibraryException(
          'Open Library returned HTTP ${response.statusCode}.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const OpenLibraryException(
          'Open Library returned an invalid response.',
        );
      }
      final docs = decoded['docs'];
      if (docs is! List) {
        throw const OpenLibraryException(
          'Open Library response did not contain search documents.',
        );
      }
      final books = <OpenLibraryBook>[];
      final seen = <String>{};
      for (final item in docs) {
        if (item is! Map) continue;
        final key = item['key'];
        final title = item['title'];
        if (key is! String || title is! String || key.isEmpty || title.isEmpty)
          continue;
        if (!seen.add(key)) continue;
        final authors = (item['author_name'] is List)
            ? (item['author_name'] as List).whereType<String>().toList(
                growable: false,
              )
            : const <String>[];
        final subjects = (item['subject'] is List)
            ? (item['subject'] as List)
                  .take(8)
                  .whereType<String>()
                  .toList(growable: false)
            : const <String>[];
        final isbnList = item['isbn'] is List
            ? item['isbn'] as List
            : const <Object?>[];
        final isbnValues = isbnList.whereType<String>();
        final isbn = isbnValues.isEmpty ? null : isbnValues.first;
        final year = item['first_publish_year'];
        final cover = item['cover_i'];
        books.add(
          OpenLibraryBook(
            workKey: key,
            title: title,
            authors: authors,
            firstPublicationYear: year is int ? year : null,
            subjects: subjects,
            coverId: cover is int ? cover : null,
            isbn: isbn,
          ),
        );
      }
      final totalValue = decoded['numFound'];
      return OpenLibrarySearchPage(
        books: books,
        total: totalValue is int ? totalValue : books.length,
      );
    } on OpenLibraryException {
      rethrow;
    } on FormatException {
      throw const OpenLibraryException('Open Library returned invalid JSON.');
    } catch (_) {
      throw const OpenLibraryException(
        'Could not reach Open Library. Check your connection and try again.',
      );
    }
  }

  Future<OpenLibraryBook> fetchWork(OpenLibraryBook book) async {
    final key = book.workKey.startsWith('/')
        ? book.workKey
        : '/works/${book.workKey}';
    final uri = Uri.https('openlibrary.org', '$key.json');
    try {
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw OpenLibraryException(
          'Open Library returned HTTP ${response.statusCode}.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const OpenLibraryException(
          'Open Library returned an invalid work response.',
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
    } catch (_) {
      throw const OpenLibraryException(
        'Could not load this Open Library record.',
      );
    }
  }

  void close() => _client.close();
}
