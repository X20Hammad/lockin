// Firestore synchronization boundary for authenticated Lockin users.

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/profile/domain/lockin_profile.dart';
import 'firebase_status.dart';
import '../database/app_database.dart';
import '../domain/calendar_date.dart';
import '../domain/commitment.dart';
import '../domain/completion.dart';
import '../domain/enums.dart';
import '../domain/recurrence.dart';
import '../providers/database_providers.dart';
import '../providers/shared_preferences_provider.dart';

enum CloudSyncStatusKind { localGuest, offline, idle, syncing, synced, error }

final class CloudSyncStatus {
  const CloudSyncStatus(this.kind, this.message);

  final CloudSyncStatusKind kind;
  final String message;

  static const guest = CloudSyncStatus(
    CloudSyncStatusKind.localGuest,
    'Guest data stays local.',
  );
  static const offline = CloudSyncStatus(
    CloudSyncStatusKind.offline,
    'Offline. Local changes remain on this device.',
  );
  static const idle = CloudSyncStatus(
    CloudSyncStatusKind.idle,
    'Cloud sync is ready.',
  );
  static const syncing = CloudSyncStatus(
    CloudSyncStatusKind.syncing,
    'Syncing local changes with Firestore.',
  );
}

final cloudSyncStatusProvider =
    NotifierProvider<CloudSyncStatusController, CloudSyncStatus>(
      CloudSyncStatusController.new,
    );

final class CloudSyncStatusController extends Notifier<CloudSyncStatus> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<User?>? _authSubscription;

  @override
  CloudSyncStatus build() {
    final firebase = ref.watch(firebaseStatusProvider);
    final auth = ref.watch(authControllerProvider);
    if (!firebase.isConnected || !auth.isAuthenticated) {
      return CloudSyncStatus.guest;
    }
    final service = ref.watch(cloudSyncServiceProvider);
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) {
      if (user == null) {
        state = CloudSyncStatus.guest;
      }
    });
    _connectivitySubscription ??= service.connectivityStream.listen((results) {
      final offline =
          results.isEmpty ||
          results.every((result) => result == ConnectivityResult.none);
      if (offline) {
        state = CloudSyncStatus.offline;
      } else {
        unawaited(syncNow());
      }
    });
    unawaited(syncNow());
    ref.onDispose(() {
      _connectivitySubscription?.cancel();
      _connectivitySubscription = null;
      _authSubscription?.cancel();
      _authSubscription = null;
    });
    return CloudSyncStatus.syncing;
  }

  Future<void> syncNow() async {
    final firebase = ref.read(firebaseStatusProvider);
    final auth = ref.read(authControllerProvider);
    if (!firebase.isConnected || !auth.isAuthenticated) {
      state = CloudSyncStatus.guest;
      return;
    }
    state = CloudSyncStatus.syncing;
    try {
      await ref
          .read(cloudSyncServiceProvider)
          .syncAuthenticatedUser(uid: auth.user!.id);
      state = const CloudSyncStatus(
        CloudSyncStatusKind.synced,
        'Local and Firestore records are synchronized.',
      );
    } catch (_) {
      state = const CloudSyncStatus(
        CloudSyncStatusKind.error,
        'Cloud sync is temporarily unavailable. Local data is preserved.',
      );
    }
  }
}

final cloudSyncServiceProvider = Provider<CloudSyncService>((ref) {
  return CloudSyncService(
    database: ref.watch(appDatabaseProvider),
    preferences: ref.watch(sharedPreferencesProvider),
  );
});

final class CloudSyncService {
  CloudSyncService({required this.database, required this.preferences});

  // Resolved lazily so startup never requires an initialized Firebase app.
  late final FirebaseFirestore firestore = FirebaseFirestore.instance;
  late final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  final AppDatabase database;
  final SharedPreferences preferences;

  Stream<List<ConnectivityResult>> get connectivityStream =>
      Connectivity().onConnectivityChanged;

  static bool remoteShouldReplace({
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
  }) => remoteUpdatedAt.isAfter(localUpdatedAt);

  Future<void> syncAuthenticatedUser({required String uid}) async {
    await _syncProfile(uid);
    await _pullCommitments(uid);
    await _pushCommitments(uid);
    await _pullCompletions(uid);
    await _pushCompletions(uid);
    await analytics.logEvent(
      name: 'lockin_cloud_sync',
      parameters: const {'result': 'success'},
    );
  }

