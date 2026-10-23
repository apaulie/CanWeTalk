-- create_invite, redeem_invite, leave_pair, delete_account and triggers.
begin;
\ir helpers.inc
select no_plan();

select tests.seed_users();

create temp table codes (name text primary key, code text);
grant all on codes to authenticated;

-- =============================================================== create_invite

select tests.act_as_anon();
select throws_ok($$ select public.create_invite() $$, '42501', null, 'anonymous clients cannot create invites');

select tests.act_as(tests.u('erin'));
select throws_ok($$ select public.create_invite() $$, 'P0001', 'Set up your profile first.', 'creating an invite requires a profile');

select tests.act_as(tests.u('alice'));
insert into codes select 'a1', public.create_invite()->>'code';
select matches((select code from codes where name = 'a1'), '^[2-9A-HJ-NP-Z]{4}-[2-9A-HJ-NP-Z]{4}$', 'codes look like XXXX-XXXX');

select tests.as_admin();
select is((select count(*) from private.invites where code_hash = replace((select code from codes where name = 'a1'), '-', '')), 0::bigint,
  'the plaintext code is not stored');
select ok((select expires_at between now() + interval '23 hours 59 minutes' and now() + interval '24 hours 1 minute'
           from private.invites where created_by = tests.u('alice')), 'invites expire after 24 hours');

select tests.act_as(tests.u('alice'));
insert into codes select 'a2', public.create_invite()->>'code';
insert into codes select 'a3', public.create_invite()->>'code';
select throws_ok($$ select public.create_invite() $$, 'P0001', null, 'at most 3 open invites per user');

-- =============================================================== redeem_invite

select tests.act_as(tests.u('alice'));
select throws_ok(format('select public.redeem_invite(%L)', (select code from codes where name = 'a1')),
  'P0001', 'You can''t redeem your own invite code.', 'cannot redeem your own code');

select tests.act_as(tests.u('erin'));
select throws_ok(format('select public.redeem_invite(%L)', (select code from codes where name = 'a1')),
  'P0001', 'Set up your profile first.', 'redeeming requires a profile');

select tests.act_as(tests.u('bob'));
select throws_ok($$ select public.redeem_invite('ABC') $$, '22023', null, 'malformed codes are rejected');
select is(public.redeem_invite('ZZZZ-ZZZZ'), null, 'an unknown code returns null');

-- Sloppy input: lowercase, space instead of dash.
create temp table result as
  select public.redeem_invite(lower(replace((select code from codes where name = 'a1'), '-', ' '))) as pair_id;
grant all on result to authenticated;
select isnt((select pair_id from result), null, 'bob redeems alice''s code (case and separator insensitive)');

select is((select count(*) from public.pair_members where pair_id = (select pair_id from result)), 2::bigint,
  'the new pair has both members');
select results_eq($$ select display_name from public.pair_members where pair_id = (select pair_id from result) order by display_name $$,
  $$ values ('Alice'), ('Bob') $$, 'display names are copied from profiles');
select is((select status::text from public.pairs where id = (select pair_id from result)), 'active', 'the pair is active');

select tests.act_as(tests.u('carol'));
select is(public.redeem_invite((select code from codes where name = 'a1')), null, 'a used code cannot be redeemed again');
select is_empty($$ select 1 from public.pairs $$, 'and carol was not added to anything');

select tests.act_as(tests.u('bob'));
select throws_ok(format('select public.redeem_invite(%L)', (select code from codes where name = 'a2')),
  'P0001', 'You''re already paired with this person.', 'no second active pair between the same two people');

select tests.as_admin();
update private.invites set expires_at = now() - interval '1 second'
where code_hash = private.hash_code(replace((select code from codes where name = 'a3'), '-', ''));
select tests.act_as(tests.u('carol'));
select is(public.redeem_invite((select code from codes where name = 'a3')), null, 'an expired code cannot be redeemed');

-- Rate limiting: carol has 3 failures so far (used, expired, ...); add more.
select tests.act_as(tests.u('dave'));
select public.redeem_invite('ZZZZ-ZZZ' || n) from generate_series(2, 9) n;
select public.redeem_invite('ZZZZ-ZZYY'), public.redeem_invite('ZZZZ-ZZYX');
select throws_ok($$ select public.redeem_invite('ZZZZ-ZZXX') $$, 'P0001', 'Too many attempts. Try again in an hour.',
  'ten failed guesses in an hour locks redemption');
select tests.as_admin();
select is((select count(*) from private.invite_redeem_failures where user_id = tests.u('dave')), 10::bigint,
  'failed guesses are recorded even though the call returns normally');

-- ================================================================== leave_pair

