// Tests for deterministic demo user repository behavior.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/users/data/demo_user_repository.dart';
import 'package:lockin_admin/features/users/domain/demo_user.dart';

void main() {
  test('search, filter, and sort work deterministically', () async {
    final repository = DemoUserRepository();
    final results = await repository.searchAndSort(
      query: 'lockin.local',
      role: DemoUserRole.admin,
      sort: DemoUserSort.name,
    );
    expect(results, isNotEmpty);
    expect(results.every((user) => user.role == DemoUserRole.admin), isTrue);
  });

  test('status and role updates mutate the session repository', () async {
    final repository = DemoUserRepository();
    var user = await repository.updateStatus(
      'USR-1001',
      DemoUserStatus.suspended,
    );
    expect(user.status, DemoUserStatus.suspended);
    user = await repository.updateRole('USR-1001', DemoUserRole.moderator);
    expect(user.role, DemoUserRole.moderator);
  });

  test('delete removes a demo user and reset reports success', () async {
    final repository = DemoUserRepository();
    await repository.resetPassword('USR-1001');
    await repository.deleteUser('USR-1001');
    expect(await repository.getUser('USR-1001'), isNull);
  });

  test('search supports user IDs', () async {
    final repository = DemoUserRepository();
    final results = await repository.searchAndSort(
      query: 'USR-1004',
      sort: DemoUserSort.name,
    );
    expect(results, hasLength(1));
    expect(results.single.id, 'USR-1004');
  });
}
