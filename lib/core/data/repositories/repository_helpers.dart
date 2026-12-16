// Shared repository validation and SQLite error translation helpers.

import '../../domain/exceptions.dart';

/// Validates user-entered category or commitment text.
void validateText(String value, String field, int maxLength) {
  if (value.trim().isEmpty || value.length > maxLength) {
    throw ValidationException('$field must contain 1 to $maxLength characters');
  }
}

/// Runs a write and converts SQLite constraint failures to domain errors.
Future<T> translateWrite<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on Exception catch (error) {
    final message = error.toString();
    if (message.contains('UNIQUE constraint failed') ||
        message.contains('CHECK constraint failed') ||
        message.contains('FOREIGN KEY constraint failed')) {
      throw ValidationException(message);
    }
    rethrow;
  }
}
