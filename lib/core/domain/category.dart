// Immutable category entity shared by commitments.

/// User-defined grouping and display metadata for commitments.
final class Category {
  /// Creates a category.
  const Category({
    required this.id,
    required this.name,
    required this.colorValue,
    this.iconKey,
    this.sortOrder = 0,
    required this.createdAt,
  });

  /// Stable UUID.
  final String id;

  /// Display name.
  final String name;

  /// ARGB color integer.
  final int colorValue;

  /// Optional icon identifier.
  final String? iconKey;

  /// Ordering position.
  final int sortOrder;

  /// Creation instant in UTC.
  final DateTime createdAt;

  /// Copies this category with selected fields replaced.
  Category copyWith({
    String? id,
    String? name,
    int? colorValue,
    String? iconKey,
    bool clearIconKey = false,
    int? sortOrder,
    DateTime? createdAt,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    iconKey: clearIconKey ? null : iconKey ?? this.iconKey,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Category &&
      id == other.id &&
      name == other.name &&
      colorValue == other.colorValue &&
      iconKey == other.iconKey &&
      sortOrder == other.sortOrder &&
      createdAt == other.createdAt;
  @override
  int get hashCode =>
      Object.hash(id, name, colorValue, iconKey, sortOrder, createdAt);
  @override
  String toString() =>
      'Category(id: $id, name: $name, colorValue: $colorValue, iconKey: $iconKey, sortOrder: $sortOrder, createdAt: $createdAt)';
}
