import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pair.dart';
import 'auth_service.dart';

final pairRepositoryProvider = Provider<PairRepository>((ref) => PairRepository(ref.watch(supabaseProvider)));

// RLS limits both streams to pairs the user can see.
final _pairRowsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(currentUidProvider);
  return ref.watch(supabaseProvider).from('pairs').stream(primaryKey: ['id']);
});

final _memberRowsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(currentUidProvider);
  return ref.watch(supabaseProvider).from('pair_members').stream(primaryKey: ['pair_id', 'user_id']);
});

/// Pairs the user can see, newest first: active ones and ended ones they
/// haven't removed.
final myPairsProvider = Provider<AsyncValue<List<Pair>>>((ref) {
  final uid = ref.watch(currentUidProvider);
  final pairs = ref.watch(_pairRowsProvider);
  final members = ref.watch(_memberRowsProvider);

  for (final source in [pairs, members]) {
    if (source.hasError) return AsyncError(source.error!, source.stackTrace ?? StackTrace.current);
  }
  if (!pairs.hasValue || !members.hasValue) return const AsyncLoading();

  final membersByPair = <String, List<PairMember>>{};
  for (final row in members.value!) {
    membersByPair.putIfAbsent(row['pair_id'] as String, () => []).add(PairMember.fromRow(row));
  }
  final list = [
    for (final row in pairs.value!) Pair.fromRow(row, membersByPair[row['id']] ?? const []),
  ].where((p) => p.members[uid]?.canView ?? false).toList()
    ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
  return AsyncData(list);
});

/// Null if the pair doesn't exist or the user can no longer see it.
final pairProvider = Provider.family<AsyncValue<Pair?>, String>(
  (ref, pairId) => ref.watch(myPairsProvider).whenData((list) => list.where((p) => p.id == pairId).firstOrNull),
);

/// Realtime only delivers changes to rows the user can still see, so after
/// the user's own access changes (pairing, leaving) re-read from scratch.
void refreshPairs(WidgetRef ref) {
  ref.invalidate(_pairRowsProvider);
  ref.invalidate(_memberRowsProvider);
}

class PairRepository {
  PairRepository(this._db);

  final SupabaseClient _db;

  /// Turning receipts off also clears both read positions (database trigger).
  Future<void> setReadReceipts({required String pairId, required String uid, required bool enabled}) => _db
      .from('pair_members')
      .update({'read_receipts': enabled})
      .eq('pair_id', pairId)
      .eq('user_id', uid);
}
