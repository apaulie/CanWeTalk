import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(supabaseProvider).auth));

/// Every auth event, starting with the restored session (initialSession).
final authStateProvider = StreamProvider<AuthState>((ref) => ref.watch(supabaseProvider).auth.onAuthStateChange);

/// Signed-in user's id, or null. Selected so token refreshes don't rebuild
/// everything that depends on it.
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider.select((s) => s.value?.session?.user.id)),
);

/// The signed-in user's id. Only use below the auth gate in the router.
final currentUidProvider = Provider<String>((ref) => ref.watch(currentUserIdProvider)!);

/// True after the user opened a password-reset link, until they set a new
/// password (or sign out).
final passwordRecoveryProvider = NotifierProvider<PasswordRecovery, bool>(PasswordRecovery.new);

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
      }
    });
    return false;
  }

  void done() => state = false;
}

class AuthService {
  AuthService(this._auth);

  final GoTrueClient _auth;

  // OAuth and email links return to wherever the app is being served from.
  String get _redirectTo => Uri.base.origin;

  User? get currentUser => _auth.currentUser;

  /// 'email', 'google' or 'apple'.
  String? get provider => _auth.currentUser?.appMetadata['provider'] as String?;

  Future<void> signInWithEmail(String email, String password) =>
      _auth.signInWithPassword(email: email.trim(), password: password);

  /// Returns true if the user must confirm their email before signing in.
  Future<bool> registerWithEmail(String email, String password) async {
    final res = await _auth.signUp(email: email.trim(), password: password, emailRedirectTo: _redirectTo);
    return res.session == null;
  }

  Future<void> sendPasswordReset(String email) => _auth.resetPasswordForEmail(email.trim(), redirectTo: _redirectTo);

  Future<void> updatePassword(String password) => _auth.updateUser(UserAttributes(password: password));

  // On the web these navigate away to the provider and back.
  Future<void> signInWithGoogle() => _auth.signInWithOAuth(OAuthProvider.google, redirectTo: _redirectTo);

  Future<void> signInWithApple() => _auth.signInWithOAuth(OAuthProvider.apple, redirectTo: _redirectTo);

  /// Re-checks the password and refreshes the session's sign-in time, which
  /// delete_account requires to be recent.
  Future<void> confirmPassword(String password) =>
      _auth.signInWithPassword(email: _auth.currentUser!.email!, password: password);

  Future<void> signOut() => _auth.signOut();
}
