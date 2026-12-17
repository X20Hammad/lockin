// Focused tests for Firestore conflict and status behavior.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/firebase/cloud_sync_service.dart';

void main() {
  test('remote record replaces only when newer', () {
    final local = DateTime.utc(2026, 12, 17, 10);
    expect(
      CloudSyncService.remoteShouldReplace(
        localUpdatedAt: local,
        remoteUpdatedAt: DateTime.utc(2026, 12, 17, 11),
      ),
      isTrue,
    );
    expect(
      CloudSyncService.remoteShouldReplace(
        localUpdatedAt: local,
        remoteUpdatedAt: DateTime.utc(2026, 12, 17, 9),
      ),
      isFalse,
    );
  });

  test('equal timestamps do not create a remote-wins conflict', () {
    final timestamp = DateTime.utc(2026, 12, 17, 10);
    expect(
      CloudSyncService.remoteShouldReplace(
        localUpdatedAt: timestamp,
        remoteUpdatedAt: timestamp,
      ),
      isFalse,
    );
  });

  test('guest and offline states preserve local-only meaning', () {
    expect(CloudSyncStatus.guest.kind, CloudSyncStatusKind.localGuest);
    expect(CloudSyncStatus.offline.kind, CloudSyncStatusKind.offline);
  });
}
