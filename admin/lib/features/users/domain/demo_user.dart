// Fictional demo user models for the Admin User Management module.

import 'package:flutter/foundation.dart';

enum DemoUserStatus { active, suspended, deactivated }

enum DemoUserRole { superAdmin, admin, moderator, support, user }

enum DemoUserSort { name, registered, activity }

@immutable
final class DemoManagedUser {
  const DemoManagedUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.status,
    required this.registeredAt,
    required this.lastActiveAt,
    required this.tasksCompleted,
    required this.habitsTracked,
    required this.focusSessions,
    required this.booksSaved,
    required this.activity,
  });

  final String id;
  final String fullName;
  final String email;
  final DemoUserRole role;
  final DemoUserStatus status;
  final DateTime registeredAt;
  final DateTime lastActiveAt;
  final int tasksCompleted;
  final int habitsTracked;
  final int focusSessions;
  final int booksSaved;
  final List<DemoUserActivity> activity;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  DemoManagedUser copyWith({DemoUserRole? role, DemoUserStatus? status}) =>
      DemoManagedUser(
        id: id,
        fullName: fullName,
        email: email,
        role: role ?? this.role,
        status: status ?? this.status,
        registeredAt: registeredAt,
        lastActiveAt: lastActiveAt,
        tasksCompleted: tasksCompleted,
        habitsTracked: habitsTracked,
        focusSessions: focusSessions,
        booksSaved: booksSaved,
        activity: activity,
      );
}

@immutable
final class DemoUserActivity {
  const DemoUserActivity({required this.title, required this.timestamp});

  final String title;
  final DateTime timestamp;
}
