import 'package:supabase_flutter/supabase_flutter.dart';

// SQLSTATEs our database functions raise with user-facing messages.
const _userFacingCodes = {'P0001', 'P0002', '22023', '28000'};

// SQLSTATE for "insufficient privilege", e.g. a row-level security refusal.
const _permissionDeniedCode = '42501';

const _genericErrorMessage = 'Something went wrong. Please try again.';

/// A message that is safe and useful to show the user.
String friendlyError(Object error) {
  if (error is PostgrestException) {
    return _databaseErrorMessage(error);
  }

  if (error is AuthException) {
    return _authErrorMessage(error);
  }

  return _genericErrorMessage;
}

/// delete_account refuses sessions without a recent sign-in.
bool isReauthRequired(Object error) {
  return error is PostgrestException && error.hint == 'reauth_required';
}

String _databaseErrorMessage(PostgrestException error) {
  if (_userFacingCodes.contains(error.code)) return error.message;

  if (error.code == _permissionDeniedCode) {
    return 'You don\'t have access to that.';
  }

  return _genericErrorMessage;
}

String _authErrorMessage(AuthException error) {
  switch (error.code) {
    case 'invalid_credentials':
      return 'That email and password don\'t match.';
    case 'user_already_exists':
    case 'email_exists':
      return 'An account with that email already exists. Try signing in.';
    case 'email_not_confirmed':
      return 'Confirm your email first. Check your inbox for the link.';
    case 'weak_password':
      return error.message;
    case 'same_password':
      return 'Choose a password you haven\'t used here before.';
    case 'over_request_rate_limit':
    case 'over_email_send_rate_limit':
      return 'Too many attempts. Wait a moment and try again.';
    default:
      return error.message;
  }
}
