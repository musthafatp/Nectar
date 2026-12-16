/// Compile-time environment values for Supabase.
///
/// Override at build time if switching projects:
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://kstoiaoxrzaouwexxblk.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_hjMyOqdKnY1tGFkrz0LwQA_2t-8kltF',
  );
}
