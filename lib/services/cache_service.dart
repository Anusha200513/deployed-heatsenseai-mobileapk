import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';

/// Cache entry with timestamp for TTL validation
class CacheEntry<T> {
  final T data;
  final DateTime cachedAt;
  final Duration ttl;

  const CacheEntry({
    required this.data,
    required this.cachedAt,
    required this.ttl,
  });

  /// Check if the cache entry has expired
  bool get isExpired => DateTime.now().difference(cachedAt) > ttl;

  /// Check if the cache entry is still valid
  bool get isValid => !isExpired;

  /// Get remaining time before expiry
  Duration get remainingTime {
    final elapsed = DateTime.now().difference(cachedAt);
    final remaining = ttl - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Get age of the cache entry
  Duration get age => DateTime.now().difference(cachedAt);

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T) dataToJson) => {
        'data': dataToJson(data),
        'cached_at': cachedAt.millisecondsSinceEpoch,
        'ttl_ms': ttl.inMilliseconds,
      };
}

/// Cache service for storing data locally with TTL (Time-To-Live)
/// 
/// Implements a Cache-First strategy:
/// 1. Check if valid cached data exists
/// 2. If valid, return cached data immediately
/// 3. If expired or missing, fetch fresh data
/// 4. Store fresh data in cache
/// 
/// Cache durations match React app's configuration in constants.dart
class CacheService {
  static SharedPreferences? _prefs;
  static bool _initialized = false;

  // ===========================================
  // Initialization
  // ===========================================

