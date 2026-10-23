DateTime? parseDate(Object? value) => value is String ? DateTime.parse(value).toLocal() : null;

/// Postgres `time` comes back as "HH:mm:ss"; the app works in "HH:mm".
String? parseTime(Object? value) => value is String && value.length >= 5 ? value.substring(0, 5) : null;

T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.where((v) => v.name == name).firstOrNull ?? fallback;
