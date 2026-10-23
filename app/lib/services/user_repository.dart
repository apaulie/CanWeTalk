import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import 'auth_service.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) => UserRepository(ref.watch(supabaseProvider)));

/// The signed-in user's profile, or null if they haven't created one yet.
final profileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchProfile(uid);
});

class UserRepository {
  UserRepository(this._db);

  final SupabaseClient _db;

  Stream<UserProfile?> watchProfile(String uid) => _db
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', uid)
      .map((rows) => rows.isEmpty ? null : UserProfile.fromRow(rows.first));

  Future<void> createProfile({
    required String uid,
    required String displayName,
    required String timezone,
    required String digestTime,
  }) => _db.from('profiles').insert({
    'id': uid,
    'display_name': displayName.trim(),
    'timezone': timezone,
    'digest_time': digestTime,
  });

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String timezone,
    required String digestTime,
  }) => _db
      .from('profiles')
      .update({'display_name': displayName.trim(), 'timezone': timezone, 'digest_time': digestTime})
      .eq('id', uid);
}
