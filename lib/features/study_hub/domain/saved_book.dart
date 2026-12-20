// Locally persisted reading library model.

import 'package:flutter/foundation.dart';

enum ReadingStatus { wantToRead, currentlyReading, completed }

@immutable
final class SavedBook {
  const SavedBook({
    required this.workKey,
    required this.title,
    required this.authors,
    required this.subjects,
    required this.openLibraryUrl,
    required this.status,
    required this.progressPages,
    required this.createdAt,
    required this.updatedAt,
    this.coverId,
    this.firstPublicationYear,
    this.isbn,
    this.description,
    this.totalPages,
    this.notes,
    this.completedAt,
  });

  final String workKey;
  final String title;
  final List<String> authors;
  final List<String> subjects;
  final String openLibraryUrl;
  final ReadingStatus status;
  final int progressPages;
  final int? totalPages;
  final int? coverId;
  final int? firstPublicationYear;
  final String? isbn;
  final String? description;
  final String? notes;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get progress => totalPages == null || totalPages! <= 0
      ? 0
      : (progressPages / totalPages!).clamp(0, 1);

  String get coverUrl => coverId == null
      ? ''
      : 'https://covers.openlibrary.org/b/id/$coverId-L.jpg';
}
