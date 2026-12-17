// Firebase initialization status shared by the mobile application.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../firebase_options.dart';

enum FirebaseInitializationStatus { connected, configurationRequired, failed }

@immutable
final class FirebaseStatus {
  const FirebaseStatus({required this.status, required this.message});

  const FirebaseStatus.configurationRequired()
    : status = FirebaseInitializationStatus.configurationRequired,
      message =
          'Firebase configuration is required. The app remains available in local mode.';

  const FirebaseStatus.connected()
    : status = FirebaseInitializationStatus.connected,
      message = 'Firebase initialized successfully.';

  const FirebaseStatus.failed(this.message)
    : status = FirebaseInitializationStatus.failed;

  final FirebaseInitializationStatus status;
  final String message;

  bool get isConnected => status == FirebaseInitializationStatus.connected;
}

final firebaseStatusProvider = Provider<FirebaseStatus>((ref) {
  throw UnimplementedError(
    'firebaseStatusProvider must be overridden in main().',
  );
});

abstract final class MobileFirebaseBootstrap {
  static Future<FirebaseStatus> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        return const FirebaseStatus.connected();
      }
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return const FirebaseStatus.connected();
    } on FirebaseException catch (error) {
      if (error.code == 'no-options' ||
          error.code == 'core/no-app' ||
          error.code == 'core/not-initialized') {
        return const FirebaseStatus.configurationRequired();
      }
      return FirebaseStatus.failed(
        'Firebase initialization failed (${error.code}).',
      );
    } catch (_) {
      return const FirebaseStatus.failed(
        'Firebase initialization failed. The app remains available in local mode.',
      );
    }
  }
}
