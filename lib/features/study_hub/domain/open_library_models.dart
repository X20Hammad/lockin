// Typed Open Library search and work models.

import 'package:flutter/foundation.dart';

@immutable
final class OpenLibraryBook {
  const OpenLibraryBook({
    required this.workKey,
    required this.title,
    required this.authors,
    this.firstPublicationYear,
    required this.subjects,
    this.coverId,
    this.isbn,
    this.description,
  });

  final String workKey;
  final String title;
  final List<String> authors;
  final int? firstPublicationYear;
  final List<String> subjects;
  final int? coverId;
  final String? isbn;
  final String? description;

  String get openLibraryUrl => 'https://openlibrary.org$workKey';

  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
}

@immutable
final class OpenLibrarySearchPage {
  const OpenLibrarySearchPage({required this.books, required this.total});

  final List<OpenLibraryBook> books;
  final int total;
}
