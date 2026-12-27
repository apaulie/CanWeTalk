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
  // Null until the user asks for a code; the screen then shows the
  // "Create invite code" button instead of a code.
  InviteCode? _invite;
  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  // Codes are created on request (not on page load) so visiting this screen
  // doesn't burn through the limit on open invites.
  Future<void> _createInvite() async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      final invite = await ref.read(pairingServiceProvider).createInvite();
      if (mounted) setState(() => _invite = invite);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _copyCode(InviteCode invite) async {
    await Clipboard.setData(ClipboardData(text: invite.code));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Code copied')),
      );
    }
  }

  String _expiryLabel(BuildContext context, DateTime expiresAt) {
    final localizations = MaterialLocalizations.of(context);
    final expiryDate = localizations.formatMediumDate(expiresAt);
    final expiryTime = TimeOfDay.fromDateTime(expiresAt).format(context);

    return 'Expires $expiryDate, $expiryTime';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final invite = _invite;

    return Scaffold(
      appBar: AppBar(title: const Text('Invite someone')),
      body: PageBody(
        children: [
          Text(
            'An invite code pairs you with one person. '
            'It works once and expires after 24 hours. '
            'Share it privately, in person or in a message only they can see.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          if (invite == null)
            FilledButton(
              onPressed: _isBusy ? null : _createInvite,
              child: BusyLabel(busy: _isBusy, label: 'Create invite code'),
            )
          else ...[
            Card.filled(
              color: colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                child: Column(
                  children: [
                    SelectableText(
                      invite.code,
                      style: textTheme.displaySmall?.copyWith(
                        fontFamily: 'monospace',
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_expiryLabel(context, invite.expiresAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _copyCode(invite),
              icon: const Icon(Icons.copy),
              label: const Text('Copy code'),
            ),
          ],
          ErrorText(_errorMessage),
        ],
      ),
    );
  }
}
