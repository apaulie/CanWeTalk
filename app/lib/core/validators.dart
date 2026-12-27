// Mirrors the CHECK constraints in supabase/migrations.
const maxDisplayNameLength = 50;

const _minimumPasswordLength = 8;

// 24-hour "HH:mm", from 00:00 to 23:59.
final _hoursAndMinutesPattern = RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$');

String? validateDisplayName(String? value) {
  final displayName = value?.trim() ?? '';

  if (displayName.isEmpty) {
    return 'Enter a name your partners will see.';
  }

  if (displayName.length > maxDisplayNameLength) {
    return 'Keep it under $maxDisplayNameLength characters.';
  }

  return null;
}

bool isValidDigestTime(String value) {
  return _hoursAndMinutesPattern.hasMatch(value);
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  final looksLikeEmail = email.isNotEmpty && email.contains('@');

  if (!looksLikeEmail) return 'Enter a valid email.';
  return null;
}

String? validatePassword(String? value) {
  final isTooShort = value == null || value.length < _minimumPasswordLength;

  if (isTooShort) return 'Use at least $_minimumPasswordLength characters.';
  return null;
}
