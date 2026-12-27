import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pair.dart';
import 'auth_service.dart';

final pairRepositoryProvider = Provider<PairRepository>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return PairRepository(supabase);
});

// RLS limits both streams to pairs the user can see.
final _pairRowsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(currentUidProvider);

  final supabase = ref.watch(supabaseProvider);
  return supabase.from('pairs').stream(primaryKey: ['id']);
});

final _memberRowsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(currentUidProvider);

  final supabase = ref.watch(supabaseProvider);
  return supabase
      .from('pair_members')
      .stream(primaryKey: ['pair_id', 'user_id']);
});

/// Pairs the user can see, newest first: active ones and ended ones they
/// haven't removed.
final myPairsProvider = Provider<AsyncValue<List<Pair>>>((ref) {
  final currentUserId = ref.watch(currentUidProvider);
  final pairRows = ref.watch(_pairRowsProvider);
  final memberRows = ref.watch(_memberRowsProvider);

  for (final source in [pairRows, memberRows]) {
    if (source.hasError) {
      final stackTrace = source.stackTrace ?? StackTrace.current;
      return AsyncError(source.error!, stackTrace);
    }
  }

  if (!pairRows.hasValue || !memberRows.hasValue) {
    return const AsyncLoading();
  }

  final membersByPairId = <String, List<PairMember>>{};
  for (final row in memberRows.value!) {
    final pairId = row['pair_id'] as String;
    final member = PairMember.fromRow(row);
    membersByPairId.putIfAbsent(pairId, () => []).add(member);
  }

  final visiblePairs = <Pair>[];
  for (final row in pairRows.value!) {
    final members = membersByPairId[row['id']] ?? const <PairMember>[];
    final pair = Pair.fromRow(row, members);
    final canView = pair.members[currentUserId]?.canView ?? false;

    if (canView) {
      visiblePairs.add(pair);
    }
  }

  visiblePairs.sort(_compareNewestFirst);
  return AsyncData(visiblePairs);
});

/// Null if the pair doesn't exist or the user can no longer see it.
final pairProvider = Provider.family<AsyncValue<Pair?>, String>((ref, pairId) {
  final myPairs = ref.watch(myPairsProvider);

  return myPairs.whenData(
    (pairs) => pairs.where((pair) => pair.id == pairId).firstOrNull,
  );
});

/// Realtime only delivers changes to rows the user can still see, so after
/// the user's own access changes (pairing, leaving) re-read from scratch.
void refreshPairs(WidgetRef ref) {
  ref.invalidate(_pairRowsProvider);
  ref.invalidate(_memberRowsProvider);
}

/// Newest pair first. A pair with no creation time sorts last.
int _compareNewestFirst(Pair first, Pair second) {
  final firstCreatedAt = first.createdAt ?? DateTime(0);
  final secondCreatedAt = second.createdAt ?? DateTime(0);

  return secondCreatedAt.compareTo(firstCreatedAt);
}

class PairRepository {
  final SupabaseClient _db;

  PairRepository(this._db);

  /// Turning receipts off also clears both read positions (database trigger).
  Future<void> setReadReceipts({
    required String pairId,
    required String uid,
    required bool enabled,
  }) {
    return _db
        .from('pair_members')
        .update({'read_receipts': enabled})
        .eq('pair_id', pairId)
        .eq('user_id', uid);
  }
}