  /// Initialize shared preferences - call in main.dart
  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
      print('✅ CacheService initialized');
    } catch (e) {
      print('❌ CacheService initialization failed: $e');
    }
  }

  /// Check if cache service is available
  static bool get isAvailable => _initialized && _prefs != null;

  // ===========================================
  // Core Cache Operations
  // ===========================================

  /// Get cached JSON data if not expired
  /// Returns null if cache miss or expired
  static Map<String, dynamic>? getCachedJson(String key) {
    if (!isAvailable) return null;

    try {
      final raw = _prefs!.getString(key);
      if (raw == null) return null;

      final cached = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = cached['cached_at'] as int;
      final ttlMs = cached['ttl_ms'] as int? ?? _getDefaultTtl(key);
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(timestamp);

      // Check if cache is still valid
      if (DateTime.now().difference(cachedAt).inMilliseconds < ttlMs) {
        final age = DateTime.now().difference(cachedAt);
        print('⚡ Cache HIT for $key (age: ${age.inMinutes}m ${age.inSeconds % 60}s)');
        return cached['data'] as Map<String, dynamic>;
      }

      // Cache expired, remove it
      print('⏰ Cache EXPIRED for $key');
      _prefs!.remove(key);
      return null;
    } catch (e) {
      print('❌ Cache read error for $key: $e');
      return null;
    }
  }

  /// Get cached list data if not expired
  static List<dynamic>? getCachedList(String key) {
    if (!isAvailable) return null;

    try {
      final raw = _prefs!.getString(key);
      if (raw == null) return null;

      final cached = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = cached['cached_at'] as int;
      final ttlMs = cached['ttl_ms'] as int? ?? _getDefaultTtl(key);
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(timestamp);

      if (DateTime.now().difference(cachedAt).inMilliseconds < ttlMs) {
        print('⚡ Cache HIT for $key');
        return cached['data'] as List<dynamic>;
      }

      _prefs!.remove(key);
      return null;
    } catch (e) {
      print('❌ Cache read error for $key: $e');
      return null;
    }
  }

  /// Save JSON data to cache with timestamp
  static Future<bool> setCacheJson(
    String key,
    Map<String, dynamic> data, {
    Duration? ttl,
  }) async {
    if (!isAvailable) return false;

    try {
      final cached = {
        'data': data,
        'cached_at': DateTime.now().millisecondsSinceEpoch,
        'ttl_ms': ttl?.inMilliseconds ?? _getDefaultTtl(key),
      };

      await _prefs!.setString(key, jsonEncode(cached));
      print('💾 Cache SET for $key (TTL: ${(ttl?.inMinutes ?? _getDefaultTtl(key) ~/ 60000)}m)');
      return true;
    } catch (e) {
      print('❌ Cache write error for $key: $e');
      return false;
    }
  }

  /// Save list data to cache with timestamp
  static Future<bool> setCacheList(
    String key,
    List<dynamic> data, {
    Duration? ttl,
  }) async {
    if (!isAvailable) return false;

    try {
      final cached = {
        'data': data,
        'cached_at': DateTime.now().millisecondsSinceEpoch,
        'ttl_ms': ttl?.inMilliseconds ?? _getDefaultTtl(key),
      };

      await _prefs!.setString(key, jsonEncode(cached));
      print('💾 Cache SET for $key');
      return true;
    } catch (e) {
      print('❌ Cache write error for $key: $e');
      return false;
    }
  }

  /// Check if cache exists and is valid (not expired)
  static bool hasValidCache(String key) {
    if (!isAvailable) return false;

    try {
      final raw = _prefs!.getString(key);
      if (raw == null) return false;

      final cached = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = cached['cached_at'] as int;
      final ttlMs = cached['ttl_ms'] as int? ?? _getDefaultTtl(key);
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(timestamp);

      return DateTime.now().difference(cachedAt).inMilliseconds < ttlMs;
    } catch (e) {
      return false;
    }
  }

  /// Get cache age in seconds (returns -1 if not found)
  static int getCacheAgeSeconds(String key) {
    if (!isAvailable) return -1;

    try {
      final raw = _prefs!.getString(key);
      if (raw == null) return -1;

      final cached = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = cached['cached_at'] as int;
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(timestamp);

      return DateTime.now().difference(cachedAt).inSeconds;
    } catch (e) {
      return -1;
    }
  }

  // ===========================================
  // Cache Removal
  // ===========================================

  /// Remove a specific cache entry
  static Future<bool> remove(String key) async {
    if (!isAvailable) return false;
    try {
      await _prefs!.remove(key);
      print('🗑️ Cache REMOVED: $key');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Remove all cache entries matching a prefix
  static Future<int> removeByPrefix(String prefix) async {
    if (!isAvailable) return 0;

    try {
      final keys = _prefs!.getKeys().where((k) => k.startsWith(prefix)).toList();
      for (final key in keys) {
        await _prefs!.remove(key);
      }
      print('🗑️ Cache REMOVED: ${keys.length} entries with prefix "$prefix"');
      return keys.length;
    } catch (e) {
      return 0;
    }
  }

  /// Clear all cache entries
  static Future<bool> clearAll() async {
    if (!isAvailable) return false;
    try {
      await _prefs!.clear();
      print('🗑️ Cache CLEARED: All entries removed');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Clear all weather-related cache
  static Future<void> clearWeatherCache() async {
    await removeByPrefix('weather_cache');
    await remove(heatmapCacheKey);
  }

  /// Clear all advisory cache
  static Future<void> clearAdvisoryCache() async {
    await removeByPrefix('advisory_cache');
  }

  // ===========================================
  // Cache Key Generators - MUST MATCH REACT APP
  // ===========================================

  /// Generate cache key for weather data
  static String weatherCacheKey(String locationKey, String lang) {
    return 'weather_cache_${locationKey}_$lang';
  }

  /// Generate cache key for advisory data
  static String advisoryCacheKey(
    String profileId,
    int riskScore,
    String riskLevel,
    String housingType,
    String lang,
  ) {
    return 'advisory_cache_${profileId}_${riskScore}_${riskLevel}_${housingType}_$lang';
  }

  /// Cache key for heatmap data
  static const String heatmapCacheKey = 'heatmap_cities_data';

  /// Cache key for user profile
  static String userProfileCacheKey(String userId) => 'user_profile_$userId';

  /// Cache key for user settings
  static String userSettingsCacheKey(String userId) => 'user_settings_$userId';

  /// Cache key for cooling centers
  static String coolingCentersCacheKey(double lat, double lon) {
    return 'cooling_centers_${lat.toStringAsFixed(3)}_${lon.toStringAsFixed(3)}';
  }

  // ===========================================
  // TTL Defaults
  // ===========================================

  /// Get default TTL based on cache key prefix
  static int _getDefaultTtl(String key) {
    if (key.startsWith('weather_cache')) {
      return Constants.weatherCacheDuration; // 10 minutes
    } else if (key.startsWith('advisory_cache')) {
      return Constants.advisoryCacheDuration; // 1 hour
    } else if (key.startsWith('heatmap')) {
      return Constants.heatmapCacheDuration; // 10 minutes
    } else if (key.startsWith('cooling_centers')) {
      return 30 * 60 * 1000; // 30 minutes
    } else if (key.startsWith('user_')) {
      return 5 * 60 * 1000; // 5 minutes
    }
    return Constants.weatherCacheDuration; // Default: 10 minutes
  }

  // ===========================================
  // Simple Key-Value Storage (non-expiring)
  // ===========================================

  /// Store a simple string value (no expiry)
  static Future<bool> setString(String key, String value) async {
    if (!isAvailable) return false;
    return await _prefs!.setString(key, value);
  }

  /// Get a simple string value
  static String? getString(String key) {
    if (!isAvailable) return null;
    return _prefs!.getString(key);
  }

  /// Store a simple bool value (no expiry)
  static Future<bool> setBool(String key, bool value) async {
    if (!isAvailable) return false;
    return await _prefs!.setBool(key, value);
  }

  /// Get a simple bool value
  static bool? getBool(String key) {
    if (!isAvailable) return null;
    return _prefs!.getBool(key);
  }

  // ===========================================
  // Cache Statistics
  // ===========================================

  /// Get cache statistics for debugging
  static Map<String, dynamic> getStats() {
    if (!isAvailable) {
      return {'status': 'unavailable'};
    }

    final keys = _prefs!.getKeys();
    int validCount = 0;
    int expiredCount = 0;
    int totalSizeEstimate = 0;

    for (final key in keys) {
      final raw = _prefs!.getString(key);
      if (raw != null) {
        totalSizeEstimate += raw.length;
        if (hasValidCache(key)) {
          validCount++;
        } else {
          expiredCount++;
        }
      }
    }

    return {
      'status': 'available',
      'total_entries': keys.length,
      'valid_entries': validCount,
      'expired_entries': expiredCount,
      'estimated_size_kb': (totalSizeEstimate / 1024).toStringAsFixed(2),
    };
  }
}

