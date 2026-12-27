import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../models/pair.dart';
import '../../services/auth_service.dart';
import '../../services/pair_repository.dart';
import '../../services/pairing_service.dart';

class PairScreen extends ConsumerWidget {
  const PairScreen({super.key, required this.pairId});

  final String pairId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pairAsync = ref.watch(pairProvider(pairId));
    final currentUserId = ref.watch(currentUidProvider);

    return pairAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: PageBody(children: [ErrorText(friendlyError(error))]),
      ),
      data: (pair) {
        if (pair == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const PageBody(
              children: [Text('This pair is no longer available.')],
            ),
          );
        }

        final Widget pairBody;
        if (pair.isActive) {
          pairBody = _ActivePairBody(pair: pair, currentUserId: currentUserId);
        } else {
          pairBody = _EndedPairBody(pair: pair, currentUserId: currentUserId);
        }

        return Scaffold(
          appBar: AppBar(title: Text(pair.partnerNameOf(currentUserId))),
          body: PageBody(children: [pairBody]),
        );
      },
    );
  }
}

class _ActivePairBody extends ConsumerStatefulWidget {
  const _ActivePairBody({required this.pair, required this.currentUserId});

  final Pair pair;
  final String currentUserId;

  @override
  ConsumerState<_ActivePairBody> createState() => _ActivePairBodyState();
}

class _ActivePairBodyState extends ConsumerState<_ActivePairBody> {
  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _leavePair() async {
    final partnerName = widget.pair.partnerNameOf(widget.currentUserId);
    final confirmed = await confirm(
      context,
      title: 'Leave this pair?',
      message:
          'This ends the pair for both of you. '
          'You will lose access to your shared history; '
          '$partnerName keeps a read-only copy. '
          'Undelivered mailbox notes are discarded.\n\n'
          'To reconnect later you would need a new invite code.',
      confirmLabel: 'Leave pair',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    await _runAction(() async {
      await ref.read(pairingServiceProvider).leavePair(widget.pair.id);
      if (!mounted) return;

      refreshPairs(ref);
      context.go('/');
    });
  }

  Future<void> _setReadReceipts(bool enabled) {
    return _runAction(() {
      final pairRepository = ref.read(pairRepositoryProvider);
      return pairRepository.setReadReceipts(
        pairId: widget.pair.id,
        uid: widget.currentUserId,
        enabled: enabled,
      );
    });
  }

  String _pairedSinceLabel(BuildContext context, DateTime pairedSince) {
    final localizations = MaterialLocalizations.of(context);
    final pairedDate = localizations.formatMediumDate(pairedSince);

    return 'Paired since $pairedDate';
  }

  @override
  Widget build(BuildContext context) {
    final myMembership = widget.pair.members[widget.currentUserId];
    final partnerMembership = widget.pair.partnerOf(widget.currentUserId);
    final textTheme = Theme.of(context).textTheme;
    final pairedSince = widget.pair.createdAt;

    final partnerHasReceiptsOn = partnerMembership?.readReceipts == true;
    final readReceiptsHint = partnerHasReceiptsOn
        ? 'Shown only while you both have them on. '
              'Your partner has them on.'
        : 'Shown only while you both have them on.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pairedSince != null)
          Text(
            _pairedSinceLabel(context, pairedSince),
            style: textTheme.bodyMedium,
          ),
        const SizedBox(height: 16),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Talk requests, chat and the mailbox are coming next. '
              'For now you are paired and ready.',
              style: textTheme.bodyMedium,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Privacy', style: textTheme.titleMedium),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Read receipts'),
          subtitle: Text(readReceiptsHint),
          value: myMembership?.readReceipts ?? false,
          onChanged: _isBusy ? null : _setReadReceipts,
        ),
        ErrorText(_errorMessage),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: _isBusy ? null : _leavePair,
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Leave pair'),
        ),
      ],
    );
  }
}

class _EndedPairBody extends ConsumerStatefulWidget {
  const _EndedPairBody({required this.pair, required this.currentUserId});

  final Pair pair;
  final String currentUserId;

  @override
  ConsumerState<_EndedPairBody> createState() => _EndedPairBodyState();
}

class _EndedPairBodyState extends ConsumerState<_EndedPairBody> {
  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  Future<void> _removeFromList() async {
    final confirmed = await confirm(
      context,
      title: 'Remove from your list?',
      message:
          'You will no longer be able to read this pair\'s history. '
          'This can\'t be undone.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      await ref.read(pairingServiceProvider).leavePair(widget.pair.id);
      if (!mounted) return;

      refreshPairs(ref);
      context.go('/');
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _endedTitle(BuildContext context) {
    final endedAt = widget.pair.endedAt;
    if (endedAt == null) return 'This pair has ended.';

    final localizations = MaterialLocalizations.of(context);
    final endedDate = localizations.formatMediumDate(endedAt);

    return 'This pair ended on $endedDate.';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _endedTitle(context),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'You can still read your history, but nobody can send anything new.',
        ),
        ErrorText(_errorMessage),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: _isBusy ? null : _removeFromList,
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Remove from my list'),
        ),
      ],
    );
  }
}
