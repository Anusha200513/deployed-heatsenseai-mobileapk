import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration - loads from .env file
/// NEVER hardcode API keys - always use this class
class Env {
  /// Track if dotenv loaded successfully
  static bool _isLoaded = false;
  
  /// Call this after dotenv.load() succeeds
  static void markAsLoaded() => _isLoaded = true;
  
  /// Safe getter that returns empty string if dotenv not loaded
  static String _getEnv(String key, [String defaultValue = '']) {
    if (!_isLoaded) return defaultValue;
    try {
      return dotenv.env[key] ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }
  
  static String get supabaseUrl => _getEnv('SUPABASE_URL');
  static String get supabaseAnonKey => _getEnv('SUPABASE_ANON_KEY');
  static String get openWeatherApiKey => _getEnv('OPENWEATHER_API_KEY');
  static String get groqApiKey => _getEnv('GROQ_API_KEY');
  static String get defaultCity => _getEnv('DEFAULT_CITY', 'Delhi');

  /// Check if all required environment variables are set
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty &&
        supabaseAnonKey.isNotEmpty &&
        openWeatherApiKey.isNotEmpty;
  }

  /// Check if Groq AI is configured
  static bool get isGroqConfigured => groqApiKey.isNotEmpty;

  /// Debug: Print configuration status (without exposing keys)
  /// Only prints in debug mode using debugPrint
  static void printStatus() {
    debugPrint('╔══════════════════════════════════════════════════════════╗');
    debugPrint('║         🔧 HeatSense AI - Environment Status             ║');
    debugPrint('╠══════════════════════════════════════════════════════════╣');
    debugPrint('║ Supabase URL:    ${supabaseUrl.isNotEmpty ? "✅ Configured" : "❌ MISSING"}${" " * 26}║');
    debugPrint('║ Supabase Key:    ${supabaseAnonKey.isNotEmpty ? "✅ Configured" : "❌ MISSING"}${" " * 26}║');
    debugPrint('║ OpenWeather API: ${openWeatherApiKey.isNotEmpty ? "✅ Configured" : "❌ MISSING"}${" " * 26}║');
    debugPrint('║ Groq AI API:     ${groqApiKey.isNotEmpty ? "✅ Configured" : "⚠️  Optional (fallback available)"}${groqApiKey.isNotEmpty ? " " * 26 : ""}║');
    debugPrint('║ Default City:    $defaultCity${" " * (40 - defaultCity.length)}║');
    debugPrint('╠══════════════════════════════════════════════════════════╣');
    
    if (isConfigured) {
      debugPrint('║ ✅ All required services configured - Ready for testing! ║');
    } else {
      debugPrint('║ ⚠️  Missing required keys - Check your .env file!        ║');
    }
    debugPrint('╚══════════════════════════════════════════════════════════╝');
  }
}