  Future<void> syncProfileOnly({
    required String uid,
    required LockinProfile profile,
  }) async {
    final email = FirebaseAuth.instance.currentUser?.email;
    final reference = firestore.collection('users').doc(uid);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final data = snapshot.data() ?? const <String, dynamic>{};
      transaction.set(reference, {
        'email': email ?? '',
        if (!data.containsKey('createdAt'))
          'createdAt': FieldValue.serverTimestamp(),
        'profile': {
          'displayName': profile.displayName.trim(),
          'username': profile.username.trim(),
          'bio': profile.bio.trim(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> _syncProfile(String uid) async {
    final profile = LockinProfile(
      displayName: preferences.getString('lockin_profile_display_name') ?? '',
      username: preferences.getString('lockin_profile_username') ?? '',
      bio: preferences.getString('lockin_profile_bio') ?? '',
    );
    await syncProfileOnly(uid: uid, profile: profile);
  }

  Future<void> _pushCommitments(String uid) async {
    final rows = await database.select(database.commitments).get();
    final batch = firestore.batch();
    for (final row in rows) {
      final map = _commitmentToMap(row);
      batch.set(
        firestore
            .collection('users')
            .doc(uid)
            .collection('commitments')
            .doc(row.id),
        map,
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> _pullCommitments(String uid) async {
    final remote = await firestore
        .collection('users')
        .doc(uid)
        .collection('commitments')
        .get();
    for (final document in remote.docs) {
      final remoteCommitment = _commitmentFromMap(document.id, document.data());
      if (remoteCommitment == null) continue;
      final local = await (database.select(
        database.commitments,
      )..where((row) => row.id.equals(document.id))).getSingleOrNull();
      if (local != null &&
          !remoteShouldReplace(
            localUpdatedAt: local.updatedAt,
            remoteUpdatedAt: remoteCommitment.updatedAt,
          )) {
        continue;
      }
      await database
          .into(database.commitments)
          .insertOnConflictUpdate(
            CommitmentsCompanion.insert(
              id: remoteCommitment.id,
              type: remoteCommitment.type,
              title: remoteCommitment.title,
              notes: Value(remoteCommitment.notes),
              categoryId: Value(remoteCommitment.categoryId),
              parentId: Value(remoteCommitment.parentId),
              priority: Value(remoteCommitment.priority),
              status: Value(remoteCommitment.status),
              dueDate: Value(remoteCommitment.dueDate?.format()),
              plannedStartMinutes: Value(remoteCommitment.plannedStartMinutes),
              plannedDurationMinutes: Value(
                remoteCommitment.plannedDurationMinutes,
              ),
              startDate: remoteCommitment.startDate.format(),
              endDate: Value(remoteCommitment.endDate?.format()),
              recurrenceType: Value(remoteCommitment.recurrence.type),
              recurrenceDaysMask: Value(remoteCommitment.recurrence.daysMask),
              recurrenceTimesPerWeek: Value(
                remoteCommitment.recurrence.timesPerWeek,
              ),
              recurrenceIntervalDays: Value(
                remoteCommitment.recurrence.intervalDays,
              ),
              targetCount: Value(remoteCommitment.targetCount),
              createdAt: remoteCommitment.createdAt,
              updatedAt: remoteCommitment.updatedAt,
            ),
          );
    }
  }

  Future<void> _pushCompletions(String uid) async {
    final rows = await database.select(database.completions).get();
    final batch = firestore.batch();
    for (final row in rows) {
      batch.set(
        firestore
            .collection('users')
            .doc(uid)
            .collection('completions')
            .doc(row.id),
        {
          'commitmentId': row.commitmentId,
          'date': row.date,
          'status': row.status.name,
          'count': row.count,
          'note': row.note,
          'completedAt': row.completedAt.toUtc(),
        },
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> _pullCompletions(String uid) async {
    final remote = await firestore
        .collection('users')
        .doc(uid)
        .collection('completions')
        .get();
    for (final document in remote.docs) {
      final data = document.data();
      final commitmentId = data['commitmentId'];
      final dateValue = data['date'];
      final completedAtValue = data['completedAt'];
      if (commitmentId is! String ||
          dateValue is! String ||
          completedAtValue is! Timestamp) {
        continue;
      }
      final statusName = data['status'];
      CompletionStatus status = CompletionStatus.done;
      for (final value in CompletionStatus.values) {
        if (value.name == statusName) {
          status = value;
          break;
        }
      }
      final count = data['count'];
      try {
        final completion = Completion(
          id: document.id,
          commitmentId: commitmentId,
          date: CalendarDate.parse(dateValue),
          status: status,
          count: count is int && count > 0 ? count : 1,
          note: data['note'] is String ? data['note'] as String : null,
          completedAt: completedAtValue.toDate().toUtc(),
        );
        await database
            .into(database.completions)
            .insertOnConflictUpdate(
              CompletionsCompanion.insert(
                id: completion.id,
                commitmentId: completion.commitmentId,
                date: completion.date.format(),
                status: Value(completion.status),
                count: Value(completion.count),
                note: Value(completion.note),
                completedAt: completion.completedAt,
              ),
            );
      } on FormatException {
        continue;
      }
    }
  }

  Map<String, Object?> _commitmentToMap(CommitmentRow row) => {
    'type': row.type.name,
    'title': row.title,
    'notes': row.notes,
    'categoryId': row.categoryId,
    'parentId': row.parentId,
    'priority': row.priority.name,
    'status': row.status.name,
    'dueDate': row.dueDate,
    'plannedStartMinutes': row.plannedStartMinutes,
    'plannedDurationMinutes': row.plannedDurationMinutes,
    'startDate': row.startDate,
    'endDate': row.endDate,
    'recurrenceType': row.recurrenceType.name,
    'recurrenceDaysMask': row.recurrenceDaysMask,
    'recurrenceTimesPerWeek': row.recurrenceTimesPerWeek,
    'recurrenceIntervalDays': row.recurrenceIntervalDays,
    'targetCount': row.targetCount,
    'createdAt': row.createdAt.toUtc(),
    'updatedAt': row.updatedAt.toUtc(),
  };

  Commitment? _commitmentFromMap(String id, Map<String, dynamic> data) {
    try {
      CommitmentType? type;
      for (final value in CommitmentType.values) {
        if (value.name == data['type']) {
          type = value;
          break;
        }
      }
      if (type == null) return null;
      final title = data['title'];
      if (title is! String || title.trim().isEmpty) return null;
      Priority priority = Priority.none;
      for (final value in Priority.values) {
        if (value.name == data['priority']) {
          priority = value;
          break;
        }
      }
      CommitmentStatus status = CommitmentStatus.active;
      for (final value in CommitmentStatus.values) {
        if (value.name == data['status']) {
          status = value;
          break;
        }
      }
      RecurrenceType recurrenceType = RecurrenceType.none;
      for (final value in RecurrenceType.values) {
        if (value.name == data['recurrenceType']) {
          recurrenceType = value;
          break;
        }
      }
      final recurrence = switch (recurrenceType) {
        RecurrenceType.none => Recurrence.none(),
        RecurrenceType.daily => Recurrence.daily(),
        RecurrenceType.weekdays => Recurrence.onWeekdays(
          Recurrence.weekdaysFromMask(
            data['recurrenceDaysMask'] is int
                ? data['recurrenceDaysMask'] as int
                : 0,
          ),
        ),
        RecurrenceType.timesPerWeek => Recurrence.timesPerWeek(
          data['recurrenceTimesPerWeek'] is int &&
                  (data['recurrenceTimesPerWeek'] as int) >= 1
              ? data['recurrenceTimesPerWeek'] as int
              : 1,
        ),
        RecurrenceType.everyNDays => Recurrence.everyNDays(
          data['recurrenceIntervalDays'] is int &&
                  (data['recurrenceIntervalDays'] as int) >= 2
              ? data['recurrenceIntervalDays'] as int
              : 2,
        ),
      };
      final createdAtValue = data['createdAt'];
      final updatedAtValue = data['updatedAt'];
      final createdAt = createdAtValue is Timestamp
          ? createdAtValue.toDate().toUtc()
          : DateTime.utc(1970);
      final updatedAt = updatedAtValue is Timestamp
          ? updatedAtValue.toDate().toUtc()
          : createdAt;
      final startDate = data['startDate'];
      return Commitment(
        id: id,
        type: type,
        title: title,
        notes: data['notes'] is String ? data['notes'] as String : null,
        categoryId: data['categoryId'] is String
            ? data['categoryId'] as String
            : null,
        parentId: data['parentId'] is String
            ? data['parentId'] as String
            : null,
        priority: priority,
        status: status,
        dueDate: data['dueDate'] is String
            ? CalendarDate.parse(data['dueDate'] as String)
            : null,
        plannedStartMinutes: data['plannedStartMinutes'] is int
            ? data['plannedStartMinutes'] as int
            : null,
        plannedDurationMinutes: data['plannedDurationMinutes'] is int
            ? data['plannedDurationMinutes'] as int
            : null,
        startDate: startDate is String
            ? CalendarDate.parse(startDate)
            : CalendarDate(1970, 1, 1),
        endDate: data['endDate'] is String
            ? CalendarDate.parse(data['endDate'] as String)
            : null,
        recurrence: recurrence,
        targetCount:
            data['targetCount'] is int && (data['targetCount'] as int) >= 1
            ? data['targetCount'] as int
            : 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } on FormatException {
      return null;
    }
  }
}
