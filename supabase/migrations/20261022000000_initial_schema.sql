-- CanWeTalk initial schema. See docs/schema.md.
--
-- Access model
--   * Clients reach only the `public` schema through the Data API, and only
--     what is granted below. Row level security is on for every table.
--   * Pair membership is never written by clients. create_invite,
--     redeem_invite, leave_pair and delete_account (security definer) do it.
--   * `private` holds server-only tables and the helpers RLS policies use.
--     It is not exposed by the Data API.

create extension if not exists pgcrypto with schema extensions;

create schema private;
grant usage on schema private to authenticated;

-- ======================================================================= types

create type public.pair_status as enum ('active', 'ended');
create type public.talk_urgency as enum ('today', 'this_week');
create type public.talk_request_status as enum (
  'open', 'chat_now', 'scheduled', 'need_time', 'expired', 'cancelled', 'closed'
);
create type public.talk_response_type as enum ('chat_now', 'schedule', 'need_time');
create type public.message_type as enum ('text', 'pause', 'resume', 'system');
create type public.mailbox_note_status as enum ('queued', 'delivered');

create function private.is_valid_timezone(tz text) returns boolean
language sql stable set search_path = '' as $$
  select exists (select 1 from pg_catalog.pg_timezone_names where name = tz);
$$;

-- ====================================================================== tables

