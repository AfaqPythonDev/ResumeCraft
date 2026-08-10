/// Supabase Configuration Constants
/// Public anon key and URL for client-side authentication with Row Level Security (RLS).
class EnvConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://oflrbpnttljgzkbgebtv.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9mbHJicG50dGxqZ3prYmdlYnR2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODYzNzA1OTMsImV4cCI6MjEwMTk0NjU5M30.ltCti-V-VvvpxSWuFF9l5Ozhb-d2tpiQW8Ri1oxbsbE',
  );
}

