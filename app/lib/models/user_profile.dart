import 'package:freezed_annotation/freezed_annotation.dart';

import 'json.dart';

part 'user_profile.freezed.dart';

/// public.profiles. Private to its owner.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String displayName,
    required String timezone,
    required String digestTime,
  }) = _UserProfile;

  factory UserProfile.fromRow(Map<String, dynamic> row) => UserProfile(
    id: row['id'] as String,
    displayName: row['display_name'] as String,
    timezone: row['timezone'] as String,
    digestTime: parseTime(row['digest_time']) ?? '19:00',
  );
}
