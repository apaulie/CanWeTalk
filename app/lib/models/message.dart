import 'package:freezed_annotation/freezed_annotation.dart';

import 'json.dart';

part 'message.freezed.dart';

// Phase 3.

enum MessageType { text, pause, resume, system }

/// public.messages. Immutable once sent.
@freezed
abstract class Message with _$Message {
  const factory Message({
    required String id,
    required String pairId,
    required String senderId,
    required MessageType type,
    String? body,
    int? pauseMinutes,
    String? talkRequestId,
    DateTime? createdAt,
  }) = _Message;

  factory Message.fromRow(Map<String, dynamic> row) => Message(
    id: row['id'] as String,
    pairId: row['pair_id'] as String,
    senderId: row['sender_id'] as String,
    type: enumByName(MessageType.values, row['type'], MessageType.system),
    body: row['body'] as String?,
    pauseMinutes: row['pause_minutes'] as int?,
    talkRequestId: row['talk_request_id'] as String?,
    createdAt: parseDate(row['created_at']),
  );
}
