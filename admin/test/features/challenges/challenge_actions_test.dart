// Tests for challenge-management permission checks.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';
import 'package:lockin_admin/features/challenges/domain/challenge_actions.dart';

void main() {
  test('moderators can manage challenges while support cannot', () {
    const moderator = AdminUser(
      id: 'moderator',
      email: 'moderator@lockin.local',
      displayName: 'Demo Moderator',
      role: AdminRole.moderator,
    );
    const support = AdminUser(
      id: 'support',
      email: 'support@lockin.local',
      displayName: 'Demo Support',
      role: AdminRole.support,
    );

    expect(DemoChallengeActions.canManage(moderator), isTrue);
    expect(DemoChallengeActions.canManage(support), isFalse);
    expect(DemoChallengeActions.canManage(null), isFalse);
  });
}
