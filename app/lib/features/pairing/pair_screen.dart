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
    final pair = ref.watch(pairProvider(pairId));
    final uid = ref.watch(currentUidProvider);

    return pair.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: PageBody(children: [ErrorText(friendlyError(e))])),
      data: (pair) {
        if (pair == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const PageBody(children: [Text('This pair is no longer available.')]),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(pair.partnerNameOf(uid))),
          body: PageBody(
            children: pair.isActive
                ? [_ActivePairBody(pair: pair, uid: uid)]
                : [_EndedPairBody(pair: pair, uid: uid)],
          ),
        );
      },
    );
  }
}

class _ActivePairBody extends ConsumerStatefulWidget {
  const _ActivePairBody({required this.pair, required this.uid});

  final Pair pair;
  final String uid;

  @override
  ConsumerState<_ActivePairBody> createState() => _ActivePairBodyState();
}

class _ActivePairBodyState extends ConsumerState<_ActivePairBody> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave() async {
    final partner = widget.pair.partnerNameOf(widget.uid);
    final ok = await confirm(
      context,
      title: 'Leave this pair?',
      message:
          'This ends the pair for both of you. You will lose access to your shared history; '
          '$partner keeps a read-only copy. Undelivered mailbox notes are discarded.\n\n'
          'To reconnect later you would need a new invite code.',
      confirmLabel: 'Leave pair',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _run(() async {
      await ref.read(pairingServiceProvider).leavePair(widget.pair.id);
      if (!mounted) return;
      refreshPairs(ref);
      context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.pair.members[widget.uid];
    final partner = widget.pair.partnerOf(widget.uid);
    final text = Theme.of(context).textTheme;
    final joined = widget.pair.createdAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (joined != null)
          Text('Paired since ${MaterialLocalizations.of(context).formatMediumDate(joined)}', style: text.bodyMedium),
        const SizedBox(height: 16),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Talk requests, chat and the mailbox are coming next. '
              'For now you are paired and ready.',
              style: text.bodyMedium,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Privacy', style: text.titleMedium),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Read receipts'),
          subtitle: Text(
            partner?.readReceipts == true
                ? 'Shown only while you both have them on. Your partner has them on.'
                : 'Shown only while you both have them on.',
          ),
          value: me?.readReceipts ?? false,
          onChanged: _busy
              ? null
              : (on) => _run(
                  () => ref
                      .read(pairRepositoryProvider)
                      .setReadReceipts(pairId: widget.pair.id, uid: widget.uid, enabled: on),
                ),
        ),
        ErrorText(_error),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: _busy ? null : _leave,
          style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          child: const Text('Leave pair'),
        ),
      ],
    );
  }
}

class _EndedPairBody extends ConsumerStatefulWidget {
  const _EndedPairBody({required this.pair, required this.uid});

  final Pair pair;
  final String uid;

  @override
  ConsumerState<_EndedPairBody> createState() => _EndedPairBodyState();
}

class _EndedPairBodyState extends ConsumerState<_EndedPairBody> {
  bool _busy = false;
  String? _error;

  Future<void> _remove() async {
    final ok = await confirm(
      context,
      title: 'Remove from your list?',
      message: 'You will no longer be able to read this pair\'s history. This can\'t be undone.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(pairingServiceProvider).leavePair(widget.pair.id);
      if (!mounted) return;
      refreshPairs(ref);
      context.go('/');
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ended = widget.pair.endedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ended == null
              ? 'This pair has ended.'
              : 'This pair ended on ${MaterialLocalizations.of(context).formatMediumDate(ended)}.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text('You can still read your history, but nobody can send anything new.'),
        ErrorText(_error),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: _busy ? null : _remove,
          style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          child: const Text('Remove from my list'),
        ),
      ],
    );
  }
}
