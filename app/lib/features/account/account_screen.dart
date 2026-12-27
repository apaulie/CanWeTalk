import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../services/auth_service.dart';
import '../../services/pairing_service.dart';
import '../../services/user_repository.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  Future<void> _deleteAccount() async {
    final confirmed = await confirm(
      context,
      title: 'Delete your account?',
      message:
          'You will leave every pair and your profile will be deleted. '
          'Partners keep a read-only copy of what you already sent them. '
          'This can\'t be undone.',
      confirmLabel: 'Continue',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final authService = ref.read(authServiceProvider);

    // Stays null for Google and Apple accounts, which have no password to
    // re-enter.
    String? password;
    if (authService.provider == 'email') {
      password = await _askForPassword();
      if (password == null) return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      if (password != null) {
        await authService.confirmPassword(password);
      }

      await ref.read(pairingServiceProvider).deleteAccount();
      await authService.signOut();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = _deleteErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _deleteErrorMessage(Object error) {
    if (isReauthRequired(error)) {
      return 'For your security, sign out and sign back in, '
          'then delete your account.';
    }

    return friendlyError(error);
  }

  /// Returns the typed password, or null if the user cancelled.
  Future<String?> _askForPassword() {
    final passwordController = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm your password'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Password'),
          onSubmitted: (typedPassword) {
            Navigator.pop(dialogContext, typedPassword);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, passwordController.text);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('Delete account'),
          ),
        ],
      ),
    ).whenComplete(passwordController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final currentUser = ref.watch(authServiceProvider).currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: PageBody(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(profile?.displayName ?? ''),
            subtitle: Text(currentUser?.email ?? ''),
            trailing: TextButton(
              onPressed: () => context.go('/account/profile'),
              child: const Text('Edit'),
            ),
          ),
          if (profile != null) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.public),
              title: const Text('Timezone'),
              subtitle: Text(profile.timezone.replaceAll('_', ' ')),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mail_outline),
              title: const Text('Mailbox digest'),
              subtitle: Text(profile.digestTime),
            ),
          ],
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: _isBusy
                ? null
                : () => ref.read(authServiceProvider).signOut(),
            child: const Text('Sign out'),
          ),
          const SizedBox(height: 48),
          ErrorText(_errorMessage),
          TextButton(
            onPressed: _isBusy ? null : _deleteAccount,
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: BusyLabel(busy: _isBusy, label: 'Delete account'),
          ),
        ],
      ),
    );
  }
}
