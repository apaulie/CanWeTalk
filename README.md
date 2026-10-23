# CanWeTalk
<<<<<<< HEAD
This is the repository for the CanWeTalk web application. Made as a communication app tailored to the avoidant personality trait.
=======

Low-pressure communication for couples. The sender can signal that something
matters; the receiver always controls how and when they respond.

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
(cd app && flutter analyze)
```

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
>>>>>>> db1efe3 (Initial commit)
