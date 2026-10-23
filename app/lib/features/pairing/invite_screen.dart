import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../services/pairing_service.dart';

class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key});

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  InviteCode? _invite;
  bool _busy = false;
  String? _error;

  // Codes are created on request (not on page load) so visiting this screen
  // doesn't burn through the limit on open invites.
  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final invite = await ref.read(pairingServiceProvider).createInvite();
      if (mounted) setState(() => _invite = invite);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _invite!.code));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final invite = _invite;
    return Scaffold(
      appBar: AppBar(title: const Text('Invite someone')),
      body: PageBody(
        children: [
          Text(
            'An invite code pairs you with one person. It works once and expires after 24 hours. '
            'Share it privately, in person or in a message only they can see.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 32),
          if (invite == null)
            FilledButton(onPressed: _busy ? null : _create, child: BusyLabel(busy: _busy, label: 'Create invite code'))
          else ...[
            Card.filled(
              color: scheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    SelectableText(
                      invite.code,
                      style: text.displaySmall?.copyWith(fontFamily: 'monospace', letterSpacing: 4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Expires ${MaterialLocalizations.of(context).formatMediumDate(invite.expiresAt)}, '
                      '${TimeOfDay.fromDateTime(invite.expiresAt).format(context)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _copy, icon: const Icon(Icons.copy), label: const Text('Copy code')),
          ],
          ErrorText(_error),
        ],
      ),
    );
  }
}
