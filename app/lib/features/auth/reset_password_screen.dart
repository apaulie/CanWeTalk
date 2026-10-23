import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';

/// Shown after the user follows a password-reset link.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).updatePassword(_password.text);
      // The router continues into the app.
      ref.read(passwordRecoveryProvider.notifier).done();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a new password')),
      body: PageBody(
        children: [
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _password,
              autofocus: true,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              decoration: const InputDecoration(labelText: 'New password'),
              validator: validatePassword,
              onFieldSubmitted: (_) => _save(),
            ),
          ),
          ErrorText(_error),
          const SizedBox(height: 24),
          FilledButton(onPressed: _busy ? null : _save, child: BusyLabel(busy: _busy, label: 'Save password')),
        ],
      ),
    );
  }
}
