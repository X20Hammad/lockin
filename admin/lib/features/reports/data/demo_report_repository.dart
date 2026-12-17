// Deterministic in-memory demo report repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/admin_user.dart';
import '../domain/demo_report.dart';
import '../domain/report_actions.dart';
import '../domain/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => DemoReportRepository(),
);

final class DemoReportRepository implements ReportRepository {
  DemoReportRepository();

  final List<DemoReport> _items = [
    DemoReport(
      id: 'RPT-1001',
      category: DemoReportCategory.inappropriateContent,
      title: 'Unclear task description',
      description: 'Demo report: the submitted description contains inappropriate language.',
      reportingUser: 'Aisha Khan (USR-1001)',
      reportedUser: 'Hassan Raza (USR-1002)',
      relatedReference: 'Content CNT-1002',
      submissionDate: DateTime.utc(2026, 12, 17, 9, 20),
      priority: DemoReportPriority.high,
      status: DemoReportStatus.open,
      history: [
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 17, 9, 20),
          actor: 'Demo system',
          action: 'Report submitted',
        ),
      ],
    ),
    DemoReport(
      id: 'RPT-1002',
      category: DemoReportCategory.challengeIssue,
      title: 'Challenge XP mismatch',
      description: 'Demo participant reports that the challenge duration is inconsistent.',
      reportingUser: 'Bilal Ahmed (USR-1004)',
      reportedUser: null,
      relatedReference: 'Challenge CH-1002',
      submissionDate: DateTime.utc(2026, 12, 16, 14, 10),
      priority: DemoReportPriority.medium,
      status: DemoReportStatus.underReview,
      assignedModerator: 'Mina Zafar (MOD-3001)',
      history: [
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 16, 14, 10),
          actor: 'Demo system',
          action: 'Report submitted',
        ),
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 16, 15, 30),
          actor: 'Mina Zafar',
          action: 'Moved to under review',
        ),
      ],
    ),
    DemoReport(
      id: 'RPT-1003',
      category: DemoReportCategory.technicalProblem,
      title: 'Focus timer does not resume',
      description:
          'Fictional technical report for a timer state recovery issue.',
      reportingUser: 'Sana Malik (USR-1003)',
      reportedUser: null,
      relatedReference: null,
      submissionDate: DateTime.utc(2026, 12, 15, 11, 45),
      priority: DemoReportPriority.critical,
      status: DemoReportStatus.resolved,
      assignedModerator: 'Zara Ali (ADM-2002)',
      internalNotes: const ['Demo note: routed to technical follow-up.'],
      history: [
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 15, 11, 45),
          actor: 'Demo system',
          action: 'Report submitted',
        ),
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 15, 16, 5),
          actor: 'Zara Ali',
          action: 'Marked resolved',
        ),
      ],
    ),
    DemoReport(
      id: 'RPT-1004',
      category: DemoReportCategory.spamOrAbuse,
      title: 'Repeated promotional messages',
      description:
          'Fictional spam report involving repeated challenge invitations.',
      reportingUser: 'Hassan Raza (USR-1002)',
      reportedUser: 'Lockin Demo Admin (ADM-2001)',
      relatedReference: 'Challenge CH-1001',
      submissionDate: DateTime.utc(2026, 12, 14, 8, 0),
      priority: DemoReportPriority.low,
      status: DemoReportStatus.dismissed,
      history: [
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 14, 8, 0),
          actor: 'Demo system',
          action: 'Report submitted',
        ),
        DemoReportHistory(
          timestamp: DateTime.utc(2026, 12, 14, 9, 15),
          actor: 'Demo moderator',
          action: 'Dismissed after review',
        ),
      ],
    ),
  ];

  void _requireManage(AdminUser actor) {
    if (!DemoReportActions.canManage(actor)) {
      throw StateError('This demo account cannot manage reports.');
    }
  }

  void _protectAccount(AdminUser actor, DemoReport item) {
    if (!DemoReportActions.canModifyProtectedAccount(
      actor,
      item.reportedUser,
    )) {
      throw StateError('The signed-in demo administrator is protected.');
    }
  }

  DemoReport _addHistory(DemoReport item, AdminUser actor, String action) =>
      item.copyWith(
        history: [
          ...item.history,
          DemoReportHistory(
            timestamp: DateTime.utc(2026, 12, 17, 12),
            actor: actor.displayName,
            action: action,
          ),
        ],
      );

  @override
  Future<List<DemoReport>> load() async => List.unmodifiable(_items);

  @override
  Future<DemoReport?> get(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<DemoReport>> search({
    required String query,
    DemoReportCategory? category,
    DemoReportPriority? priority,
    DemoReportStatus? status,
    required DemoReportSort sort,
  }) async {
    var result = List<DemoReport>.of(_items);
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.id.toLowerCase().contains(needle) ||
                item.title.toLowerCase().contains(needle) ||
                item.category.name.toLowerCase().contains(needle) ||
                item.reportingUser.toLowerCase().contains(needle) ||
                (item.reportedUser?.toLowerCase().contains(needle) ?? false),
          )
          .toList();
    }
    if (category != null) {
      result = result.where((item) => item.category == category).toList();
    }
    if (priority != null) {
      result = result.where((item) => item.priority == priority).toList();
    }
    if (status != null) {
      result = result.where((item) => item.status == status).toList();
    }
    result.sort(switch (sort) {
      DemoReportSort.newest => (a, b) => b.submissionDate.compareTo(
        a.submissionDate,
      ),
      DemoReportSort.priority => (a, b) => b.priority.index.compareTo(
        a.priority.index,
      ),
      DemoReportSort.status => (a, b) => a.status.index.compareTo(
        b.status.index,
      ),
    });
    return List.unmodifiable(result);
  }

  @override
  Future<DemoReport> assign({
    required String id,
    required String moderator,
    required AdminUser actor,
  }) async {
    _requireManage(actor);
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw ArgumentError('Demo report not found.');
    final item = _items[index];
    _protectAccount(actor, item);
    final updated = _addHistory(
      item.copyWith(assignedModerator: moderator),
      actor,
      'Assigned to $moderator',
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<DemoReport> updatePriority({
    required String id,
    required DemoReportPriority priority,
    required AdminUser actor,
  }) async {
    _requireManage(actor);
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw ArgumentError('Demo report not found.');
    final item = _items[index];
    _protectAccount(actor, item);
    final updated = _addHistory(
      item.copyWith(priority: priority),
      actor,
      'Priority changed to ${priority.name}',
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<DemoReport> updateStatus({
    required String id,
    required DemoReportStatus status,
    required AdminUser actor,
  }) async {
    _requireManage(actor);
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw ArgumentError('Demo report not found.');
    final item = _items[index];
    _protectAccount(actor, item);
    final updated = _addHistory(
      item.copyWith(status: status),
      actor,
      'Status changed to ${status.name}',
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<DemoReport> addNote({
    required String id,
    required String note,
    required AdminUser actor,
  }) async {
    _requireManage(actor);
    if (note.trim().isEmpty) throw ArgumentError('Internal note is required.');
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw ArgumentError('Demo report not found.');
    final item = _items[index];
    _protectAccount(actor, item);
    final updated = _addHistory(
      item.copyWith(internalNotes: [...item.internalNotes, note.trim()]),
      actor,
      'Added an internal note',
    );
    _items[index] = updated;
    return updated;
  }
}
