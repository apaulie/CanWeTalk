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

const _splashPath = '/splash';
const _signInPath = '/sign-in';
const _profileSetupPath = '/profile/setup';
const _resetPasswordPath = '/reset-password';

/// Pages the user is sent to before they can use the app.
const _gatePaths = {
  _splashPath,
  _signInPath,
  _profileSetupPath,
  _resetPasswordPath,
};

final routerProvider = Provider<GoRouter>((ref) {
  final refreshTrigger = ValueNotifier(0);
  ref.listen(currentUserIdProvider, (_, _) => refreshTrigger.value++);
  ref.listen(passwordRecoveryProvider, (_, _) => refreshTrigger.value++);
  ref.listen(profileProvider, (_, _) => refreshTrigger.value++);
  ref.onDispose(refreshTrigger.dispose);

  return GoRouter(
    refreshListenable: refreshTrigger,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final returnPath = _returnPathFor(state);

      String? goToGate(String gatePath) {
        if (location == gatePath) return null;

        final queryParameters = returnPath == null
            ? null
            : {'from': returnPath};
        return Uri(path: gatePath, queryParameters: queryParameters)
            .toString();
      }

      final authState = ref.read(authStateProvider);
      if (!authState.hasValue) return goToGate(_splashPath);

      final currentUserId = ref.read(currentUserIdProvider);
      if (currentUserId == null) return goToGate(_signInPath);

      final isRecoveringPassword = ref.read(passwordRecoveryProvider);
      if (isRecoveringPassword) return goToGate(_resetPasswordPath);

      final profile = ref.read(profileProvider);
      final isLoadingOwnProfile =
          profile.value?.id != currentUserId && profile.isLoading;
      if (isLoadingOwnProfile) return goToGate(_splashPath);
      if (profile.value == null) return goToGate(_profileSetupPath);

      // Every gate is passed: leave the gate page for where they were headed.
      if (_gatePaths.contains(location)) return returnPath ?? '/';
      return null;
    },
    routes: [
      GoRoute(
        path: _splashPath,
        builder: (_, _) => const _SplashScreen(),
      ),
      GoRoute(
        path: _signInPath,
        builder: (_, _) => const SignInScreen(),
      ),
      GoRoute(
        path: _profileSetupPath,
        builder: (_, _) => const ProfileScreen(isSetup: true),
      ),
      GoRoute(
        path: _resetPasswordPath,
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (_, _) => const PairsScreen(),
        routes: [
          GoRoute(
            path: 'invite',
            builder: (_, _) => const InviteScreen(),
          ),
          GoRoute(
            path: 'join',
            builder: (_, _) => const EnterCodeScreen(),
          ),
          GoRoute(
            path: 'pairs/:pairId',
            builder: (_, state) {
              final pairId = state.pathParameters['pairId']!;
              return PairScreen(pairId: pairId);
            },
          ),
          GoRoute(
            path: 'account',
            builder: (_, _) => const AccountScreen(),
            routes: [
              GoRoute(
                path: 'profile',
                builder: (_, _) => const ProfileScreen(isSetup: false),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Where the user was headed (e.g. a refreshed /pairs/abc), so they can be
/// sent back there after the gates. Null when there is no safe place to
/// return to.
String? _returnPathFor(GoRouterState state) {
  final isOnGatePage = _gatePaths.contains(state.matchedLocation);
  final requestedPath = isOnGatePage
      ? state.uri.queryParameters['from']
      : state.uri.toString();

  if (requestedPath == null) return null;

  // Only paths inside this app: "//other-site" would leave it.
  final isAppPath =
      requestedPath.startsWith('/') && !requestedPath.startsWith('//');
  if (!isAppPath) return null;

  return requestedPath;
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
