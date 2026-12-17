// Tests for Admin Firebase initialization status models.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/core/firebase/firebase_status.dart';

void main() {
  test('configuration-required status remains non-connected', () {
    const status = FirebaseStatus.configurationRequired();
    expect(status.status, FirebaseInitializationStatus.configurationRequired);
    expect(status.isConnected, isFalse);
  });

  test('connected status is explicit', () {
    const status = FirebaseStatus.connected();
    expect(status.isConnected, isTrue);
  });

  test('failure status does not claim connectivity', () {
    const status = FirebaseStatus.failed('Initialization failed.');
    expect(status.status, FirebaseInitializationStatus.failed);
    expect(status.isConnected, isFalse);
  });
}
