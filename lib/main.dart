// Entry point initializing core bindings, services, and running the root app.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/firebase/firebase_status.dart';
import 'core/providers/shared_preferences_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-load SharedPreferences before the initial frame to prevent theme flashing
  final sharedPreferences = await SharedPreferences.getInstance();
  final firebaseStatus = await MobileFirebaseBootstrap.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        firebaseStatusProvider.overrideWithValue(firebaseStatus),
      ],
      child: const LockinApp(),
    ),
  );
}
