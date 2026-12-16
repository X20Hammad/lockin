// Riverpod provider for the application Clock abstraction.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/clock.dart';

/// Supplies the system clock; tests may override it with a fake clock.
final clockProvider = Provider<Clock>((ref) => const SystemClock());
