// Read-only real Firebase profile directory for trusted Admin sessions.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/demo_user.dart';
import '../../../core/firebase/firebase_admin_access.dart';

final trustedFirestoreUsersProvider = FutureProvider<List<DemoManagedUser>?>((
  ref,
) async {
  final access = await ref.watch(firebaseAdminAccessProvider.future);
  if (access != FirebaseAdminAccess.authorized) return null;
  return ref.watch(firestoreUsersProvider.future);
});

final firestoreUsersProvider = FutureProvider<List<DemoManagedUser>>((
  ref,
) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .limit(200)
      .get();
  return [for (final document in snapshot.docs) _mapUser(document)];
});

DemoManagedUser _mapUser(QueryDocumentSnapshot<Map<String, dynamic>> document) {
  final data = document.data();
  final profile = data['profile'] is Map
      ? Map<String, dynamic>.from(data['profile'] as Map)
      : const <String, dynamic>{};
  final displayName =
      profile['displayName'] is String &&
          (profile['displayName'] as String).trim().isNotEmpty
      ? profile['displayName'] as String
      : 'Firebase user';
  final email = data['email'] is String ? data['email'] as String : '';
  final createdValue = data['createdAt'];
  final updatedValue = data['updatedAt'];
  final registeredAt = createdValue is Timestamp
      ? createdValue.toDate().toUtc()
      : DateTime.utc(1970);
  final lastActiveAt = updatedValue is Timestamp
      ? updatedValue.toDate().toUtc()
      : registeredAt;
  return DemoManagedUser(
    id: document.id,
    fullName: displayName,
    email: email,
    role: DemoUserRole.user,
    status: DemoUserStatus.active,
    registeredAt: registeredAt,
    lastActiveAt: lastActiveAt,
    tasksCompleted: 0,
    habitsTracked: 0,
    focusSessions: 0,
    booksSaved: 0,
    activity: const [],
  );
}
