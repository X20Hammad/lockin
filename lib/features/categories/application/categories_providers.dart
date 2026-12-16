// Providers for observing and managing reusable categories.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/category.dart';
import '../../../core/providers/database_providers.dart';

/// Reactive, sorted category list.
final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);
