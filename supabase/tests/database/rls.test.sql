-- Row level security and grants. Every statement runs as a specific user via
-- tests.act_as(); tests.as_admin() bypasses RLS for setup and inspection.
begin;
\ir helpers.inc
select no_plan();

select tests.seed_users();
select tests.seed_pairs();

-- Fixture rows only the admin can create.
insert into public.talk_requests (id, pair_id, sender_id, recipient_id, urgency, expires_at)
values ('00000000-0000-0000-0000-0000000007a1', tests.p('ab'), tests.u('alice'), tests.u('bob'), 'today', now() + interval '1 day');
insert into public.mailbox_notes (id, pair_id, sender_id, recipient_id, body) values
  ('00000000-0000-0000-0000-00000000a0e1', tests.p('ab'), tests.u('alice'), tests.u('bob'), 'queued note');
insert into public.mailbox_notes (id, pair_id, sender_id, recipient_id, body, status, delivered_at) values
  ('00000000-0000-0000-0000-00000000a0e2', tests.p('ab'), tests.u('alice'), tests.u('bob'), 'delivered note', 'delivered', now());
insert into public.messages (pair_id, sender_id, body) values (tests.p('ad'), tests.u('dave'), 'old history');
insert into public.mailbox_notes (pair_id, sender_id, recipient_id, body, status, delivered_at)
values (tests.p('ad'), tests.u('dave'), tests.u('alice'), 'old note', 'delivered', now());

-- ==================================================================== profiles

select tests.act_as(tests.u('alice'));
select is((select count(*) from public.profiles), 1::bigint, 'a user sees only their own profile');
select is((select display_name from public.profiles where id = tests.u('alice')), 'Alice', 'owner reads own profile');
select is_empty($$ select 1 from public.profiles where id = tests.u('bob') $$, 'a partner cannot read your profile');

select lives_ok($$ update public.profiles set display_name = 'Ally', digest_time = '07:30' where id = tests.u('alice') $$,
  'owner updates own profile');
select throws_ok($$ update public.profiles set digest_time = '07:30:15' where id = tests.u('alice') $$,
  '23514', null, 'digest time must be whole minutes');
select throws_ok($$ update public.profiles set timezone = 'Mars/Olympus_Mons' where id = tests.u('alice') $$,
  '23514', null, 'timezone must be a real IANA zone');
select throws_ok($$ update public.profiles set display_name = '   ' where id = tests.u('alice') $$,
  '23514', null, 'display name cannot be blank');
select throws_ok($$ update public.profiles set display_name = repeat('x', 51) where id = tests.u('alice') $$,
  '23514', null, 'display name is at most 50 characters');
select throws_ok($$ update public.profiles set created_at = now() - interval '1 year' where id = tests.u('alice') $$,
  '42501', null, 'created_at is not client-writable');
select throws_ok($$ delete from public.profiles where id = tests.u('alice') $$,
  '42501', null, 'profiles cannot be deleted directly (delete_account only)');

-- Writing someone else's profile: the row is invisible, so nothing changes.
update public.profiles set display_name = 'Hacked' where id = tests.u('bob');
select throws_ok($$ insert into public.profiles (id, display_name, timezone) values (tests.u('erin'), 'Fake Erin', 'UTC') $$,
  '42501', null, 'cannot create a profile for someone else');
select tests.as_admin();
select is((select display_name from public.profiles where id = tests.u('bob')), 'Bob', 'cannot update someone else''s profile');

select tests.act_as(tests.u('erin'));
select lives_ok($$ insert into public.profiles (id, display_name, timezone) values (tests.u('erin'), 'Erin', 'Europe/Berlin') $$,
  'a user creates their own profile');

-- Regression guard: Supabase's default privileges grant anon access to new
-- objects. Nothing of ours may be reachable without signing in.
select is_empty($$
  select n.nspname || '.' || p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private') and has_function_privilege('anon', p.oid, 'execute')
$$, 'anon can execute no function in public or private');
select is_empty($$
  select table_schema || '.' || table_name from information_schema.role_table_grants
  where grantee = 'anon' and table_schema in ('public', 'private')
$$, 'anon has no table privileges in public or private');

select tests.act_as_anon();
select throws_ok($$ select * from public.profiles $$, '42501', null, 'anonymous clients cannot read profiles');
select throws_ok($$ select * from public.pairs $$, '42501', null, 'anonymous clients cannot read pairs');

-- ============================================================= private schema

