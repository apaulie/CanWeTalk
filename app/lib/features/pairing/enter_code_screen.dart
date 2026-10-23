import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../services/pair_repository.dart';
import '../../services/pairing_service.dart';

class EnterCodeScreen extends ConsumerStatefulWidget {
  const EnterCodeScreen({super.key});

  @override
  ConsumerState<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends ConsumerState<EnterCodeScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pairId = await ref.read(pairingServiceProvider).redeemInvite(code);
      if (!mounted) return;
      if (pairId == null) {
        setState(() => _error = 'That code is invalid or has expired.');
        return;
      }
      refreshPairs(ref);
      context.go('/pairs/$pairId');
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter invite code')),
      body: PageBody(
        children: [
          Text(
            'Enter the code your partner shared with you.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _code,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\- ]')),
              LengthLimitingTextInputFormatter(9),
            ],
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'monospace', letterSpacing: 4),
            decoration: const InputDecoration(hintText: 'XXXX-XXXX'),
            onSubmitted: (_) => _submit(),
          ),
          ErrorText(_error),
          const SizedBox(height: 24),
          FilledButton(onPressed: _busy ? null : _submit, child: BusyLabel(busy: _busy, label: 'Pair')),
        ],
      ),
    );
  }
}
