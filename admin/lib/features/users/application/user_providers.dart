// Riverpod providers and mutation controllers for demo user management.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_user_repository.dart';
import '../domain/demo_user.dart';

final userQueryProvider = NotifierProvider<UserQueryController, UserQuery>(
  UserQueryController.new,
);

final class UserQuery {
  const UserQuery({
    this.query = '',
    this.status,
    this.role,
    this.sort = DemoUserSort.name,
  });

  final String query;
  final DemoUserStatus? status;
  final DemoUserRole? role;
  final DemoUserSort sort;

  UserQuery copyWith({
    String? query,
    DemoUserStatus? status,
    bool clearStatus = false,
    DemoUserRole? role,
    bool clearRole = false,
    DemoUserSort? sort,
  }) => UserQuery(
    query: query ?? this.query,
    status: clearStatus ? null : (status ?? this.status),
    role: clearRole ? null : (role ?? this.role),
    sort: sort ?? this.sort,
  );
}

class UserQueryController extends Notifier<UserQuery> {
  @override
  UserQuery build() => const UserQuery();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setStatus(DemoUserStatus? status) =>
      state = state.copyWith(status: status, clearStatus: status == null);

  void setRole(DemoUserRole? role) =>
      state = state.copyWith(role: role, clearRole: role == null);

  void setSort(DemoUserSort sort) => state = state.copyWith(sort: sort);

  void clear() => state = const UserQuery();
}

final demoUsersProvider = FutureProvider<List<DemoManagedUser>>((ref) async {
  final query = ref.watch(userQueryProvider);
  final repository = ref.watch(userRepositoryProvider);
  return repository.searchAndSort(
    query: query.query,
    status: query.status,
    role: query.role,
    sort: query.sort,
  );
});

final allDemoUsersProvider = FutureProvider<List<DemoManagedUser>>(
  (ref) => ref.watch(userRepositoryProvider).loadUsers(),
);

final demoUserDetailsProvider = FutureProvider.family<DemoManagedUser?, String>(
  (ref, id) => ref.watch(userRepositoryProvider).getUser(id),
);
