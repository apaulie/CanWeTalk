import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

final pairingServiceProvider = Provider<PairingService>((ref) => PairingService(ref.watch(supabaseProvider)));

class InviteCode {
  const InviteCode(this.code, this.expiresAt);

  final String code;
  final DateTime expiresAt;
}

/// Wraps the pairing RPCs. Membership never changes from the client directly;
/// see supabase/migrations.
class PairingService {
  PairingService(this._db);

  final SupabaseClient _db;

  Future<InviteCode> createInvite() async {
    final data = Map<String, dynamic>.from(await _db.rpc('create_invite') as Map);
    return InviteCode(data['code'] as String, DateTime.parse(data['expires_at'] as String).toLocal());
  }

  /// Returns the new pair's id, or null if the code is invalid or expired.
  Future<String?> redeemInvite(String code) async => await _db.rpc('redeem_invite', params: {'p_code': code}) as String?;

  Future<void> leavePair(String pairId) => _db.rpc('leave_pair', params: {'p_pair_id': pairId});

  Future<void> deleteAccount() => _db.rpc('delete_account');
}
