import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../models/pair.dart';
import '../../services/auth_service.dart';
import '../../services/pair_repository.dart';

class PairsScreen extends ConsumerWidget {
  const PairsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final pairs = ref.watch(myPairsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your pairs'),
        actions: [
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.go('/account'),
          ),
        ],
      ),
      body: PageBody(
        children: [
          ...pairs.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) => [ErrorText(friendlyError(e))],
            data: (list) => list.isEmpty ? [const _EmptyState()] : [for (final p in list) _PairTile(pair: p, uid: uid)],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.go('/invite'),
            icon: const Icon(Icons.person_add_alt),
            label: const Text('Invite someone'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.go('/join'),
            icon: const Icon(Icons.pin_outlined),
            label: const Text('I have an invite code'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Text('No pairs yet', style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Create an invite code and share it privately with your partner, '
            'or enter a code they sent you.',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({required this.pair, required this.uid});

  final Pair pair;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final name = pair.partnerNameOf(uid);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card.outlined(
        child: ListTile(
          leading: CircleAvatar(child: Text(name.characters.first.toUpperCase())),
          title: Text(name),
          subtitle: pair.isActive ? null : const Text('Ended · read-only'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go('/pairs/${pair.id}'),
        ),
      ),
    );
  }
}
