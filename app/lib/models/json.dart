/// Parses a timestamp from a database row into local time, or null.
DateTime? parseDate(Object? value) {
  if (value is! String) return null;
  return DateTime.parse(value).toLocal();
}

/// Postgres `time` comes back as "HH:mm:ss"; the app works in "HH:mm".
String? parseTime(Object? value) {
  if (value is! String || value.length < 5) return null;
  return value.substring(0, 5);
}

/// The enum value whose name matches [name], or [fallback] if none does.
T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  final matches = values.where((candidate) => candidate.name == name);
  return matches.firstOrNull ?? fallback;
}
