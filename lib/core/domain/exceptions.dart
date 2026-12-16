// Typed failures exposed by repository operations.

/// Base class for expected data-layer failures.
sealed class RepositoryException implements Exception {
  /// Creates a repository failure with a readable message.
  const RepositoryException(this.message);

  /// Failure description.
  final String message;
  @override
  String toString() => '$runtimeType: $message';
}

/// Raised when a requested entity does not exist.
final class NotFoundException extends RepositoryException {
  /// Creates a not-found failure.
  const NotFoundException(super.message);
}

/// Raised when entity input violates domain constraints.
final class ValidationException extends RepositoryException {
  /// Creates a validation failure.
  const ValidationException(super.message);
}
