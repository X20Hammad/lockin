// Fictional demo content models for Admin Content Management.

import 'package:flutter/foundation.dart';

enum DemoContentType {
  announcement,
  productivityTip,
  studyResource,
  motivationalMessage,
}

enum DemoContentStatus { draft, published, archived }

enum DemoContentSort { newest, title }

@immutable
final class DemoContentItem {
  const DemoContentItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.scheduledAt,
  });

  final String id;
  final String title;
  final String body;
  final DemoContentType type;
  final DemoContentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? scheduledAt;

  DemoContentItem copyWith({
    String? title,
    String? body,
    DemoContentType? type,
    DemoContentStatus? status,
    DateTime? updatedAt,
    DateTime? scheduledAt,
    bool clearSchedule = false,
  }) => DemoContentItem(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    type: type ?? this.type,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    scheduledAt: clearSchedule ? null : (scheduledAt ?? this.scheduledAt),
  );
}
