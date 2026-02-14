import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'env.dart';

/// Supabase configuration and client access
class SupabaseConfig {
  static bool _initialized = false;

  /// Initialize Supabase - call this in main.dart before runApp()
  static Future<void> initialize() async {
    if (_initialized) return;

    if (Env.supabaseUrl.isEmpty || Env.supabaseAnonKey.isEmpty) {
      debugPrint('⚠️ Supabase not configured - running in offline mode');
      debugPrint('   Please fill in SUPABASE_URL and SUPABASE_ANON_KEY in .env file');
      return;
    }

    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        anonKey: Env.supabaseAnonKey,
      );
      _initialized = true;
      debugPrint('✅ Supabase initialized successfully');
    } catch (e) {
      debugPrint('❌ Supabase initialization failed: $e');
      // Don't rethrow - allow app to run in offline mode
    }
  }

  /// Get Supabase client instance
  static SupabaseClient get client {
    if (!_initialized) {
      throw Exception(
        'Supabase not initialized. Call SupabaseConfig.initialize() first, '
        'or check if .env file has valid SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  /// Check if Supabase is available
  static bool get isAvailable => _initialized;

  /// Get current authenticated user (null if not logged in or not initialized)
  static User? get currentUser {
    if (!_initialized) return null;
    return Supabase.instance.client.auth.currentUser;
  }

  /// Get current session
  static Session? get currentSession {
    if (!_initialized) return null;
    return Supabase.instance.client.auth.currentSession;
  }

  /// Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;

  /// Listen to auth state changes
  static Stream<AuthState>? get onAuthStateChange {
    if (!_initialized) return null;
    return Supabase.instance.client.auth.onAuthStateChange;
  }
}