select tests.act_as(tests.u('alice'));
select throws_ok($$ select * from private.invites $$, '42501', null, 'clients cannot read invites');
select throws_ok($$ insert into private.invites (code_hash, created_by, expires_at) values ('x', tests.u('alice'), now()) $$,
  '42501', null, 'clients cannot create invites directly');
select throws_ok($$ select * from private.invite_redeem_failures $$, '42501', null, 'clients cannot read rate limits');
select throws_ok($$ delete from private.invite_redeem_failures $$, '42501', null, 'clients cannot reset rate limits');

-- ======================================================================= pairs

select tests.act_as(tests.u('alice'));
select results_eq($$ select id from public.pairs $$, $$ values (tests.p('ab')) $$,
  'a member sees their active pair but not the one they left');
select is((select count(*) from public.pair_members where pair_id = tests.p('ab')), 2::bigint,
  'a member sees both members of their pair');

select tests.act_as(tests.u('carol'));
select is_empty($$ select 1 from public.pairs $$, 'an outsider sees no pairs');
select is_empty($$ select 1 from public.pairs where id = tests.p('ab') $$, 'an outsider cannot read a pair by guessing its id');
select is_empty($$ select 1 from public.pair_members where pair_id = tests.p('ab') $$, 'an outsider cannot read a pair''s members');
select is_empty($$ select 1 from public.pair_members where user_id = tests.u('alice') $$, 'an outsider cannot enumerate someone''s pairs');

-- A user trying to add themselves to someone else's pair.
select throws_ok($$ insert into public.pair_members (pair_id, user_id, display_name) values (tests.p('ab'), tests.u('carol'), 'Carol') $$,
  '42501', null, 'cannot add yourself to someone else''s pair');
select throws_ok($$ update public.pair_members set user_id = tests.u('carol') where pair_id = tests.p('ab') $$,
  '42501', null, 'cannot take over a membership row');
select throws_ok($$ insert into public.pairs (pair_key) values ('alice_carol') $$,
  '42501', null, 'cannot create pairs directly');

select tests.act_as(tests.u('alice'));
select throws_ok($$ insert into public.pair_members (pair_id, user_id, display_name) values (tests.p('ab'), tests.u('carol'), 'Carol') $$,
  '42501', null, 'a member cannot add a third person');
select throws_ok($$ update public.pair_members set can_view = true where pair_id = tests.p('ad') $$,
  '42501', null, 'cannot restore your own access to a pair you left');
select throws_ok($$ update public.pairs set status = 'ended' where id = tests.p('ab') $$,
  '42501', null, 'cannot end a pair directly (leave_pair only)');
select throws_ok($$ delete from public.pairs where id = tests.p('ab') $$, '42501', null, 'cannot delete a pair');
select throws_ok($$ update public.pair_members set display_name = 'Queen' where pair_id = tests.p('ab') and user_id = tests.u('alice') $$,
  '42501', null, 'cannot rewrite the display name copy');

-- Read receipts.
select lives_ok($$ update public.pair_members set read_receipts = true where pair_id = tests.p('ab') and user_id = tests.u('alice') $$,
  'a member turns on their own read receipts');
update public.pair_members set read_receipts = true where pair_id = tests.p('ab') and user_id = tests.u('bob');
select is((select read_receipts from public.pair_members where pair_id = tests.p('ab') and user_id = tests.u('bob')), false,
  'cannot change your partner''s read receipts');
select throws_ok($$ update public.pair_members set last_read_at = now() where pair_id = tests.p('ab') and user_id = tests.u('alice') $$,
  'P0001', 'Read receipts are shown only while you both have them on.', 'read position needs both members opted in');

select tests.act_as(tests.u('bob'));
update public.pair_members set read_receipts = true where pair_id = tests.p('ab') and user_id = tests.u('bob');
update public.pair_members set last_read_at = '2000-01-01' where pair_id = tests.p('ab') and user_id = tests.u('bob');
select ok((select last_read_at > now() - interval '1 minute' from public.pair_members
           where pair_id = tests.p('ab') and user_id = tests.u('bob')),
  'read position always uses server time');

select tests.act_as(tests.u('alice'));
update public.pair_members set read_receipts = false where pair_id = tests.p('ab') and user_id = tests.u('alice');
select is((select count(*) from public.pair_members where pair_id = tests.p('ab') and last_read_at is not null), 0::bigint,
  'turning receipts off clears both read positions');

-- ============================================================= member_settings

select tests.act_as(tests.u('alice'));
select lives_ok($$ insert into public.member_settings (pair_id, user_id, digest_time_override) values (tests.p('ab'), tests.u('alice'), '08:30') $$,
  'a member saves their own per-pair settings');
