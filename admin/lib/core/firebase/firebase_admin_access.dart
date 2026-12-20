// Trusted Firebase custom-claim check for future real Admin authorization.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAdminAccessProvider = FutureProvider<FirebaseAdminAccess>((
  ref,
) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return FirebaseAdminAccess.unavailable;
  try {
    final result = await user.getIdTokenResult();
    final claims = result.claims ?? const <String, dynamic>{};
    final role = claims['adminRole'];
    final isAdmin =
        claims['admin'] == true || role == 'superAdmin' || role == 'admin';
    return isAdmin
        ? FirebaseAdminAccess.authorized
        : FirebaseAdminAccess.denied;
  } catch (_) {
    return FirebaseAdminAccess.failed;
  }
});

enum FirebaseAdminAccess { authorized, denied, unavailable, failed }
