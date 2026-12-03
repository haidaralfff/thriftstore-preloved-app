import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  static const _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get url {
    final fromDotEnv = dotenv.maybeGet('SUPABASE_URL')?.trim() ?? '';
    if (fromDotEnv.isNotEmpty) return fromDotEnv;
    return _envUrl.trim();
  }

  static String get anonKey {
    final fromDotEnv = dotenv.maybeGet('SUPABASE_ANON_KEY')?.trim() ?? '';
    if (fromDotEnv.isNotEmpty) return fromDotEnv;
    return _envAnonKey.trim();
  }

  static void ensureConfigured() {
    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'Konfigurasi Supabase belum diisi. Pastikan file .env berisi '
        'SUPABASE_URL dan SUPABASE_ANON_KEY.',
      );
    }
  }
}
