// Fictional report and moderation history models.

import 'package:flutter/foundation.dart';

enum DemoReportCategory {
  inappropriateContent,
  userBehavior,
  challengeIssue,
  technicalProblem,
  spamOrAbuse,
  other,
}

enum DemoReportPriority { low, medium, high, critical }

enum DemoReportStatus { open, underReview, resolved, dismissed }

enum DemoReportSort { newest, priority, status }

@immutable
final class DemoReportHistory {
  const DemoReportHistory({
    required this.timestamp,
    required this.actor,
    required this.action,
  });

  final DateTime timestamp;
  final String actor;
  final String action;
}

@immutable
final class DemoReport {
  const DemoReport({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.reportingUser,
    required this.submissionDate,
    required this.priority,
    required this.status,
    this.reportedUser,
    this.relatedReference,
    this.assignedModerator,
    this.internalNotes = const [],
    this.history = const [],
  });

  final String id;
  final DemoReportCategory category;
  final String title;
  final String description;
  final String reportingUser;
  final String? reportedUser;
  final String? relatedReference;
  final DateTime submissionDate;
  final DemoReportPriority priority;
  final DemoReportStatus status;
  final String? assignedModerator;
  final List<String> internalNotes;
  final List<DemoReportHistory> history;

  DemoReport copyWith({
    DemoReportPriority? priority,
    DemoReportStatus? status,
    String? assignedModerator,
    bool clearModerator = false,
    List<String>? internalNotes,
    List<DemoReportHistory>? history,
  }) => DemoReport(
    id: id,
    category: category,
    title: title,
    description: description,
    reportingUser: reportingUser,
    reportedUser: reportedUser,
    relatedReference: relatedReference,
    submissionDate: submissionDate,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    assignedModerator: clearModerator
        ? null
        : (assignedModerator ?? this.assignedModerator),
    internalNotes: internalNotes ?? this.internalNotes,
    history: history ?? this.history,
  );
}
