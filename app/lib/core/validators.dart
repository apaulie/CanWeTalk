// Mirrors the CHECK constraints in supabase/migrations.
const maxDisplayNameLength = 50;

final _hhmm = RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$');

String? validateDisplayName(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Enter a name your partners will see.';
  if (v.length > maxDisplayNameLength) return 'Keep it under $maxDisplayNameLength characters.';
  return null;
}

bool isValidDigestTime(String value) => _hhmm.hasMatch(value);

String? validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty || !v.contains('@')) return 'Enter a valid email.';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.length < 8) return 'Use at least 8 characters.';
  return null;
}
