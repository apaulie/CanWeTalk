import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegistering = false;
  bool _isBusy = false;

  // Both messages are null when there is nothing to show.
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // The router redirects once auth state changes, so success needs no
  // navigation here.
  Future<void> _runAuthAction(
    Future<void> Function(AuthService authService) action,
  ) async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      await action(ref.read(authServiceProvider));
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _submitEmailForm() {
    if (!_formKey.currentState!.validate()) return;

    _runAuthAction((authService) async {
      final email = _emailController.text;
      final password = _passwordController.text;

      if (!_isRegistering) {
        await authService.signInWithEmail(email, password);
        return;
      }

      final needsConfirmation = await authService.registerWithEmail(
        email,
        password,
      );

      if (needsConfirmation && mounted) {
        setState(() {
          _infoMessage = 'Check your email for a link to confirm your account.';
        });
      }
    });
  }

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text;

    if (validateEmail(email) != null) {
      setState(() => _errorMessage = 'Enter your email above first.');
      return;
    }

    await _runAuthAction(
      (authService) => authService.sendPasswordReset(email),
    );

    if (mounted && _errorMessage == null) {
      setState(() {
        _infoMessage =
            'If that email has an account, a reset link is on its way.';
      });
    }
  }

  void _toggleRegistering() {
    setState(() => _isRegistering = !_isRegistering);
  }

  String? _validatePasswordField(String? value) {
    if (_isRegistering) return validatePassword(value);

    final isEmpty = value == null || value.isEmpty;
    if (isEmpty) return 'Enter your password.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final infoMessage = _infoMessage;

    final passwordAutofillHint = _isRegistering
        ? AutofillHints.newPassword
        : AutofillHints.password;
    final submitLabel = _isRegistering ? 'Create account' : 'Sign in';
    final toggleLabel = _isRegistering
        ? 'I have an account'
        : 'Create an account';

    return Scaffold(
      body: PageBody(
        children: [
          const SizedBox(height: 48),
          Text(
            'CanWeTalk',
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Low-pressure conversations, on both your terms.',
            style: textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : () => _runAuthAction(
                    (authService) => authService.signInWithGoogle(),
                  ),
            icon: const Icon(Icons.g_mobiledata),
            label: const Text('Continue with Google'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : () => _runAuthAction(
                    (authService) => authService.signInWithApple(),
                  ),
            icon: const Icon(Icons.apple),
            label: const Text('Continue with Apple'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or'),
                ),
                Expanded(child: Divider()),
              ],
            ),
          ),
          Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    autofillHints: [passwordAutofillHint],
                    validator: _validatePasswordField,
                    onFieldSubmitted: (_) => _submitEmailForm(),
                  ),
                ],
              ),
            ),
          ),
          ErrorText(_errorMessage),
          if (infoMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(infoMessage),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _isBusy ? null : _submitEmailForm,
            child: BusyLabel(busy: _isBusy, label: submitLabel),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _isBusy ? null : _toggleRegistering,
                child: Text(toggleLabel),
              ),
              if (!_isRegistering)
                TextButton(
                  onPressed: _isBusy ? null : _sendPasswordReset,
                  child: const Text('Forgot password?'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
