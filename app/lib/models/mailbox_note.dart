import 'package:freezed_annotation/freezed_annotation.dart';

import 'json.dart';

part 'mailbox_note.freezed.dart';

// Phase 4.

enum MailboxNoteStatus { queued, delivered }

/// public.mailbox_notes. The recipient can read a note only once it is
/// delivered in their daily digest.
@freezed
abstract class MailboxNote with _$MailboxNote {
  const factory MailboxNote({
    required String id,
    required String pairId,
    required String senderId,
    required String recipientId,
    required String body,
    required MailboxNoteStatus status,
    DateTime? deliverAt,
    DateTime? deliveredAt,
    DateTime? createdAt,
  }) = _MailboxNote;

  factory MailboxNote.fromRow(Map<String, dynamic> row) => MailboxNote(
    id: row['id'] as String,
    pairId: row['pair_id'] as String,
    senderId: row['sender_id'] as String,
    recipientId: row['recipient_id'] as String,
    body: row['body'] as String,
    status: enumByName(
      MailboxNoteStatus.values,
      row['status'],
      MailboxNoteStatus.queued,
    ),
    deliverAt: parseDate(row['deliver_at']),
    deliveredAt: parseDate(row['delivered_at']),
    createdAt: parseDate(row['created_at']),
  );
}