select is((select count(*) from public.member_settings), 1::bigint, 'and can read them');

select tests.act_as(tests.u('bob'));
select is_empty($$ select 1 from public.member_settings where user_id = tests.u('alice') $$, 'the partner cannot read your settings');
select throws_ok($$ insert into public.member_settings (pair_id, user_id) values (tests.p('ab'), tests.u('alice')) $$,
  '42501', null, 'the partner cannot write your settings');

select tests.act_as(tests.u('carol'));
select throws_ok($$ insert into public.member_settings (pair_id, user_id) values (tests.p('ab'), tests.u('carol')) $$,
  '42501', null, 'an outsider cannot attach settings to someone else''s pair');

-- =============================================================== talk_requests

select tests.act_as(tests.u('bob'));
select is((select count(*) from public.talk_requests), 1::bigint, 'members read talk requests');
select throws_ok($$ update public.talk_requests set status = 'chat_now' $$, '42501', null, 'clients cannot respond directly (server-owned)');

select tests.act_as(tests.u('alice'));
select throws_ok($$ insert into public.talk_requests (pair_id, sender_id, recipient_id, urgency, expires_at)
                    values (tests.p('ab'), tests.u('alice'), tests.u('bob'), 'today', now()) $$,
  '42501', null, 'clients cannot create talk requests directly');

select tests.act_as(tests.u('carol'));
select is_empty($$ select 1 from public.talk_requests $$, 'outsiders cannot read talk requests');

-- ==================================================================== messages

select tests.act_as(tests.u('alice'));
select lives_ok($$ insert into public.messages (pair_id, body) values (tests.p('ab'), 'hi') $$, 'a member sends a message');
select is((select sender_id from public.messages where pair_id = tests.p('ab')), tests.u('alice'), 'sender is always the caller');
select lives_ok($$ insert into public.messages (pair_id, type, pause_minutes) values (tests.p('ab'), 'pause', 20) $$, 'a member takes a 20 minute pause');
select lives_ok($$ insert into public.messages (pair_id, type) values (tests.p('ab'), 'resume') $$, 'and resumes');
select throws_ok($$ insert into public.messages (pair_id, type, pause_minutes) values (tests.p('ab'), 'pause', 600) $$,
  '23514', null, 'pauses are exactly 20 minutes');
select throws_ok($$ insert into public.messages (pair_id, sender_id, body) values (tests.p('ab'), tests.u('bob'), 'spoof') $$,
  '42501', null, 'cannot spoof the sender');
select throws_ok($$ insert into public.messages (pair_id, body, created_at) values (tests.p('ab'), 'x', '2000-01-01') $$,
  '42501', null, 'cannot choose created_at');
select throws_ok($$ insert into public.messages (pair_id, type, body) values (tests.p('ab'), 'system', 'x') $$,
  '42501', null, 'cannot send system messages');
select throws_ok($$ insert into public.messages (pair_id, body) values (tests.p('ab'), '') $$, '23514', null, 'empty messages are rejected');
select throws_ok($$ insert into public.messages (pair_id, body) values (tests.p('ab'), repeat('x', 4001)) $$, '23514', null, 'oversized messages are rejected');
select throws_ok($$ update public.messages set body = 'edited' $$, '42501', null, 'messages cannot be edited');
select throws_ok($$ delete from public.messages $$, '42501', null, 'messages cannot be deleted');

select tests.act_as(tests.u('bob'));
select is((select count(*) from public.messages where pair_id = tests.p('ab')), 3::bigint, 'the partner reads the messages');

select tests.act_as(tests.u('carol'));
select is_empty($$ select 1 from public.messages where pair_id = tests.p('ab') $$, 'outsiders cannot read messages');
select throws_ok($$ insert into public.messages (pair_id, body) values (tests.p('ab'), 'let me in') $$,
  '42501', null, 'outsiders cannot send messages');

-- =============================================================== mailbox_notes

-- A non-member trying to read a pair's mailbox by guessing ids.
select tests.act_as(tests.u('carol'));
select is_empty($$ select 1 from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e2' $$,
  'an outsider cannot read a delivered note by guessing its id');
select is_empty($$ select 1 from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e1' $$,
  'an outsider cannot read a queued note by guessing its id');
