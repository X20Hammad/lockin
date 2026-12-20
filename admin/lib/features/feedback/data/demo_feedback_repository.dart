// Deterministic in-memory demo feedback repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/admin_user.dart';
import '../../reports/domain/report_actions.dart';
import '../domain/demo_feedback.dart';
import '../domain/feedback_repository.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => DemoFeedbackRepository(),
);

final class DemoFeedbackRepository implements FeedbackRepository {
  DemoFeedbackRepository();

  final List<DemoFeedback> _items = [
    DemoFeedback(
      id: 'FDB-1001',
      title: 'Dark mode dashboard widget',
      message: 'A fictional user suggests easier theme switching for dashboard widgets.',
      submittingUser: 'Aisha Khan (USR-1001)',
      category: DemoFeedbackCategory.featureSuggestion,
      submissionDate: DateTime.utc(2026, 12, 17, 8, 30),
      rating: 5,
      status: DemoFeedbackStatus.planned,
    ),
    DemoFeedback(
      id: 'FDB-1002',
      title: 'Habit streak did not update',
      message: 'Demo bug report describing a delayed local streak refresh.',
      submittingUser: 'Bilal Ahmed (USR-1004)',
      category: DemoFeedbackCategory.bugReport,
      submissionDate: DateTime.utc(2026, 12, 16, 18, 10),
      rating: 2,
      status: DemoFeedbackStatus.reviewed,
    ),
    DemoFeedback(
      id: 'FDB-1003',
      title: 'Calendar navigation feels clear',
      message: 'A positive fictional app-experience comment about calendar navigation.',
      submittingUser: 'Sana Malik (USR-1003)',
      category: DemoFeedbackCategory.appExperience,
      submissionDate: DateTime.utc(2026, 12, 15, 10, 20),
      rating: 4,
      status: DemoFeedbackStatus.newFeedback,
    ),
    DemoFeedback(
      id: 'FDB-1004',
      title: 'Add shared challenge filters',
      message: 'A recurring fictional suggestion to filter challenges by category and duration.',
      submittingUser: 'Hassan Raza (USR-1002)',
      category: DemoFeedbackCategory.featureSuggestion,
      submissionDate: DateTime.utc(2026, 12, 13, 13, 5),
      rating: 4,
      status: DemoFeedbackStatus.implemented,
    ),
  ];

  void _requireManage(AdminUser actor) {
    if (!DemoReportActions.canManage(actor)) {
      throw StateError('This demo account cannot manage feedback.');
    }
  }

  @override
  Future<List<DemoFeedback>> load() async => List.unmodifiable(_items);

  @override
  Future<DemoFeedback?> get(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<DemoFeedback>> search({
    required String query,
    DemoFeedbackCategory? category,
    DemoFeedbackStatus? status,
    required DemoFeedbackSort sort,
  }) async {
    var result = List<DemoFeedback>.of(_items);
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.id.toLowerCase().contains(needle) ||
                item.title.toLowerCase().contains(needle) ||
                item.message.toLowerCase().contains(needle) ||
                item.submittingUser.toLowerCase().contains(needle),
          )
          .toList();
    }
    if (category != null) {
      result = result.where((item) => item.category == category).toList();
    }
    if (status != null) {
      result = result.where((item) => item.status == status).toList();
    }
    result.sort(switch (sort) {
      DemoFeedbackSort.newest => (a, b) => b.submissionDate.compareTo(
        a.submissionDate,
      ),
      DemoFeedbackSort.rating => (a, b) => (b.rating ?? 0).compareTo(
        a.rating ?? 0,
      ),
      DemoFeedbackSort.status => (a, b) => a.status.index.compareTo(
        b.status.index,
      ),
    });
    return List.unmodifiable(result);
  }

  @override
  Future<DemoFeedback> updateStatus({
    required String id,
    required DemoFeedbackStatus status,
    required AdminUser actor,
  }) async {
    _requireManage(actor);
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw ArgumentError('Demo feedback not found.');
    _items[index] = _items[index].copyWith(status: status);
    return _items[index];
  }

  @override
  Future<DemoFeedback> addNote({
    required String id,
    required String note,
    required AdminUser actor,
  }) async {
    _requireManage(actor);
    if (note.trim().isEmpty) throw ArgumentError('Internal note is required.');
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw ArgumentError('Demo feedback not found.');
    final item = _items[index];
    _items[index] = item.copyWith(
      internalNotes: [...item.internalNotes, note.trim()],
    );
    return _items[index];
  }
}
