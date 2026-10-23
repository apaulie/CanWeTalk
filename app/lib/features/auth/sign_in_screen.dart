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
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // The router redirects once auth state changes, so success needs no
  // navigation here.
  Future<void> _run(Future<void> Function(AuthService auth) action) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action(ref.read(authServiceProvider));
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submitEmail() {
    if (!_formKey.currentState!.validate()) return;
    _run((auth) async {
      if (!_registering) return auth.signInWithEmail(_email.text, _password.text);
      final needsConfirmation = await auth.registerWithEmail(_email.text, _password.text);
      if (needsConfirmation && mounted) {
        setState(() => _info = 'Check your email for a link to confirm your account.');
      }
    });
  }

  Future<void> _resetPassword() async {
    if (validateEmail(_email.text) != null) {
      setState(() => _error = 'Enter your email above first.');
      return;
    }
    await _run((auth) => auth.sendPasswordReset(_email.text));
    if (mounted && _error == null) {
      setState(() => _info = 'If that email has an account, a reset link is on its way.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: PageBody(
        children: [
          const SizedBox(height: 48),
          Text('CanWeTalk', style: text.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Low-pressure conversations, on both your terms.',
            style: text.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _run((auth) => auth.signInWithGoogle()),
            icon: const Icon(Icons.g_mobiledata),
            label: const Text('Continue with Google'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _run((auth) => auth.signInWithApple()),
            icon: const Icon(Icons.apple),
            label: const Text('Continue with Apple'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Row(
              children: [
                Expanded(child: Divider()),
                Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or')),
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
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    autofillHints: [_registering ? AutofillHints.newPassword : AutofillHints.password],
                    validator: _registering ? validatePassword : (v) => (v ?? '').isEmpty ? 'Enter your password.' : null,
                    onFieldSubmitted: (_) => _submitEmail(),
                  ),
                ],
              ),
            ),
          ),
          ErrorText(_error),
          if (_info != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(_info!)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _submitEmail,
            child: BusyLabel(busy: _busy, label: _registering ? 'Create account' : 'Sign in'),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _busy ? null : () => setState(() => _registering = !_registering),
                child: Text(_registering ? 'I have an account' : 'Create an account'),
              ),
              if (!_registering)
                TextButton(onPressed: _busy ? null : _resetPassword, child: const Text('Forgot password?')),
            ],
          ),
        ],
      ),
    );
  }
}
