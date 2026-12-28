# CanWeTalk

Low-pressure communication for couples. The sender can signal that something
matters; the receiver always controls how and when they respond.

## At a glance

- **The problem:** when one partner needs to talk about something hard, a sudden "we need to talk"
  can feel like pressure. CanWeTalk lets the sender say it matters while the receiver picks the
  how and the when.
- **What works today (Phase 1):**
  - Email and password sign-in and password reset; Google and Apple sign-in are wired up for production.
  - Profile setup with display name and time zone.
  - Pairing with a partner through a one-time invite code (hashed in the database, expires after
    24 hours, rate-limited against guessing).
  - A pair page with opt-in read receipts, leaving a pair (the partner keeps read-only history),
    and account deletion that requires a recent sign-in.
- **Designed but not built in the app yet:** talk requests with proposed times and a "need time"
  option (Phase 2), messages with a 20-minute pause (Phase 3), and a mailbox of notes delivered
  in a daily digest (Phase 4). Their tables, rules and tests are already in the database schema;
  see `docs/schema.md`.
- **What it shows:** a security-first Supabase design (row-level security on every table,
  column-level grants, server-side RPCs for every membership change), pgTAP tests for the access
  rules, and a Flutter web app built with Riverpod, go_router and freezed.
- **Next:** build the Phase 2 talk-request screens on top of the existing schema.

## Screenshots

<p>
  <img src="docs/screenshots/sign-in.png" width="250" alt="Sign-in screen">
  <img src="docs/screenshots/pairs.png" width="250" alt="Your pairs, with one partner paired">
  <img src="docs/screenshots/invite.png" width="250" alt="Invite someone with a one-time code">
</p>

Phase 1 screens on a phone-sized window, with made-up demo accounts on the local stack.

- `app/`: Flutter web app (Riverpod, go_router, freezed, supabase_flutter)
- `supabase/migrations/`: schema, row level security and RPCs
- `supabase/tests/database/`: pgTAP tests for RLS and RPCs
- `docs/schema.md`: database schema and access model
- `deploy/Caddyfile`: config for self-hosting the web build

## Prerequisites

Flutter (stable), Docker, and [mise](https://mise.jdx.dev) (pins the
Supabase CLI via `mise.toml`; or install the CLI yourself).

```bash
mise install
(cd app && flutter pub get && dart run build_runner build)
```

## Run locally

```bash
mise exec -- supabase start          # Postgres, Auth, REST, Realtime in Docker
cd app && flutter run -d chrome --web-port 3000
```

The app defaults to the local stack, so no configuration is needed.

- Studio (database UI): http://127.0.0.1:54323
- Mailpit (sign-up and password-reset emails): http://127.0.0.1:54324

Google and Apple sign-in are disabled locally; use email and password.

## Tests

```bash
mise exec -- supabase db reset       # reapply migrations from scratch
mise exec -- supabase test db        # RLS and RPC tests
(cd app && dart format --set-exit-if-changed .)   # formatter check, page width 100
(cd app && flutter analyze)
```

The code style rules are in `CLAUDE.md`. Run `dart format .` in `app/` before calling a change done.

## Schema changes

Add a new file under `supabase/migrations/` (`supabase migration new <name>`)
rather than editing the applied one. Every new table or function needs
explicit grants; see the access model in `docs/schema.md`.

## Production

Build against your Supabase project:

```bash
cd app && flutter build web --release \
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

The publishable key is meant to ship in the client; RLS protects the data.
Never put the secret (service role) key in the app.

In the Supabase dashboard:

1. **Database**: `supabase link --project-ref <ref>` then `supabase db push`.
2. **Auth → URL Configuration**: set the Site URL to your domain and add it to
   the redirect URLs.
3. **Auth → Providers**: enable Google and Apple. Both use
   `https://<project-ref>.supabase.co/auth/v1/callback` as the redirect URI in
   the Google Cloud and Apple Developer consoles.
4. **Auth → Email**: keep "Confirm email" on, and configure custom SMTP before
   launch (the built-in sender is heavily rate-limited).

## Self-host the web app

1. Build (above), then copy: `rsync -av --delete build/web/ <server>:/srv/canwetalk/`
2. On the server, install Caddy and use `deploy/Caddyfile` (set your domain).
3. Expose it with Cloudflare Tunnel (`cloudflared`) so no router ports need
   opening.