select is_empty($$ select 1 from public.mailbox_notes where pair_id = tests.p('ab') $$, 'an outsider cannot list a pair''s mailbox');
select is_empty($$ select 1 from public.mailbox_notes where recipient_id = tests.u('bob') $$, 'an outsider cannot query notes by recipient');
select throws_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body) values (tests.p('ab'), tests.u('bob'), 'hey') $$,
  '42501', null, 'an outsider cannot drop notes into a pair');

select tests.act_as(tests.u('bob'));
select results_eq($$ select body from public.mailbox_notes $$, $$ values ('delivered note') $$,
  'the recipient sees delivered notes but not queued ones');

select tests.act_as(tests.u('alice'));
select is((select count(*) from public.mailbox_notes where pair_id = tests.p('ab')), 2::bigint, 'the sender sees their notes, queued or delivered');

select tests.act_as(tests.u('bob'));
select lives_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body) values (tests.p('ab'), tests.u('alice'), 'later') $$,
  'a member queues a note for their partner');
select throws_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body, status) values (tests.p('ab'), tests.u('alice'), 'x', 'delivered') $$,
  '42501', null, 'cannot skip the digest queue');
select throws_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body, deliver_at) values (tests.p('ab'), tests.u('alice'), 'x', now()) $$,
  '42501', null, 'cannot choose the delivery time');
select throws_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body) values (tests.p('ab'), tests.u('carol'), 'x') $$,
  '42501', null, 'cannot address a note to someone outside the pair');
select throws_ok($$ insert into public.mailbox_notes (pair_id, sender_id, recipient_id, body) values (tests.p('ab'), tests.u('alice'), tests.u('bob'), 'x') $$,
  '42501', null, 'cannot spoof the note sender');
select throws_ok($$ update public.mailbox_notes set status = 'delivered' $$, '42501', null, 'notes cannot be updated');

-- The recipient cannot delete a note; the sender can unsend only while queued.
delete from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e2';
select tests.act_as(tests.u('alice'));
delete from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e2';
select tests.as_admin();
select is((select count(*) from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e2'), 1::bigint,
  'delivered notes cannot be deleted by either member');
select tests.act_as(tests.u('alice'));
delete from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e1';
select tests.as_admin();
select is((select count(*) from public.mailbox_notes where id = '00000000-0000-0000-0000-00000000a0e1'), 0::bigint,
  'the sender can unsend a queued note');

-- ============================================================ after leaving

-- Pair ad: alice left, dave remains.
select tests.act_as(tests.u('alice'));
select is_empty($$ select 1 from public.pairs where id = tests.p('ad') $$, 'the leaver can no longer see the pair');
select is_empty($$ select 1 from public.messages where pair_id = tests.p('ad') $$, 'the leaver loses the message history');
select is_empty($$ select 1 from public.mailbox_notes where pair_id = tests.p('ad') $$, 'the leaver loses the mailbox, even notes sent to them');
select throws_ok($$ insert into public.messages (pair_id, body) values (tests.p('ad'), 'still here?') $$,
  '42501', null, 'the leaver cannot write messages after leaving');
select throws_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body) values (tests.p('ad'), tests.u('dave'), 'x') $$,
  '42501', null, 'the leaver cannot write notes after leaving');
select throws_ok($$ insert into public.member_settings (pair_id, user_id) values (tests.p('ad'), tests.u('alice')) $$,
  '42501', null, 'the leaver cannot write settings after leaving');
update public.pair_members set read_receipts = true where pair_id = tests.p('ad') and user_id = tests.u('alice');

select tests.act_as(tests.u('dave'));
select is((select count(*) from public.messages where pair_id = tests.p('ad')), 1::bigint, 'the remaining member keeps read-only history');
select is((select status::text from public.pairs where id = tests.p('ad')), 'ended', 'and sees the pair as ended');
select throws_ok($$ insert into public.messages (pair_id, body) values (tests.p('ad'), 'come back') $$,
  '42501', null, 'the remaining member cannot write to an ended pair');
select throws_ok($$ insert into public.mailbox_notes (pair_id, recipient_id, body) values (tests.p('ad'), tests.u('alice'), 'x') $$,
  '42501', null, 'the remaining member cannot queue notes in an ended pair');
update public.pair_members set read_receipts = true where pair_id = tests.p('ad') and user_id = tests.u('dave');

select tests.as_admin();
select is((select count(*) from public.pair_members where pair_id = tests.p('ad') and read_receipts), 0::bigint,
  'nobody can change membership settings on an ended pair');

select tests.act_as(tests.u('carol'));
select is_empty($$ select 1 from public.messages where pair_id = tests.p('ad') $$, 'outsiders still see nothing of the ended pair');

select * from finish();
rollback;
