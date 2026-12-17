// Fictional feedback models for the Admin moderation feature.

import 'package:flutter/foundation.dart';

enum DemoFeedbackCategory {
  general,
  featureSuggestion,
  bugReport,
  appExperience,
  other,
}

enum DemoFeedbackStatus {
  newFeedback,
  reviewed,
  planned,
  implemented,
  archived,
}

enum DemoFeedbackSort { newest, rating, status }

@immutable
final class DemoFeedback {
  const DemoFeedback({
    required this.id,
    required this.title,
    required this.message,
    required this.submittingUser,
    required this.category,
    required this.submissionDate,
    required this.status,
    this.rating,
    this.internalNotes = const [],
  });

  final String id;
  final String title;
  final String message;
  final String submittingUser;
  final DemoFeedbackCategory category;
  final DateTime submissionDate;
  final int? rating;
  final DemoFeedbackStatus status;
  final List<String> internalNotes;

  DemoFeedback copyWith({
    DemoFeedbackStatus? status,
    List<String>? internalNotes,
  }) => DemoFeedback(
    id: id,
    title: title,
    message: message,
    submittingUser: submittingUser,
    category: category,
    submissionDate: submissionDate,
    rating: rating,
    status: status ?? this.status,
    internalNotes: internalNotes ?? this.internalNotes,
  );
}