-- Set up pending state in the alice+bob pair.
select tests.as_admin();
insert into public.talk_requests (pair_id, sender_id, recipient_id, urgency, expires_at)
values ((select pair_id from result), tests.u('alice'), tests.u('bob'), 'today', now() + interval '1 day');
insert into public.mailbox_notes (pair_id, sender_id, recipient_id, body) values ((select pair_id from result), tests.u('alice'), tests.u('bob'), 'q');
insert into public.mailbox_notes (pair_id, sender_id, recipient_id, body, status, delivered_at)
values ((select pair_id from result), tests.u('alice'), tests.u('bob'), 'd', 'delivered', now());
insert into public.member_settings (pair_id, user_id) values ((select pair_id from result), tests.u('alice'));
update public.pairs set paused_by = tests.u('alice'), paused_until = now() + interval '20 minutes' where id = (select pair_id from result);

select tests.act_as(tests.u('carol'));
select throws_ok(format('select public.leave_pair(%L)', (select pair_id from result)),
  'P0002', 'Pair not found.', 'an outsider cannot leave (or probe) someone else''s pair');
select throws_ok($$ select public.leave_pair(gen_random_uuid()) $$, 'P0002', 'Pair not found.', 'unknown pairs look the same');

select tests.act_as(tests.u('bob'));
select lives_ok(format('select public.leave_pair(%L)', (select pair_id from result)), 'a member leaves unilaterally');

select tests.as_admin();
select is((select status::text from public.pairs where id = (select pair_id from result)), 'ended', 'the pair is ended');
select is((select ended_by from public.pairs where id = (select pair_id from result)), tests.u('bob'), 'ended_by records who left');
select is((select paused_until from public.pairs where id = (select pair_id from result)), null, 'any pause is cleared');
select results_eq($$ select user_id, can_view from public.pair_members where pair_id = (select pair_id from result) order by display_name $$,
  $$ values (tests.u('alice'), true), (tests.u('bob'), false) $$, 'the leaver loses access; the partner keeps it');
select is((select status::text from public.talk_requests where pair_id = (select pair_id from result)), 'cancelled', 'the open talk request is cancelled');
select results_eq($$ select body from public.mailbox_notes where pair_id = (select pair_id from result) $$, $$ values ('d') $$,
  'undelivered notes are discarded, delivered ones kept');
select is_empty($$ select 1 from public.member_settings where pair_id = (select pair_id from result) $$, 'per-pair settings are removed');

select tests.act_as(tests.u('bob'));
select throws_ok(format('select public.leave_pair(%L)', (select pair_id from result)), 'P0002', null, 'leaving twice fails');

select tests.act_as(tests.u('alice'));
select lives_ok(format('select public.leave_pair(%L)', (select pair_id from result)), 'the remaining member removes the ended pair from view');
select is_empty($$ select 1 from public.pairs $$, 'after which it is gone from their list');

-- Same two people can pair again, with a fresh pair.
select tests.act_as(tests.u('bob'));
insert into codes select 'b1', public.create_invite()->>'code';
select tests.act_as(tests.u('alice'));
select isnt(public.redeem_invite((select code from codes where name = 'b1')), (select pair_id from result),
  'the same two people can pair again as a new pair');

-- ================================================================ name sync

select tests.act_as(tests.u('bob'));
update public.profiles set display_name = 'Robert' where id = tests.u('bob');
select tests.act_as(tests.u('alice'));
select is((select display_name from public.pair_members m join public.pairs p on p.id = m.pair_id
           where p.status = 'active' and m.user_id = tests.u('bob')), 'Robert', 'display name changes reach active pairs');

-- ============================================================= delete_account

select tests.act_as(tests.u('carol'));
insert into codes select 'c1', public.create_invite()->>'code';
select tests.act_as(tests.u('bob'));
select public.redeem_invite((select code from codes where name = 'c1'));
insert into codes select 'b2', public.create_invite()->>'code';

select tests.act_as(tests.u('bob'), '1 hour');
select throws_ok($$ select public.delete_account() $$, 'P0001', 'Please sign in again to delete your account.',
  'deleting an account requires a recent sign-in');
select tests.as_admin();
select is((select count(*) from auth.users where id = tests.u('bob')), 1::bigint, 'and nothing is deleted without one');

select tests.act_as(tests.u('bob'));
select lives_ok($$ select public.delete_account() $$, 'a user deletes their account');

select tests.as_admin();
select is((select count(*) from auth.users where id = tests.u('bob')), 0::bigint, 'the auth user is gone');
select is((select count(*) from public.profiles where id = tests.u('bob')), 0::bigint, 'the profile is gone');
select is((select count(*) from private.invites where created_by = tests.u('bob')), 0::bigint, 'their invites are gone');
select is((select count(*) from public.pairs p join public.pair_members m on m.pair_id = p.id
           where m.user_id = tests.u('bob') and p.status = 'active'), 0::bigint, 'every pair they were in is ended');
select is((select count(*) from public.pair_members where user_id = tests.u('bob') and can_view), 0::bigint,
  'and they can view none of them');

select tests.act_as(tests.u('carol'));
select is((select status::text from public.pairs), 'ended', 'their partner sees the pair as ended, history intact');

select * from finish();
rollback;
