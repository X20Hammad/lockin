// Drift-backed implementation of the category repository.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../domain/category.dart';
import '../../domain/clock.dart';
import '../../domain/exceptions.dart';
import '../../domain/repositories/category_repository.dart';
import '../mappers/category_mapper.dart';
import 'repository_helpers.dart';

/// SQLite implementation of [CategoryRepository].
final class DriftCategoryRepository implements CategoryRepository {
  /// Creates a repository using [database] and [clock].
  DriftCategoryRepository(this.database, this.clock);

  /// Database accessed by this repository.
  final AppDatabase database;

  /// Timestamp source.
  final Clock clock;
  static const Uuid _uuid = Uuid();

  @override
  Stream<List<Category>> watchAll() =>
      (database.select(database.categories)..orderBy([
            (row) => OrderingTerm.asc(row.sortOrder),
            (row) => OrderingTerm.asc(row.name),
          ]))
          .watch()
          .map(
            (rows) => rows.map(CategoryMapper.fromRow).toList(growable: false),
          );
  @override
  Future<Category?> getById(String id) async {
    final row = await (database.select(
      database.categories,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : CategoryMapper.fromRow(row);
  }

  @override
  Future<Category> create(Category category) async {
    validateText(category.name, 'Category name', 50);
    final value = category.copyWith(
      id: category.id.isEmpty ? _uuid.v4() : category.id,
      createdAt: clock.now().toUtc(),
    );
    await translateWrite(
      () => database
          .into(database.categories)
          .insert(CategoryMapper.toCompanion(value)),
    );
    return value;
  }

  @override
  Future<Category> update(Category category) async {
    validateText(category.name, 'Category name', 50);
    return translateWrite(() async {
      final changed =
          await (database.update(database.categories)
                ..where((row) => row.id.equals(category.id)))
              .write(CategoryMapper.toCompanion(category));
      if (changed == 0) throw const NotFoundException('Category not found');
      return category;
    });
  }

  @override
  Future<void> delete(String id) async {
    await translateWrite(
      () => database.transaction(() async {
        final changed = await (database.delete(
          database.categories,
        )..where((row) => row.id.equals(id))).go();
        if (changed == 0) throw const NotFoundException('Category not found');
      }),
    );
  }
}