-- Private to the owner. Partners see the display name copied into
-- pair_members, never this row.
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 1 and 50),
  timezone text not null check (private.is_valid_timezone(timezone)),
  digest_time time not null default '19:00' check (extract(second from digest_time) = 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.pairs (
  id uuid primary key default gen_random_uuid(),
  -- "<smaller uuid>_<larger uuid>"; at most one active pair per two people.
  pair_key text not null,
  status public.pair_status not null default 'active',
  created_at timestamptz not null default now(),
  ended_at timestamptz,
  ended_by uuid,
  paused_by uuid,
  paused_until timestamptz,
  check ((status = 'ended') = (ended_at is not null))
);
create unique index pairs_one_active_per_couple on public.pairs (pair_key) where status = 'active';

-- user_id deliberately has no foreign key to auth.users: a pair's history
-- (and the departed member's display name) outlives a deleted account.
create table public.pair_members (
  pair_id uuid not null references public.pairs (id) on delete cascade,
  user_id uuid not null,
  display_name text not null,
  joined_at timestamptz not null default now(),
  -- False once this member has left (or removed an ended pair from view).
  can_view boolean not null default true,
  read_receipts boolean not null default false,
  last_read_at timestamptz,
  primary key (pair_id, user_id)
);
create index pair_members_user_idx on public.pair_members (user_id) where can_view;

-- Per-pair preferences, private to that member.
create table public.member_settings (
  pair_id uuid not null,
  user_id uuid not null,
  notifications_enabled boolean not null default true,
  digest_time_override time check (extract(second from digest_time_override) = 0),
  muted_until timestamptz,
  primary key (pair_id, user_id),
  foreign key (pair_id, user_id) references public.pair_members (pair_id, user_id) on delete cascade
);

-- Phase 2. Written only by server functions.
create table public.talk_requests (
  id uuid primary key default gen_random_uuid(),
  pair_id uuid not null references public.pairs (id) on delete cascade,
  sender_id uuid not null,
  recipient_id uuid not null,
  topic_tag text check (char_length(topic_tag) <= 40),
  urgency public.talk_urgency not null,
  note text check (char_length(note) <= 280),
  proposed_slots timestamptz[] not null default '{}' check (cardinality(proposed_slots) <= 5),
  status public.talk_request_status not null default 'open',
  response_type public.talk_response_type,
  chosen_slot timestamptz,
  need_time_hours int check (need_time_hours in (24, 48)),
  follow_up_at timestamptz,
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  check (sender_id <> recipient_id)
);
-- "Max one open request per pair"; a request the receiver deferred with
-- "need time" is still outstanding.
create unique index talk_requests_one_open_per_pair
  on public.talk_requests (pair_id) where status in ('open', 'need_time');

-- Phase 3. Immutable once sent.
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  pair_id uuid not null references public.pairs (id) on delete cascade,
  sender_id uuid not null default auth.uid(),
  type public.message_type not null default 'text',
  body text,
  pause_minutes int,
  talk_request_id uuid references public.talk_requests (id) on delete set null,
  created_at timestamptz not null default now(),
  check (
    (type = 'text' and char_length(body) between 1 and 4000 and pause_minutes is null)
    or (type = 'pause' and pause_minutes = 20 and body is null)
    or (type = 'resume' and body is null and pause_minutes is null)
    or type = 'system'
  )
);
create index messages_pair_created_idx on public.messages (pair_id, created_at desc);

-- Phase 4. Queued until the recipient's digest time; the recipient cannot
-- read a note before it is delivered.
create table public.mailbox_notes (
  id uuid primary key default gen_random_uuid(),
  pair_id uuid not null references public.pairs (id) on delete cascade,
  sender_id uuid not null default auth.uid(),
  recipient_id uuid not null,
  body text not null check (char_length(body) between 1 and 2000),
  status public.mailbox_note_status not null default 'queued',
  deliver_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz not null default now(),
  check (sender_id <> recipient_id),
  check ((status = 'delivered') = (delivered_at is not null))
);
create index mailbox_notes_recipient_idx on public.mailbox_notes (recipient_id, status, delivered_at desc);
create index mailbox_notes_due_idx on public.mailbox_notes (deliver_at) where status = 'queued';

-- Server-only. Stored by hash so the database never holds a redeemable code.
create table private.invites (
  id uuid primary key default gen_random_uuid(),
  code_hash text not null unique,
  created_by uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  used_by uuid,
  used_at timestamptz,
  pair_id uuid references public.pairs (id) on delete set null
);
create index invites_open_by_creator_idx on private.invites (created_by) where used_at is null;

create table private.invite_redeem_failures (
  user_id uuid not null,
  failed_at timestamptz not null default now()
);
create index invite_redeem_failures_idx on private.invite_redeem_failures (user_id, failed_at);

-- ===================================================================== helpers

create function private.can_view_pair(p_pair_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.pair_members m
    where m.pair_id = p_pair_id and m.user_id = (select auth.uid()) and m.can_view
  );
$$;

create function private.is_active_member(p_pair_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.pair_members m
    join public.pairs p on p.id = m.pair_id
    where m.pair_id = p_pair_id and m.user_id = (select auth.uid()) and m.can_view and p.status = 'active'
  );
$$;

-- True if p_user_id is the caller's partner in the pair.
create function private.is_partner(p_pair_id uuid, p_user_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select p_user_id <> (select auth.uid()) and exists (
    select 1 from public.pair_members m where m.pair_id = p_pair_id and m.user_id = p_user_id
  );
$$;

create function private.hash_code(p_code text) returns text
language sql immutable set search_path = '' as $$
  select encode(extensions.digest(p_code, 'sha256'), 'hex');
$$;

create function private.active_pair_count(p_user_id uuid) returns int
language sql stable set search_path = '' as $$
  select count(*)::int from public.pair_members m
  join public.pairs p on p.id = m.pair_id
  where m.user_id = p_user_id and p.status = 'active';
$$;

-- ==================================================================== triggers

create function private.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_touch_updated_at before update on public.profiles
  for each row execute function private.touch_updated_at();

-- Partners can't read each other's profiles, so the display name is copied
-- into each active pair.
create function private.sync_display_name() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.pair_members m set display_name = new.display_name
  from public.pairs p
  where p.id = m.pair_id and p.status = 'active' and m.user_id = new.id;
  return new;
end;
$$;

create trigger profiles_sync_display_name after update of display_name on public.profiles
  for each row when (old.display_name is distinct from new.display_name)
  execute function private.sync_display_name();

-- Read receipts are mutual: last_read_at is stored only while both members
-- have them on, always with server time, and turning them off clears both
-- members' read positions.
create function private.enforce_read_receipts() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not new.read_receipts then
    new.last_read_at := null;
    if old.read_receipts then
      update public.pair_members set last_read_at = null
      where pair_id = new.pair_id and user_id <> new.user_id and last_read_at is not null;
    end if;
  elsif new.last_read_at is distinct from old.last_read_at and new.last_read_at is not null then
    if not exists (
      select 1 from public.pair_members
      where pair_id = new.pair_id and user_id <> new.user_id and read_receipts
    ) then
      raise exception 'Read receipts are shown only while you both have them on.'
        using errcode = 'P0001', hint = 'receipts_not_mutual';
    end if;
    new.last_read_at := now();
  end if;
  return new;
end;
$$;

create trigger pair_members_enforce_read_receipts before update on public.pair_members
  for each row execute function private.enforce_read_receipts();

-- ======================================================== grants and policies

alter table public.profiles enable row level security;
alter table public.pairs enable row level security;
alter table public.pair_members enable row level security;
alter table public.member_settings enable row level security;
alter table public.talk_requests enable row level security;
alter table public.messages enable row level security;
alter table public.mailbox_notes enable row level security;
alter table private.invites enable row level security;
alter table private.invite_redeem_failures enable row level security;

-- Supabase grants everything to anon/authenticated by default. Start from
-- nothing and grant only what each table needs, column by column where
-- clients must not choose a value (ids, senders, statuses, timestamps).
revoke all on all tables in schema public from anon, authenticated;
revoke all on all tables in schema private from anon, authenticated;

-- profiles
grant select, insert (id, display_name, timezone, digest_time),
  update (display_name, timezone, digest_time) on public.profiles to authenticated;

create policy "Owner reads own profile" on public.profiles
  for select to authenticated using (id = (select auth.uid()));
create policy "Owner creates own profile" on public.profiles
  for insert to authenticated with check (id = (select auth.uid()));
create policy "Owner updates own profile" on public.profiles
  for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- pairs: read-only to clients.
grant select on public.pairs to authenticated;

create policy "Members read their pairs" on public.pairs
  for select to authenticated using (private.can_view_pair(id));

-- pair_members: clients may only toggle their own read receipts.
grant select, update (read_receipts, last_read_at) on public.pair_members to authenticated;

create policy "Members read their pair's members" on public.pair_members
  for select to authenticated using (private.can_view_pair(pair_id));
create policy "Active members update their own receipts" on public.pair_members
  for update to authenticated
  using (user_id = (select auth.uid()) and private.is_active_member(pair_id))
  with check (user_id = (select auth.uid()));

-- member_settings
grant select,
  insert (pair_id, user_id, notifications_enabled, digest_time_override, muted_until),
  update (notifications_enabled, digest_time_override, muted_until)
  on public.member_settings to authenticated;

create policy "Member reads own settings" on public.member_settings
  for select to authenticated using (user_id = (select auth.uid()) and private.can_view_pair(pair_id));
create policy "Active member creates own settings" on public.member_settings
  for insert to authenticated with check (user_id = (select auth.uid()) and private.is_active_member(pair_id));
create policy "Active member updates own settings" on public.member_settings
  for update to authenticated
  using (user_id = (select auth.uid()) and private.is_active_member(pair_id))
  with check (user_id = (select auth.uid()));

-- talk_requests: server-owned state machine.
grant select on public.talk_requests to authenticated;

create policy "Members read talk requests" on public.talk_requests
  for select to authenticated using (private.can_view_pair(pair_id));

-- messages: sender_id and created_at come from defaults.
grant select, insert (pair_id, type, body, pause_minutes, talk_request_id) on public.messages to authenticated;

create policy "Members read messages" on public.messages
  for select to authenticated using (private.can_view_pair(pair_id));
create policy "Active members send messages" on public.messages
  for insert to authenticated
  with check (sender_id = (select auth.uid()) and type <> 'system' and private.is_active_member(pair_id));

-- mailbox_notes: sender_id, status and timestamps come from defaults or the
-- delivery job.
grant select, insert (pair_id, recipient_id, body), delete on public.mailbox_notes to authenticated;

create policy "Sender, or recipient once delivered, reads a note" on public.mailbox_notes
  for select to authenticated using (
    private.can_view_pair(pair_id)
    and (sender_id = (select auth.uid()) or (recipient_id = (select auth.uid()) and status = 'delivered'))
  );
create policy "Active members queue notes for their partner" on public.mailbox_notes
  for insert to authenticated with check (
    sender_id = (select auth.uid())
    and status = 'queued'
    and private.is_active_member(pair_id)
    and private.is_partner(pair_id, recipient_id)
  );
create policy "Sender unsends a queued note" on public.mailbox_notes
  for delete to authenticated using (
    sender_id = (select auth.uid()) and status = 'queued' and private.is_active_member(pair_id)
  );

-- ======================================================================== RPCs

-- Returns {"code": "XXXX-XXXX", "expires_at": "..."}. The plaintext code is
-- returned once and never stored.
create function public.create_invite() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  -- 32 symbols without 0/O/1/I; 256 is a multiple of 32, so `byte & 31` is unbiased.
  v_alphabet constant text := '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  v_bytes bytea;
  v_code text;
  v_expires timestamptz := now() + interval '24 hours';
begin
  if v_uid is null then
    raise exception 'Sign in first.' using errcode = '28000';
  end if;
  if not exists (select 1 from public.profiles where id = v_uid) then
    raise exception 'Set up your profile first.' using errcode = 'P0001', hint = 'profile_required';
  end if;
  if (
    select count(*) from private.invites i
    where i.created_by = v_uid and i.used_at is null and i.expires_at > now()
  ) >= 3 then
    raise exception 'You already have 3 open invite codes. Wait for one to be used or expire.'
      using errcode = 'P0001', hint = 'too_many_invites';
  end if;

  loop
    v_bytes := extensions.gen_random_bytes(8);
    v_code := '';
    for i in 0..7 loop
      v_code := v_code || substr(v_alphabet, (get_byte(v_bytes, i) & 31) + 1, 1);
    end loop;
    begin
      insert into private.invites (code_hash, created_by, expires_at)
      values (private.hash_code(v_code), v_uid, v_expires);
      exit;
    exception when unique_violation then
      -- Astronomically unlikely; draw again.
    end;
  end loop;

  return jsonb_build_object('code', substr(v_code, 1, 4) || '-' || substr(v_code, 5, 4), 'expires_at', v_expires);
end;
$$;

-- Returns the new pair id, or null when the code is unknown, used or expired.
-- (Those failures return instead of raising so the failure record commits;
-- after 10 in an hour the caller is throttled.)
create function public.redeem_invite(p_code text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_code text := upper(regexp_replace(coalesce(p_code, ''), '[\s-]', '', 'g'));
  v_invite private.invites;
  v_my_name text;
  v_inviter_name text;
  v_pair_id uuid;
begin
  if v_uid is null then
    raise exception 'Sign in first.' using errcode = '28000';
  end if;
  if length(v_code) <> 8 then
    raise exception 'Invite codes are 8 characters.' using errcode = '22023', hint = 'malformed_code';
  end if;
  if (
    select count(*) from private.invite_redeem_failures f
    where f.user_id = v_uid and f.failed_at > now() - interval '1 hour'
  ) >= 10 then
    raise exception 'Too many attempts. Try again in an hour.' using errcode = 'P0001', hint = 'rate_limited';
  end if;

  select * into v_invite from private.invites i where i.code_hash = private.hash_code(v_code) for update;
  if not found or v_invite.used_at is not null or v_invite.expires_at <= now() then
    insert into private.invite_redeem_failures (user_id) values (v_uid);
    return null;
  end if;
  if v_invite.created_by = v_uid then
    raise exception 'You can''t redeem your own invite code.' using errcode = 'P0001', hint = 'own_code';
  end if;

  select display_name into v_my_name from public.profiles where id = v_uid;
  if not found then
    raise exception 'Set up your profile first.' using errcode = 'P0001', hint = 'profile_required';
  end if;
  select display_name into v_inviter_name from public.profiles where id = v_invite.created_by;
  if not found then
    insert into private.invite_redeem_failures (user_id) values (v_uid);
    return null;
  end if;

  if private.active_pair_count(v_uid) >= 10 then
    raise exception 'You can have at most 10 active pairs.' using errcode = 'P0001', hint = 'pair_limit';
  end if;
  if private.active_pair_count(v_invite.created_by) >= 10 then
    raise exception 'This person cannot accept more pairs right now.' using errcode = 'P0001', hint = 'pair_limit';
  end if;

  begin
    insert into public.pairs (pair_key)
    values (least(v_uid::text, v_invite.created_by::text) || '_' || greatest(v_uid::text, v_invite.created_by::text))
    returning id into v_pair_id;
  exception when unique_violation then
    raise exception 'You''re already paired with this person.' using errcode = 'P0001', hint = 'already_paired';
  end;

  insert into public.pair_members (pair_id, user_id, display_name)
  values (v_pair_id, v_invite.created_by, v_inviter_name), (v_pair_id, v_uid, v_my_name);
  update private.invites set used_by = v_uid, used_at = now(), pair_id = v_pair_id where id = v_invite.id;
  return v_pair_id;
end;
$$;

-- Active pair: ends it for both. The caller loses access; the partner keeps
-- read-only history. Pending state (open talk request, pause, queued notes,
-- settings) is cleared.
-- Already-ended pair: the remaining member removes it from their own view.
create function public.leave_pair(p_pair_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_status public.pair_status;
begin
  select p.status into v_status
  from public.pairs p
  join public.pair_members m on m.pair_id = p.id
  where p.id = p_pair_id and m.user_id = v_uid and m.can_view
  for update of p;
  -- Same error whether the pair is missing or not ours: don't leak existence.
  if not found then
    raise exception 'Pair not found.' using errcode = 'P0002', hint = 'pair_not_found';
  end if;

  update public.pair_members set can_view = false where pair_id = p_pair_id and user_id = v_uid;
  if v_status = 'ended' then
    return;
  end if;

  update public.pairs
  set status = 'ended', ended_at = now(), ended_by = v_uid, paused_by = null, paused_until = null
  where id = p_pair_id;
  update public.talk_requests set status = 'cancelled'
  where pair_id = p_pair_id and status in ('open', 'need_time');
  delete from public.mailbox_notes where pair_id = p_pair_id and status = 'queued';
  delete from public.member_settings where pair_id = p_pair_id;
end;
$$;

-- Leaves every pair, then deletes the auth user (profile and invites
-- cascade). Messages already sent stay in partners' read-only history.
create function public.delete_account() returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_pair_id uuid;
begin
  if v_uid is null then
    raise exception 'Sign in first.' using errcode = '28000';
  end if;
  -- Require a sign-in within the last 10 minutes (the JWT's amr claim records
  -- when each method was used), so a session left open can't delete the account.
  if coalesce((
    select max((a ->> 'timestamp')::bigint)
    from jsonb_array_elements(coalesce(auth.jwt() -> 'amr', '[]'::jsonb)) a
  ), 0) < extract(epoch from now() - interval '10 minutes') then
    raise exception 'Please sign in again to delete your account.' using errcode = 'P0001', hint = 'reauth_required';
  end if;
  for v_pair_id in
    select m.pair_id from public.pair_members m where m.user_id = v_uid and m.can_view
  loop
    perform public.leave_pair(v_pair_id);
  end loop;
  delete from private.invite_redeem_failures where user_id = v_uid;
  delete from auth.users where id = v_uid;
end;
$$;

-- ============================================================ function grants

-- New functions are executable by PUBLIC, and Supabase's default privileges
-- also grant anon. Revoke everything, then grant only what signed-in clients
-- need: the RPCs, plus the helpers that RLS policies and CHECK constraints
-- evaluate as the calling role. Later migrations must do the same.
revoke execute on all functions in schema public, private from public, anon, authenticated;

grant execute on function public.create_invite(), public.redeem_invite(text),
  public.leave_pair(uuid), public.delete_account() to authenticated;
grant execute on function private.can_view_pair(uuid), private.is_active_member(uuid),
  private.is_partner(uuid, uuid), private.is_valid_timezone(text) to authenticated;

-- =================================================================== realtime

-- Realtime applies the same RLS policies before delivering a change.
alter publication supabase_realtime add table
  public.profiles, public.pairs, public.pair_members, public.talk_requests, public.messages, public.mailbox_notes;
