// Admin authentication state models.

import 'package:flutter/foundation.dart';

import 'admin_user.dart';

@immutable
final class AdminAuthState {
  const AdminAuthState({this.user, this.isLoading = false});

  static const signedOut = AdminAuthState();

  final AdminUser? user;
  final bool isLoading;
  bool get isAuthenticated => user != null;
}
