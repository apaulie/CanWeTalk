-- Test helpers (not a test file itself: .inc is skipped by the runner). Loaded
-- by each test file with \ir, inside its own rolled-back
-- transaction.

create schema if not exists tests;
grant usage on schema tests to authenticated, anon;

create or replace function tests.create_user(p_id uuid, p_email text) returns uuid
language sql as $$
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password,
                          raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values (p_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', p_email, '',
          '{}', '{}', now(), now())
  returning id;
$$;

-- Run subsequent statements as this signed-in user (RLS applies).
-- p_signed_in_ago backdates the session's sign-in (the JWT amr claim).
create or replace function tests.act_as(p_id uuid, p_signed_in_ago interval default '1 minute') returns void
language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object(
    'sub', p_id,
    'role', 'authenticated',
    'amr', json_build_array(json_build_object('method', 'password',
                                              'timestamp', extract(epoch from now() - p_signed_in_ago)::bigint))
  )::text, true);
  perform set_config('role', 'authenticated', true);
end;
$$;

create or replace function tests.act_as_anon() returns void
language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
  perform set_config('role', 'anon', true);
end;
$$;

-- Back to the test runner's superuser role (RLS bypassed) for setup/inspection.
create or replace function tests.as_admin() returns void
language plpgsql as $$
begin
  perform set_config('role', 'postgres', true);
  perform set_config('request.jwt.claims', '', true);
end;
$$;

grant execute on all functions in schema tests to authenticated, anon;

-- Fixed ids so tests read naturally: tests.u('alice'), tests.p('ab').
create or replace function tests.u(p_name text) returns uuid
language sql immutable as $$
  select case p_name
    when 'alice' then '00000000-0000-0000-0000-00000000a11c'
    when 'bob'   then '00000000-0000-0000-0000-000000000b0b'
    when 'carol' then '00000000-0000-0000-0000-00000000ca01'
    when 'dave'  then '00000000-0000-0000-0000-00000000da7e'
    when 'erin'  then '00000000-0000-0000-0000-00000000e714'
  end::uuid;
$$;

create or replace function tests.p(p_name text) returns uuid
language sql immutable as $$
  select case p_name
    when 'ab' then '00000000-0000-0000-0000-0000000000ab'
    when 'ad' then '00000000-0000-0000-0000-0000000000ad'
  end::uuid;
$$;

-- Users alice, bob, carol, dave with profiles. erin has an account but no
-- profile.
create or replace function tests.seed_users() returns void
language plpgsql as $$
declare
  v_name text;
begin
  foreach v_name in array array['alice', 'bob', 'carol', 'dave', 'erin'] loop
    perform tests.create_user(tests.u(v_name), v_name || '@test.dev');
  end loop;
  foreach v_name in array array['alice', 'bob', 'carol', 'dave'] loop
    insert into public.profiles (id, display_name, timezone) values (tests.u(v_name), initcap(v_name), 'UTC');
  end loop;
end;
$$;

-- alice+bob share an active pair (ab); alice left her pair with dave (ad).
create or replace function tests.seed_pairs() returns void
language plpgsql as $$
begin
  insert into public.pairs (id, pair_key) values (tests.p('ab'), 'alice_bob');
  insert into public.pair_members (pair_id, user_id, display_name) values
    (tests.p('ab'), tests.u('alice'), 'Alice'), (tests.p('ab'), tests.u('bob'), 'Bob');

  insert into public.pairs (id, pair_key, status, ended_at, ended_by)
  values (tests.p('ad'), 'alice_dave', 'ended', now(), tests.u('alice'));
  insert into public.pair_members (pair_id, user_id, display_name, can_view) values
    (tests.p('ad'), tests.u('alice'), 'Alice', false), (tests.p('ad'), tests.u('dave'), 'Dave', true);
end;
$$;

grant execute on all functions in schema tests to authenticated, anon;
