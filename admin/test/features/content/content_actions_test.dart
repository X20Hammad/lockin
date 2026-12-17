// Tests for content-management permission checks.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';
import 'package:lockin_admin/features/content/domain/content_actions.dart';

void main() {
  test('moderators can manage content while support cannot', () {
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

    expect(DemoContentActions.canManage(moderator), isTrue);
    expect(DemoContentActions.canManage(support), isFalse);
    expect(DemoContentActions.canManage(null), isFalse);
  });
}
