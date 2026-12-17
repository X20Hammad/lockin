// Shared validation rules for authentication forms.

abstract final class AuthValidation {
  /// Returns an email validation message, or null when valid.
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!pattern.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  /// Returns a password validation message, or null when valid.
  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Enter your password.';
    if (password.length < 8) return 'Use at least 8 characters.';
    return null;
  }

  /// Validates a confirmation password against the original password.
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirm your password.';
    if (value != password) return 'Passwords do not match.';
    return null;
  }
}
