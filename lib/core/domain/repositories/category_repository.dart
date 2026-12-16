// Public category repository contract exposing domain entities only.

import '../category.dart';

/// Reads and writes commitment categories.
abstract interface class CategoryRepository {
  /// Watches all categories ordered for display.
  Stream<List<Category>> watchAll();

  /// Gets a category by UUID, or null when absent.
  Future<Category?> getById(String id);

  /// Creates a category.
  Future<Category> create(Category category);

  /// Updates an existing category.
  Future<Category> update(Category category);

  /// Deletes a category and uncategorizes its commitments.
  Future<void> delete(String id);
}
