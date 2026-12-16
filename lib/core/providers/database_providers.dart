// Riverpod providers for the database and domain-only repository contracts.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/drift_category_repository.dart';
import '../data/repositories/drift_commitment_repository.dart';
import '../data/repositories/drift_completion_repository.dart';
import '../database/app_database.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/commitment_repository.dart';
import '../domain/repositories/completion_repository.dart';
import 'clock_provider.dart';

/// Opens and disposes the production Drift database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Category repository bound to [appDatabaseProvider].
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// Commitment repository bound to [appDatabaseProvider].
final commitmentRepositoryProvider = Provider<CommitmentRepository>(
  (ref) => DriftCommitmentRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// Completion repository bound to [appDatabaseProvider].
final completionRepositoryProvider = Provider<CompletionRepository>(
  (ref) => DriftCompletionRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);
