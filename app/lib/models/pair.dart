import 'package:freezed_annotation/freezed_annotation.dart';

import 'json.dart';

part 'pair.freezed.dart';

enum PairStatus { active, ended }

/// public.pair_members
@freezed
abstract class PairMember with _$PairMember {
  const factory PairMember({
    required String userId,
    required String displayName,
    required bool canView,
    required bool readReceipts,
    DateTime? joinedAt,
    DateTime? lastReadAt,
  }) = _PairMember;

  factory PairMember.fromRow(Map<String, dynamic> row) => PairMember(
    userId: row['user_id'] as String,
    displayName: row['display_name'] as String? ?? '',
    canView: row['can_view'] as bool? ?? false,
    readReceipts: row['read_receipts'] as bool? ?? false,
    joinedAt: parseDate(row['joined_at']),
    lastReadAt: parseDate(row['last_read_at']),
  );
}

/// public.pairs joined with its members. See docs/schema.md.
@freezed
abstract class Pair with _$Pair {
  const Pair._();

  const factory Pair({
    required String id,
    required PairStatus status,
    required Map<String, PairMember> members,
    DateTime? createdAt,
    DateTime? endedAt,
    String? endedBy,
  }) = _Pair;

  factory Pair.fromRow(
    Map<String, dynamic> row,
    Iterable<PairMember> members,
  ) => Pair(
    id: row['id'] as String,
    status: enumByName(PairStatus.values, row['status'], PairStatus.ended),
    members: {for (final member in members) member.userId: member},
    createdAt: parseDate(row['created_at']),
    endedAt: parseDate(row['ended_at']),
    endedBy: row['ended_by'] as String?,
  );

  bool get isActive => status == PairStatus.active;

  PairMember? partnerOf(String uid) {
    final otherMembers = members.values.where(
      (member) => member.userId != uid,
    );
    return otherMembers.firstOrNull;
  }

  String partnerNameOf(String uid) {
    final partnerName = partnerOf(uid)?.displayName ?? '';
    if (partnerName.isEmpty) return 'Your partner';
    return partnerName;
  }
}
