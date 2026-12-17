// Admin user and role models for the authentication-ready foundation.

import 'package:flutter/foundation.dart';

enum AdminRole { superAdmin, admin, moderator, support }

enum AdminPermission {
  viewDashboard,
  viewUsers,
  manageUsers,
  manageContent,
  manageChallenges,
  reviewReports,
  viewAnalytics,
  manageSystemSettings,
}

@immutable
final class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String email;
  final String displayName;
  final AdminRole role;

  bool hasPermission(AdminPermission permission) =>
      AdminPermissions.forRole(role).contains(permission);
}

abstract final class AdminPermissions {
  static const all = AdminPermission.values;

  static Set<AdminPermission> forRole(AdminRole role) => switch (role) {
    AdminRole.superAdmin => Set.unmodifiable(all),
    AdminRole.admin => const {
      AdminPermission.viewDashboard,
      AdminPermission.viewUsers,
      AdminPermission.manageUsers,
      AdminPermission.manageContent,
      AdminPermission.manageChallenges,
      AdminPermission.reviewReports,
      AdminPermission.viewAnalytics,
      AdminPermission.manageSystemSettings,
    },
    AdminRole.moderator => const {
      AdminPermission.viewDashboard,
      AdminPermission.viewUsers,
      AdminPermission.manageContent,
      AdminPermission.manageChallenges,
      AdminPermission.reviewReports,
      AdminPermission.viewAnalytics,
    },
    AdminRole.support => const {
      AdminPermission.viewDashboard,
      AdminPermission.viewUsers,
      AdminPermission.reviewReports,
      AdminPermission.viewAnalytics,
    },
  };
}
