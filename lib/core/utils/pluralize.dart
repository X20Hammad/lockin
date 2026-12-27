// Small count-aware pluralization helper for user-facing text.

/// Returns [singular] when [count] is 1, otherwise the plural form.
String pluralize(int count, String singular, {String? plural}) {
  if (count == 1) return singular;
  return plural ?? '${singular}s';
}
