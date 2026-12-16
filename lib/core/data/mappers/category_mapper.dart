// Converts category Drift rows to and from domain entities.

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../domain/category.dart';

/// Maps category persistence objects and domain values.
final class CategoryMapper {
  /// Converts a database row to a domain category.
  static Category fromRow(CategoryRow row) => Category(
    id: row.id,
    name: row.name,
    colorValue: row.colorValue,
    iconKey: row.iconKey,
    sortOrder: row.sortOrder,
    createdAt: row.createdAt.toUtc(),
  );

  /// Converts a domain category to an insert/update companion.
  static CategoriesCompanion toCompanion(Category category) =>
      CategoriesCompanion.insert(
        id: category.id,
        name: category.name,
        colorValue: category.colorValue,
        iconKey: Value(category.iconKey),
        sortOrder: Value(category.sortOrder),
        createdAt: category.createdAt.toUtc(),
      );
}
