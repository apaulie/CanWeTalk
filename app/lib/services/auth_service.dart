import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final authServiceProvider = Provider<AuthService>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return AuthService(supabase.auth);
});

/// Every auth event, starting with the restored session (initialSession).
final authStateProvider = StreamProvider<AuthState>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return supabase.auth.onAuthStateChange;
});

/// Signed-in user's id, or null. Selected so token refreshes don't rebuild
/// everything that depends on it.
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(
    authStateProvider.select(
      (authState) => authState.value?.session?.user.id,
    ),
  );
});

/// The signed-in user's id. Only use below the auth gate in the router.
final currentUidProvider = Provider<String>(
  (ref) => ref.watch(currentUserIdProvider)!,
);

/// True after the user opened a password-reset link, until they set a new
/// password (or sign out).
final passwordRecoveryProvider = NotifierProvider<PasswordRecovery, bool>(
  PasswordRecovery.new,
);

class PasswordRecovery extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(authStateProvider, (_, next) {
      switch (next.value?.event) {
        case AuthChangeEvent.passwordRecovery:
          state = true;
        case AuthChangeEvent.signedOut:
          state = false;
        default:
        // Other auth events leave recovery mode as it is.
      }
    });

    return false;
  }

  void done() => state = false;
}

class AuthService {
  final GoTrueClient _auth;

  AuthService(this._auth);

  // OAuth and email links return to wherever the app is being served from.
  String get _redirectTo => Uri.base.origin;

  User? get currentUser => _auth.currentUser;

  /// 'email', 'google' or 'apple'.
  String? get provider {
    return _auth.currentUser?.appMetadata['provider'] as String?;
  }

  Future<void> signInWithEmail(String email, String password) {
    return _auth.signInWithPassword(email: email.trim(), password: password);
  }

  /// Returns true if the user must confirm their email before signing in.
  Future<bool> registerWithEmail(String email, String password) async {
    final signUpResponse = await _auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: _redirectTo,
    );

    return signUpResponse.session == null;
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.resetPasswordForEmail(email.trim(), redirectTo: _redirectTo);
  }

  Future<void> updatePassword(String password) {
    return _auth.updateUser(UserAttributes(password: password));
  }

  // On the web these navigate away to the provider and back.
  Future<void> signInWithGoogle() {
    return _auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _redirectTo,
    );
  }

  Future<void> signInWithApple() {
    return _auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: _redirectTo,
    );
  }

  /// Re-checks the password and refreshes the session's sign-in time, which
  /// delete_account requires to be recent.
  Future<void> confirmPassword(String password) {
    final email = _auth.currentUser!.email!;
    return _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();
}
