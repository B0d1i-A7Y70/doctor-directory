import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Safe Supabase configuration & initialization.
///
/// Pass credentials at build/run time without hardcoding secrets:
/// `flutter run --dart-define-from-file=.env`
/// or `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool _initialized = false;

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
  static bool get isInitialized => _initialized;

  static SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  /// Initializes Supabase safely. Never throws so app startup cannot crash
  /// if `.env` / `--dart-define` values are omitted in local UI-only runs.
  static Future<void> initialize() async {
    if (_initialized) return;
    if (!isConfigured) {
      debugPrint(
        '[SupabaseConfig] SUPABASE_URL or SUPABASE_ANON_KEY not provided. '
        'Running in local fallback mode. Pass --dart-define-from-file=.env to enable Supabase.',
      );
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      _initialized = true;
      debugPrint('[SupabaseConfig] Supabase initialized successfully.');
    } catch (e, stack) {
      debugPrint('[SupabaseConfig] Failed to initialize Supabase: $e');
      debugPrint('$stack');
      _initialized = false;
    }
  }
}
