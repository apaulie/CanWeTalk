import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../services/pair_repository.dart';
import '../../services/pairing_service.dart';

// Codes look like "XXXX-XXXX": 8 characters plus a dash.
const _maxCodeLength = 9;

class EnterCodeScreen extends ConsumerStatefulWidget {
  const EnterCodeScreen({super.key});

  @override
  ConsumerState<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends ConsumerState<EnterCodeScreen> {
  final _codeController = TextEditingController();
  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _redeemCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      final pairingService = ref.read(pairingServiceProvider);
      final pairId = await pairingService.redeemInvite(code);
      if (!mounted) return;

      if (pairId == null) {
        setState(() {
          _errorMessage = 'That code is invalid or has expired.';
        });
        return;
      }

      refreshPairs(ref);
      context.go('/pairs/$pairId');
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final codeStyle = textTheme.headlineSmall?.copyWith(
      fontFamily: 'monospace',
      letterSpacing: 4,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Enter invite code')),
      body: PageBody(
        children: [
          Text(
            'Enter the code your partner shared with you.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _codeController,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\- ]')),
              LengthLimitingTextInputFormatter(_maxCodeLength),
            ],
            style: codeStyle,
            decoration: const InputDecoration(hintText: 'XXXX-XXXX'),
            onSubmitted: (_) => _redeemCode(),
          ),
          ErrorText(_errorMessage),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isBusy ? null : _redeemCode,
            child: BusyLabel(busy: _isBusy, label: 'Pair'),
          ),
        ],
      ),
    );
  }
}
