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
  bool _busy = false;
  String? _error;

  Future<void> _deleteAccount() async {
    final ok = await confirm(
      context,
      title: 'Delete your account?',
      message:
          'You will leave every pair and your profile will be deleted. Partners keep a '
          'read-only copy of what you already sent them. This can\'t be undone.',
      confirmLabel: 'Continue',
      destructive: true,
    );
    if (!ok || !mounted) return;

    final auth = ref.read(authServiceProvider);
    String? password;
    if (auth.provider == 'email') {
      password = await _askPassword();
      if (password == null) return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (password != null) await auth.confirmPassword(password);
      await ref.read(pairingServiceProvider).deleteAccount();
      await auth.signOut();
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = isReauthRequired(e)
            ? 'For your security, sign out and sign back in, then delete your account.'
            : friendlyError(e),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm your password'),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Password'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete account'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final user = ref.watch(authServiceProvider).currentUser;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: PageBody(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(profile?.displayName ?? ''),
            subtitle: Text(user?.email ?? ''),
            trailing: TextButton(onPressed: () => context.go('/account/profile'), child: const Text('Edit')),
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
            onPressed: _busy ? null : () => ref.read(authServiceProvider).signOut(),
            child: const Text('Sign out'),
          ),
          const SizedBox(height: 48),
          ErrorText(_error),
          TextButton(
            onPressed: _busy ? null : _deleteAccount,
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: BusyLabel(busy: _busy, label: 'Delete account'),
          ),
        ],
      ),
    );
  }
}
