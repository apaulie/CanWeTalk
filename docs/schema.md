# Database schema

Postgres on Supabase. Defined in
[`supabase/migrations`](../supabase/migrations) and tested in
[`supabase/tests/database`](../supabase/tests/database).

## Access model

- Clients reach only the `public` schema through the Data API, and only what
  is granted. Row level security is on for every table.
- Grants are column-level wherever a client must not choose a value: ids,
  senders, statuses and timestamps come from defaults, triggers or server
  functions.
- Pair membership is never written by clients. `create_invite`,
  `redeem_invite`, `leave_pair` and `delete_account` (security definer RPCs)
  do it in a single transaction.
- `private` holds server-only tables and the helper functions RLS policies
  use. The Data API doesn't expose it.
- Supabase's default privileges grant `anon` access to new objects. Every
  migration must revoke and grant explicitly; a test fails if `anon` can reach
  any table or function in `public` or `private`.

## Tables

```
public.profiles                     owner only
  id               uuid pk → auth.users (cascade)
  display_name     text (1–50, not blank)
  timezone         text (valid IANA zone)
  digest_time      time (whole minutes), default 19:00
  created_at, updated_at

public.pairs                        members read; server writes
  id               uuid pk
  pair_key         "<smaller uuid>_<larger uuid>"
                   unique while status = 'active' (one active pair per couple)
  status           active | ended
  created_at, ended_at, ended_by
  paused_by, paused_until           Phase 3 "Pause - I need 20 min"

public.pair_members                 members read both rows of their pair
  pair_id, user_id                  pk; user_id has no FK so history
                                    outlives a deleted account
  display_name     copied from profiles; kept in sync by trigger
  joined_at
  can_view         false once this member left (or removed an ended pair)
  read_receipts    default false; member may update own
  last_read_at     member may update own; trigger stores server time, only
                   while both have receipts on; turning receipts off clears
                   both members' positions

public.member_settings              that member only
  pair_id, user_id                  pk → pair_members (cascade)
  notifications_enabled, digest_time_override, muted_until

public.talk_requests                members read; server writes (Phase 2)
  id, pair_id, sender_id, recipient_id
  topic_tag (≤40), urgency (today | this_week), note (≤280)
  proposed_slots   timestamptz[] (≤5)
  status           open | chat_now | scheduled | need_time | expired | cancelled | closed
                   unique per pair while open or need_time
  response_type, chosen_slot, need_time_hours (24 | 48), follow_up_at, responded_at
  created_at, expires_at

public.messages                     members read; active members insert; immutable (Phase 3)
  id, pair_id
  sender_id        default auth.uid() (not client-writable)
  type             text | pause | resume | system (system is server-only)
  body             text only, 1–4000
  pause_minutes    pause only, exactly 20
  talk_request_id
  created_at       default now() (not client-writable)

public.mailbox_notes                (Phase 4)
  id, pair_id
  sender_id        default auth.uid()
  recipient_id     must be the caller's partner
  body             1–2000
  status           queued | delivered (clients always create queued)
  deliver_at, delivered_at          set by the digest job
  created_at
  read:   sender always; recipient only once delivered
  delete: sender, while queued

private.invites                     server only
  code_hash        sha256 of the code; plaintext is never stored
  created_by, created_at, expires_at (+24h), used_by, used_at, pair_id

private.invite_redeem_failures      server only; 10 failures/hour → throttled
```

## RPCs

| Function | What it does |
|---|---|
| `create_invite()` | Returns `{code, expires_at}`. Requires a profile; at most 3 open invites. |
| `redeem_invite(p_code)` | Returns the new pair id, or `null` for an unknown, used or expired code. Rejects your own code, a second active pair with the same person, and more than 10 active pairs. |
| `leave_pair(p_pair_id)` | Active pair: ends it, caller loses access, partner keeps read-only history; cancels the open talk request, clears the pause, deletes queued notes and settings. Ended pair: removes it from the caller's view. |
| `delete_account()` | Requires a sign-in within the last 10 minutes. Leaves every pair, then deletes the auth user (profile and invites cascade). |

Errors raised for the user carry SQLSTATE `P0001`/`P0002`/`22023`/`28000`,
a user-facing message and a machine-readable `hint` (e.g. `already_paired`,
`reauth_required`).

## Realtime

`profiles`, `pairs`, `pair_members`, `talk_requests`, `messages` and
`mailbox_notes` are in the `supabase_realtime` publication. Realtime applies
the same RLS policies, so it never delivers a change to a row the user can no
longer see. The app therefore re-reads its pair list after the user's own
access changes (pairing, leaving).
