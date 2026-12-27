import 'package:freezed_annotation/freezed_annotation.dart';

import 'json.dart';

part 'talk_request.freezed.dart';

// Phase 2. Written only by server functions; clients read.

enum TalkUrgency { today, thisWeek }

enum TalkRequestStatus {
  open,
  chatNow,
  scheduled,
  needTime,
  expired,
  cancelled,
  closed,
}

enum TalkResponseType { chatNow, schedule, needTime }

const _urgencyNames = {
  'today': TalkUrgency.today,
  'this_week': TalkUrgency.thisWeek,
};

const _statusNames = {
  'open': TalkRequestStatus.open,
  'chat_now': TalkRequestStatus.chatNow,
  'scheduled': TalkRequestStatus.scheduled,
  'need_time': TalkRequestStatus.needTime,
  'expired': TalkRequestStatus.expired,
  'cancelled': TalkRequestStatus.cancelled,
  'closed': TalkRequestStatus.closed,
};

const _responseNames = {
  'chat_now': TalkResponseType.chatNow,
  'schedule': TalkResponseType.schedule,
  'need_time': TalkResponseType.needTime,
};

/// Parses a list of timestamps, skipping any entry that isn't one.
List<DateTime> _parseDateList(Object? value) {
  final entries = value as List? ?? const [];
  return entries.map(parseDate).whereType<DateTime>().toList();
}

/// public.talk_requests
@freezed
abstract class TalkRequest with _$TalkRequest {
  const factory TalkRequest({
    required String id,
    required String pairId,
    required String senderId,
    required String recipientId,
    required TalkUrgency urgency,
    required TalkRequestStatus status,
    String? topicTag,
    String? note,
    @Default([]) List<DateTime> proposedSlots,
    TalkResponseType? responseType,
    DateTime? chosenSlot,
    int? needTimeHours,
    DateTime? followUpAt,
    DateTime? respondedAt,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) = _TalkRequest;

  factory TalkRequest.fromRow(Map<String, dynamic> row) => TalkRequest(
    id: row['id'] as String,
    pairId: row['pair_id'] as String,
    senderId: row['sender_id'] as String,
    recipientId: row['recipient_id'] as String,
    urgency: _urgencyNames[row['urgency']] ?? TalkUrgency.thisWeek,
    status: _statusNames[row['status']] ?? TalkRequestStatus.closed,
    topicTag: row['topic_tag'] as String?,
    note: row['note'] as String?,
    proposedSlots: _parseDateList(row['proposed_slots']),
    responseType: _responseNames[row['response_type']],
    chosenSlot: parseDate(row['chosen_slot']),
    needTimeHours: row['need_time_hours'] as int?,
    followUpAt: parseDate(row['follow_up_at']),
    respondedAt: parseDate(row['responded_at']),
    createdAt: parseDate(row['created_at']),
    expiresAt: parseDate(row['expires_at']),
  );
}
