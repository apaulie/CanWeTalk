import 'package:supabase_flutter/supabase_flutter.dart';

// Defaults point at the local stack (`supabase start`); its publishable key
// is the same fixed value on every machine. For a real project build with
//   --dart-define=SUPABASE_URL=https://<ref>.supabase.co
//   --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
// (Publishable keys are meant to ship in clients; RLS protects the data.)
const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'http://127.0.0.1:54321',
);

const _publishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH',
);

Future<void> initSupabase() {
  return Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _publishableKey,
  );
}
