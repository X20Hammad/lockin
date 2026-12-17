// Drift repository for saved books and reading goals.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/domain/clock.dart';
import '../domain/open_library_models.dart';
import '../domain/saved_book.dart';
import 'open_library_service.dart';

final openLibraryServiceProvider = Provider<OpenLibraryService>((ref) {
  final service = OpenLibraryService();
  ref.onDispose(service.close);
  return service;
});

final studyHubRepositoryProvider = Provider<StudyHubRepository>((ref) {
  return StudyHubRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  );
});

final savedBooksProvider = StreamProvider<List<SavedBook>>(
  (ref) => ref.watch(studyHubRepositoryProvider).watchSavedBooks(),
);

final class StudyHubRepository {
  StudyHubRepository(this.database, this.clock);

  final AppDatabase database;
  final Clock clock;

  Stream<List<SavedBook>> watchSavedBooks() {
    final query = database.select(database.readingBooks)
      ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]);
    return query.watch().map(
      (rows) => rows.map(_mapSavedBook).toList(growable: false),
    );
  }

  Future<SavedBook?> getSavedBook(String workKey) async {
    final row = await (database.select(
      database.readingBooks,
    )..where((table) => table.workKey.equals(workKey))).getSingleOrNull();
    return row == null ? null : _mapSavedBook(row);
  }

  Future<void> saveBook(OpenLibraryBook book) async {
    final now = clock.now().toUtc();
    await database
        .into(database.readingBooks)
        .insertOnConflictUpdate(
          ReadingBooksCompanion(
            workKey: Value(book.workKey),
            title: Value(book.title),
            authors: Value(jsonEncode(book.authors)),
            subjects: Value(jsonEncode(book.subjects)),
            isbn: Value(book.isbn),
            description: Value(book.description),
            openLibraryUrl: Value(book.openLibraryUrl),
            coverId: Value(book.coverId),
            firstPublicationYear: Value(book.firstPublicationYear),
            status: const Value('want_to_read'),
            progressPages: const Value(0),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> updateSavedBook(
    SavedBook book, {
    ReadingStatus? status,
    int? progressPages,
    int? totalPages,
    String? notes,
    String? description,
  }) async {
    final statusValue = status ?? book.status;
    final progress = progressPages ?? book.progressPages;
    final now = clock.now().toUtc();
    await (database.update(
      database.readingBooks,
    )..where((row) => row.workKey.equals(book.workKey))).write(
      ReadingBooksCompanion(
        status: Value(_statusName(statusValue)),
        progressPages: Value(progress),
        totalPages: totalPages == null
            ? const Value.absent()
            : Value(totalPages),
        notes: notes == null ? const Value.absent() : Value(notes),
        description: description == null
            ? const Value.absent()
            : Value(description),
        completedAt: Value(statusValue == ReadingStatus.completed ? now : null),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> removeBook(String workKey) async {
    await (database.delete(
      database.readingBooks,
    )..where((row) => row.workKey.equals(workKey))).go();
  }

  Future<void> setReadingGoal({
    required String periodType,
    required String periodKey,
    required int targetBooks,
  }) async {
    if (targetBooks < 1) {
      throw ArgumentError('Reading goal must be at least 1 book.');
    }
    await database
        .into(database.readingGoals)
        .insertOnConflictUpdate(
          ReadingGoalsCompanion(
            periodKey: Value(periodKey),
            periodType: Value(periodType),
            targetBooks: Value(targetBooks),
            updatedAt: Value(clock.now().toUtc()),
          ),
        );
  }

  Future<int?> getReadingGoal({
    required String periodType,
    required String periodKey,
  }) async {
    final row = await (database.select(
      database.readingGoals,
    )..where((table) => table.periodKey.equals(periodKey))).getSingleOrNull();
    return row?.periodType == periodType ? row?.targetBooks : null;
  }

  Future<int> completedBooksInMonth(DateTime month) async {
    final prefix =
        '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}-';
    final rows = await database.select(database.readingBooks).get();
    return rows.where((row) {
      final completed = row.completedAt;
      return row.status == 'completed' &&
          completed != null &&
          completed.toIso8601String().startsWith(prefix);
    }).length;
  }

  SavedBook _mapSavedBook(ReadingBookRow row) {
    List<String> decodeList(String value) {
      try {
        final decoded = jsonDecode(value);
        return decoded is List
            ? decoded.whereType<String>().toList(growable: false)
            : const <String>[];
      } catch (_) {
        return const <String>[];
      }
    }

    return SavedBook(
      workKey: row.workKey,
      title: row.title,
      authors: decodeList(row.authors),
      subjects: decodeList(row.subjects),
      isbn: row.isbn,
      description: row.description,
      openLibraryUrl: row.openLibraryUrl,
      coverId: row.coverId,
      firstPublicationYear: row.firstPublicationYear,
      status: _statusFromName(row.status),
      progressPages: row.progressPages,
      totalPages: row.totalPages,
      notes: row.notes,
      completedAt: row.completedAt?.toUtc(),
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
    );
  }

  static ReadingStatus _statusFromName(String value) => switch (value) {
    'currently_reading' => ReadingStatus.currentlyReading,
    'completed' => ReadingStatus.completed,
    _ => ReadingStatus.wantToRead,
  };

  static String _statusName(ReadingStatus status) => switch (status) {
    ReadingStatus.wantToRead => 'want_to_read',
    ReadingStatus.currentlyReading => 'currently_reading',
    ReadingStatus.completed => 'completed',
  };
}
