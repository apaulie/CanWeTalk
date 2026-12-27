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
  ConsumerState<ResetPasswordScreen> createState() {
    return _ResetPasswordScreenState();
  }
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      await authService.updatePassword(_passwordController.text);

      // The router continues into the app.
      ref.read(passwordRecoveryProvider.notifier).done();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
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
              controller: _passwordController,
              autofocus: true,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              decoration: const InputDecoration(labelText: 'New password'),
              validator: validatePassword,
              onFieldSubmitted: (_) => _savePassword(),
            ),
          ),
          ErrorText(_errorMessage),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isBusy ? null : _savePassword,
            child: BusyLabel(busy: _isBusy, label: 'Save password'),
          ),
        ],
      ),
    );
  }
}
