// Tests for trusted Firebase Admin claim access states.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/core/firebase/firebase_admin_access.dart';

void main() {
  test('Admin access states distinguish authorization and absence', () {
    expect(FirebaseAdminAccess.authorized, isNot(FirebaseAdminAccess.denied));
    expect(
      FirebaseAdminAccess.unavailable,
      isNot(FirebaseAdminAccess.authorized),
    );
  });

  test('failed custom-claim lookup is not authorized', () {
    expect(FirebaseAdminAccess.failed, isNot(FirebaseAdminAccess.authorized));
  });
}
