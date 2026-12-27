import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

final pairingServiceProvider = Provider<PairingService>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return PairingService(supabase);
});

class InviteCode {
  final String code;
  final DateTime expiresAt;

  const InviteCode(this.code, this.expiresAt);
}

/// Wraps the pairing RPCs. Membership never changes from the client directly;
/// see supabase/migrations.
class PairingService {
  final SupabaseClient _db;

  PairingService(this._db);

  Future<InviteCode> createInvite() async {
    final rpcResult = await _db.rpc('create_invite') as Map;
    final invite = Map<String, dynamic>.from(rpcResult);

    final code = invite['code'] as String;
    final expiresAtText = invite['expires_at'] as String;
    final expiresAt = DateTime.parse(expiresAtText).toLocal();

    return InviteCode(code, expiresAt);
  }

  /// Returns the new pair's id, or null if the code is invalid or expired.
  Future<String?> redeemInvite(String code) async {
    final pairId = await _db.rpc('redeem_invite', params: {'p_code': code});
    return pairId as String?;
  }

  Future<void> leavePair(String pairId) {
    return _db.rpc('leave_pair', params: {'p_pair_id': pairId});
  }

  Future<void> deleteAccount() => _db.rpc('delete_account');
}
