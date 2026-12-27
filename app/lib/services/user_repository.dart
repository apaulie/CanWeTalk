import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import 'auth_service.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return UserRepository(supabase);
});

/// The signed-in user's profile, or null if they haven't created one yet.
final profileProvider = StreamProvider<UserProfile?>((ref) {
  final currentUserId = ref.watch(currentUserIdProvider);
  if (currentUserId == null) return Stream.value(null);

  final userRepository = ref.watch(userRepositoryProvider);
  return userRepository.watchProfile(currentUserId);
});

class UserRepository {
  final SupabaseClient _db;

  UserRepository(this._db);

  Stream<UserProfile?> watchProfile(String uid) {
    return _db
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', uid)
        .map(_firstProfileOrNull);
  }

  Future<void> createProfile({
    required String uid,
    required String displayName,
    required String timezone,
    required String digestTime,
  }) {
    return _db.from('profiles').insert({
      'id': uid,
      'display_name': displayName.trim(),
      'timezone': timezone,
      'digest_time': digestTime,
    });
  }

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String timezone,
    required String digestTime,
  }) {
    return _db
        .from('profiles')
        .update({
          'display_name': displayName.trim(),
          'timezone': timezone,
          'digest_time': digestTime,
        })
        .eq('id', uid);
  }

  UserProfile? _firstProfileOrNull(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return null;
    return UserProfile.fromRow(rows.first);
  }
}
