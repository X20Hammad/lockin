// In-memory deterministic demo user repository for current app sessions.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/demo_user.dart';
import '../domain/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => DemoUserRepository(),
);

final class DemoUserRepository implements UserRepository {
  DemoUserRepository() {
    _users = _seedUsers();
  }

  late List<DemoManagedUser> _users;
  static final _registeredBase = DateTime.utc(2025, 1, 10);
  static final _activeBase = DateTime.utc(2026, 12, 17, 12);

  List<DemoManagedUser> _seedUsers() {
    final seeds = <Map<String, Object>>[
      {
        'id': 'USR-1001',
        'name': 'Aisha Khan',
        'email': 'aisha.khan@example.com',
        'role': DemoUserRole.user,
        'status': DemoUserStatus.active,
        'registered': 10,
        'active': 2,
        'tasks': 342,
        'habits': 18,
        'focus': 96,
        'books': 11,
      },
      {
        'id': 'ADM-2001',
        'name': 'Lockin Demo Admin',
        'email': 'superadmin@lockin.local',
        'role': DemoUserRole.superAdmin,
        'status': DemoUserStatus.active,
        'registered': 420,
        'active': 1,
        'tasks': 220,
        'habits': 12,
        'focus': 74,
        'books': 8,
      },
      {
        'id': 'USR-1002',
        'name': 'Hassan Raza',
        'email': 'hassan.raza@example.com',
        'role': DemoUserRole.user,
        'status': DemoUserStatus.suspended,
        'registered': 80,
        'active': 18,
        'tasks': 128,
        'habits': 9,
        'focus': 31,
        'books': 4,
      },
      {
        'id': 'MOD-3001',
        'name': 'Mina Zafar',
        'email': 'moderator@lockin.local',
        'role': DemoUserRole.moderator,
        'status': DemoUserStatus.active,
        'registered': 300,
        'active': 3,
        'tasks': 176,
        'habits': 14,
        'focus': 52,
        'books': 7,
      },
      {
        'id': 'SUP-4001',
        'name': 'Omar Siddiqui',
        'email': 'support@lockin.local',
        'role': DemoUserRole.support,
        'status': DemoUserStatus.active,
        'registered': 260,
        'active': 5,
        'tasks': 84,
        'habits': 7,
        'focus': 20,
        'books': 3,
      },
      {
        'id': 'USR-1003',
        'name': 'Sana Malik',
        'email': 'sana.malik@example.com',
        'role': DemoUserRole.user,
        'status': DemoUserStatus.deactivated,
        'registered': 150,
        'active': 60,
        'tasks': 54,
        'habits': 5,
        'focus': 12,
        'books': 2,
      },
      {
        'id': 'USR-1004',
        'name': 'Bilal Ahmed',
        'email': 'bilal.ahmed@example.com',
        'role': DemoUserRole.user,
        'status': DemoUserStatus.active,
        'registered': 40,
        'active': 8,
        'tasks': 215,
        'habits': 21,
        'focus': 68,
        'books': 13,
      },
      {
        'id': 'ADM-2002',
        'name': 'Zara Ali',
        'email': 'admin@lockin.local',
        'role': DemoUserRole.admin,
        'status': DemoUserStatus.active,
        'registered': 360,
        'active': 4,
        'tasks': 198,
        'habits': 16,
        'focus': 61,
        'books': 9,
      },
    ];
    return [
      for (final seed in seeds)
        DemoManagedUser(
          id: seed['id'] as String,
          fullName: seed['name'] as String,
          email: seed['email'] as String,
          role: seed['role'] as DemoUserRole,
          status: seed['status'] as DemoUserStatus,
          registeredAt: _registeredBase.subtract(
            Duration(days: seed['registered'] as int),
          ),
          lastActiveAt: _activeBase.subtract(
            Duration(hours: seed['active'] as int),
          ),
          tasksCompleted: seed['tasks'] as int,
          habitsTracked: seed['habits'] as int,
          focusSessions: seed['focus'] as int,
          booksSaved: seed['books'] as int,
          activity: [
            DemoUserActivity(
              title: 'Completed a demo task',
              timestamp: _activeBase.subtract(const Duration(hours: 3)),
            ),
            DemoUserActivity(
              title: 'Updated a demo habit',
              timestamp: _activeBase.subtract(const Duration(hours: 11)),
            ),
            DemoUserActivity(
              title: 'Opened a demo reading list',
              timestamp: _activeBase.subtract(const Duration(days: 1)),
            ),
          ],
        ),
    ];
  }

  @override
  Future<List<DemoManagedUser>> loadUsers() async => List.unmodifiable(_users);

  @override
  Future<DemoManagedUser?> getUser(String id) async {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  @override
  Future<List<DemoManagedUser>> searchAndSort({
    required String query,
    DemoUserStatus? status,
    DemoUserRole? role,
    required DemoUserSort sort,
  }) async {
    var result = List<DemoManagedUser>.of(_users);
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      result = result
          .where(
            (user) =>
                user.fullName.toLowerCase().contains(needle) ||
                user.email.toLowerCase().contains(needle) ||
                user.id.toLowerCase().contains(needle),
          )
          .toList();
    }
    if (status != null) {
      result = result.where((user) => user.status == status).toList();
    }
    if (role != null) {
      result = result.where((user) => user.role == role).toList();
    }
    result.sort(switch (sort) {
      DemoUserSort.name => (a, b) => a.fullName.toLowerCase().compareTo(
        b.fullName.toLowerCase(),
      ),
      DemoUserSort.registered => (a, b) => b.registeredAt.compareTo(
        a.registeredAt,
      ),
      DemoUserSort.activity => (a, b) => b.lastActiveAt.compareTo(
        a.lastActiveAt,
      ),
    });
    return List.unmodifiable(result);
  }

  @override
  Future<DemoManagedUser> updateStatus(String id, DemoUserStatus status) async {
    final index = _users.indexWhere((user) => user.id == id);
    if (index < 0) throw ArgumentError('Demo user not found.');
    final updated = _users[index].copyWith(status: status);
    _users = List.of(_users)..[index] = updated;
    return updated;
  }

  @override
  Future<DemoManagedUser> updateRole(String id, DemoUserRole role) async {
    final index = _users.indexWhere((user) => user.id == id);
    if (index < 0) throw ArgumentError('Demo user not found.');
    final updated = _users[index].copyWith(role: role);
    _users = List.of(_users)..[index] = updated;
    return updated;
  }

  @override
  Future<void> resetPassword(String id) async {
    final exists = await getUser(id);
    if (exists == null) throw ArgumentError('Demo user not found.');
  }

  @override
  Future<void> deleteUser(String id) async {
    _users = _users.where((user) => user.id != id).toList();
  }
}
