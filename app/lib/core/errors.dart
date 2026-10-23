import 'package:supabase_flutter/supabase_flutter.dart';

// SQLSTATEs our database functions raise with user-facing messages.
const _userFacingCodes = {'P0001', 'P0002', '22023', '28000'};

/// A message that is safe and useful to show the user.
String friendlyError(Object error) {
  if (error is PostgrestException) {
    if (_userFacingCodes.contains(error.code)) return error.message;
    if (error.code == '42501') return 'You don\'t have access to that.';
    return 'Something went wrong. Please try again.';
  }
  if (error is AuthException) {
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
  return 'Something went wrong. Please try again.';
}

/// delete_account refuses sessions without a recent sign-in.
bool isReauthRequired(Object error) => error is PostgrestException && error.hint == 'reauth_required';
