import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/account_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/pairing/enter_code_screen.dart';
import '../features/pairing/invite_screen.dart';
import '../features/pairing/pair_screen.dart';
import '../features/pairing/pairs_screen.dart';
import '../features/profile/profile_screen.dart';
import '../services/auth_service.dart';
import '../services/user_repository.dart';

const _splash = '/splash';
const _signIn = '/sign-in';
const _setup = '/profile/setup';
const _resetPassword = '/reset-password';
const _gates = {_splash, _signIn, _setup, _resetPassword};

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(currentUserIdProvider, (_, _) => refresh.value++);
  ref.listen(passwordRecoveryProvider, (_, _) => refresh.value++);
  ref.listen(profileProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      // Remember where the user was headed (e.g. a refreshed /pairs/abc) so we
      // can send them back after the gates.
      var from = _gates.contains(loc) ? state.uri.queryParameters['from'] : state.uri.toString();
      if (from != null && (!from.startsWith('/') || from.startsWith('//'))) from = null;
      String? gate(String target) {
        if (loc == target) return null;
        return Uri(path: target, queryParameters: from == null ? null : {'from': from}).toString();
      }

      if (!ref.read(authStateProvider).hasValue) return gate(_splash);
      final uid = ref.read(currentUserIdProvider);
      if (uid == null) return gate(_signIn);
      if (ref.read(passwordRecoveryProvider)) return gate(_resetPassword);

      final profile = ref.read(profileProvider);
      if (profile.value?.id != uid && profile.isLoading) return gate(_splash);
      if (profile.value == null) return gate(_setup);

      if (_gates.contains(loc)) return from ?? '/';
      return null;
    },
    routes: [
      GoRoute(path: _splash, builder: (_, _) => const _SplashScreen()),
      GoRoute(path: _signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: _setup, builder: (_, _) => const ProfileScreen(isSetup: true)),
      GoRoute(path: _resetPassword, builder: (_, _) => const ResetPasswordScreen()),
      GoRoute(
        path: '/',
        builder: (_, _) => const PairsScreen(),
        routes: [
          GoRoute(path: 'invite', builder: (_, _) => const InviteScreen()),
          GoRoute(path: 'join', builder: (_, _) => const EnterCodeScreen()),
          GoRoute(
            path: 'pairs/:pairId',
            builder: (_, state) => PairScreen(pairId: state.pathParameters['pairId']!),
          ),
          GoRoute(
            path: 'account',
            builder: (_, _) => const AccountScreen(),
            routes: [GoRoute(path: 'profile', builder: (_, _) => const ProfileScreen(isSetup: false))],
          ),
        ],
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}
