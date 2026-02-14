import 'package:flutter/foundation.dart';

import '../config/supabase_config.dart';
import '../models/models.dart';
import 'result.dart';
import 'cache_service.dart';

/// Database Service - Supabase CRUD operations
/// 
/// Handles:
/// - User profile management
/// - User settings management
/// - Location logging
/// - Account deletion
/// 
/// Uses local caching for frequently accessed data.
/// Matches React app's src/services/databaseService.js
class DatabaseService {
  // ===========================================
  // User Profile Operations
  // ===========================================

  /// Get user profile by ID
  /// 
  /// Uses cache-first strategy with 5-minute TTL
  static Future<Result<UserProfile?>> getUserProfile(
    String userId, {
    bool forceRefresh = false,
  }) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const DatabaseException(
        message: 'Database not available. Please check your connection.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    if (userId.isEmpty) {
      return Result.failure(const DatabaseException(
        message: 'User ID is required.',
        code: 'INVALID_INPUT',
      ));
    }

    try {
      // Always use auth.uid() for RLS compliance
      final currentUserId = SupabaseConfig.client.auth.currentUser?.id;
      if (currentUserId == null) {
        return Result.failure(const DatabaseException(
          message: 'User not authenticated. Please sign in.',
          code: 'NOT_AUTHENTICATED',
        ));
      }

      // Check cache first
      final cacheKey = CacheService.userProfileCacheKey(currentUserId);
      if (!forceRefresh) {
        final cached = CacheService.getCachedJson(cacheKey);
        if (cached != null) {
          print('⚡ DatabaseService: Profile from cache');
          return Result.success(UserProfile.fromJson(cached));
        }
      }

      print('📥 DatabaseService: Fetching profile from database...');
      
      final response = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', currentUserId)
          .maybeSingle();

      if (response == null) {
        print('ℹ️ DatabaseService: Profile not found for user');
        return Result.success(null); // Profile doesn't exist yet
      }

      final profile = UserProfile.fromJson(response);
      
      // Cache the profile
      await CacheService.setCacheJson(
        cacheKey,
        profile.toJson(),
        ttl: const Duration(minutes: 5),
      );

      print('✅ DatabaseService: Profile loaded successfully');
      return Result.success(profile);
    } catch (e) {
      print('❌ DatabaseService: Error fetching profile: $e');
      return Result.failure(DatabaseException(
        message: 'Failed to load profile. Please try again.',
        code: 'FETCH_ERROR',
        originalError: e,
      ));
    }
  }

  /// Create or update user profile
  /// 
  /// Merges with existing data - only provided fields are updated
  static Future<Result<UserProfile>> upsertProfile(
    String userId,
    Map<String, dynamic> formData,
  ) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const DatabaseException(
        message: 'Database not available.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    if (userId.isEmpty) {
      return Result.failure(const DatabaseException(
        message: 'User ID is required.',
        code: 'INVALID_INPUT',
      ));
    }

    try {
      // Get current authenticated user ID for RLS compliance
      final currentUserId = SupabaseConfig.client.auth.currentUser?.id;
      if (currentUserId == null) {
        return Result.failure(const DatabaseException(
          message: 'User not authenticated. Please sign in.',
          code: 'NOT_AUTHENTICATED',
        ));
      }

      // Get existing profile to merge with (using currentUserId)
      final existingResult = await getUserProfile(currentUserId);
      final existingProfile = existingResult.dataOrNull;

      // Determine if this is a new profile or update
      final isNewProfile = existingProfile == null;
      final now = DateTime.now().toIso8601String();

      // Build payload - only include columns that exist in the schema:
      // id, full_name, phone, occupation, home_city, age, gender, health_conditions, housing_type
      final payload = <String, dynamic>{
        'id': currentUserId, // Always use auth.uid() for RLS compliance
        'full_name': formData['full_name'] ?? formData['fullName'] ?? existingProfile?.fullName,
        'occupation': formData['occupation'] ?? existingProfile?.occupation,
        'phone': _normalizePhone(formData['phone'] ?? existingProfile?.phone),
        'home_city': formData['home_city'] ?? formData['homeCity'] ?? formData['city'] ?? existingProfile?.homeCity,
        'age': _parseAge(formData['age']) ?? existingProfile?.age,
        'gender': formData['gender'] ?? existingProfile?.gender,
        'housing_type': formData['housing_type'] ?? formData['housingType'] ?? existingProfile?.housingType,
        'health_conditions': formData['health_conditions'] ?? formData['healthConditions'] ?? existingProfile?.healthConditions ?? [],
        'updated_at': now,
      };

      // For new profiles, ensure created_at is set
      if (isNewProfile) {
        payload['created_at'] = now;
      }

      // Remove null values to avoid overwriting with null (except health_conditions and timestamps)
      payload.removeWhere((key, value) => 
        value == null && 
        key != 'health_conditions' && 
        key != 'created_at' && 
        key != 'updated_at'
      );

      print('📤 DatabaseService: Saving profile...');
      print('   Is new profile: $isNewProfile');
      print('   User ID (auth.uid()): $currentUserId');
      print('   Payload keys: ${payload.keys.toList()}');
      print('   Payload: $payload');

      final response = await SupabaseConfig.client
          .from('profiles')
          .upsert(payload)
          .select()
          .single();

      final profile = UserProfile.fromJson(response);

      // Update cache using currentUserId
      await CacheService.setCacheJson(
        CacheService.userProfileCacheKey(currentUserId),
        profile.toJson(),
        ttl: const Duration(minutes: 5),
      );

      print('✅ DatabaseService: Profile saved successfully');
      return Result.success(profile);
    } catch (e) {
      // Enhanced error logging with full Supabase error details
      print('❌ DatabaseService: Error saving profile');
      print('   Error type: ${e.runtimeType}');
      print('   Error message: $e');
      
      String detailedError = e.toString();
      String? errorCode;
      String? errorDetails;
      
      // Try to extract detailed error information from Supabase PostgrestException
      try {
        // Use reflection to check for common Supabase error properties
        final errorString = e.toString();
        detailedError = errorString;
        
        // Check for PostgrestException properties using toString analysis
        if (errorString.contains('PostgrestException') || errorString.contains('Postgrest')) {
          print('   📋 PostgrestException detected');
        }
        
        // Extract error code if present (format: "code: XXX")
        final codeMatch = RegExp(r'code[:\s]+([A-Z_]+)', caseSensitive: false).firstMatch(errorString);
        if (codeMatch != null) {
          errorCode = codeMatch.group(1);
          print('   🔑 Error code: $errorCode');
        }
        
        // Extract message if present (format: "message: ...")
        final messageMatch = RegExp(r'message[:\s]+([^\n]+)', caseSensitive: false).firstMatch(errorString);
        if (messageMatch != null) {
          errorDetails = messageMatch.group(1)?.trim();
          print('   📝 Error details: $errorDetails');
        }
        
        // Check for specific error types
        if (errorString.contains('violates') || errorString.contains('constraint') || errorString.contains('foreign key')) {
          print('   ⚠️ Database constraint violation detected');
          errorCode = errorCode ?? 'CONSTRAINT_VIOLATION';
        }
        if (errorString.contains('permission') || errorString.contains('policy') || errorString.contains('row-level security')) {
          print('   ⚠️ RLS policy violation detected');
          errorCode = errorCode ?? 'RLS_POLICY_VIOLATION';
        }
        if (errorString.contains('column') || errorString.contains('field') || errorString.contains('does not exist')) {
          print('   ⚠️ Column/field error detected');
          errorCode = errorCode ?? 'COLUMN_ERROR';
        }
        if (errorString.contains('null value') || errorString.contains('not null')) {
          print('   ⚠️ NOT NULL constraint violation detected');
          errorCode = errorCode ?? 'NOT_NULL_VIOLATION';
        }
        
        // Try to extract the actual error message from Supabase response
        if (errorString.contains('{') && errorString.contains('}')) {
          try {
            // Look for JSON-like error structure
            final jsonMatch = RegExp(r'\{[^}]+\}').firstMatch(errorString);
            if (jsonMatch != null) {
              print('   📄 JSON error structure: ${jsonMatch.group(0)}');
            }
          } catch (_) {
            // Ignore JSON parsing errors
          }
        }
      } catch (parseError) {
        print('   ⚠️ Error parsing exception details: $parseError');
      }
      
      // Build comprehensive error message
      final fullErrorMessage = StringBuffer('Failed to save profile');
      if (errorDetails != null) {
        fullErrorMessage.write(': $errorDetails');
      } else {
        fullErrorMessage.write(': $detailedError');
      }
      
      print('   🔍 Full error details: $detailedError');
      print('   📊 Error code: ${errorCode ?? "UNKNOWN"}');
      
      return Result.failure(DatabaseException(
        message: fullErrorMessage.toString(),
        code: errorCode ?? 'SAVE_ERROR',
        originalError: e,
      ));
    }
  }

  /// Check if user profile exists
  static Future<bool> profileExists(String userId) async {
    final result = await getUserProfile(userId);
    return result.isSuccess && result.dataOrNull != null;
  }

  // ===========================================
  // User Settings Operations
  // ===========================================

  /// Get user settings
  static Future<Result<UserSettings>> getUserSettings(String userId) async {
    if (!SupabaseConfig.isAvailable) {
      // Return default settings in offline mode
      return Result.success(UserSettings.initial(userId));
    }

    if (userId.isEmpty) {
      return Result.failure(const DatabaseException(
        message: 'User ID is required.',
        code: 'INVALID_INPUT',
      ));
    }

    try {
      // Check cache first
      final cacheKey = CacheService.userSettingsCacheKey(userId);
      final cached = CacheService.getCachedJson(cacheKey);
      if (cached != null) {
        return Result.success(UserSettings.fromJson(cached));
      }

      // Always use auth.uid() for RLS compliance
      final currentUserId = SupabaseConfig.client.auth.currentUser?.id;
      if (currentUserId == null) {
        return Result.failure(const DatabaseException(
          message: 'User not authenticated. Please sign in.',
          code: 'NOT_AUTHENTICATED',
        ));
      }

      // Select only columns that exist in the schema (exclude quiet_hours_start, sms_notifications, and temp_unit)
      final response = await SupabaseConfig.client
          .from('user_settings')
          .select('id, dark_mode, push_notifications, high_risk_alerts, daily_forecast, health_tips, language, location_permission, lat, lon, created_at, updated_at')
          .eq('id', currentUserId)
          .maybeSingle();

      if (response == null) {
        // Create default settings
        final defaultSettings = UserSettings.initial(currentUserId);
        // Remove quiet_hours_start from toJson before upsert
        final settingsJson = defaultSettings.toJson();
        settingsJson.remove('quiet_hours_start');
        await SupabaseConfig.client
            .from('user_settings')
            .upsert(settingsJson);
        return Result.success(defaultSettings);
      }

      // Parse settings, handling missing fields gracefully
      // Remove any fields that don't exist in schema before parsing
      final cleanResponse = Map<String, dynamic>.from(response);
      cleanResponse.remove('quiet_hours_start');
      cleanResponse.remove('quiet_hours_end');
      cleanResponse.remove('sms_notifications');
      cleanResponse.remove('temp_unit');
      
      final settings = UserSettings.fromJson(cleanResponse);
      
      // Cache settings (toJson will exclude the non-existent fields)
      final settingsJson = settings.toJson();
      settingsJson.remove('quiet_hours_start');
      settingsJson.remove('quiet_hours_end');
      settingsJson.remove('sms_notifications');
      settingsJson.remove('temp_unit');
      await CacheService.setCacheJson(cacheKey, settingsJson);
      
      return Result.success(settings);
    } catch (e) {
      print('❌ DatabaseService: Error fetching settings: $e');
      // Return default on error to avoid breaking the app
      final currentUserId = SupabaseConfig.client.auth.currentUser?.id ?? userId;
      final defaultSettings = UserSettings.initial(currentUserId);
      return Result.success(defaultSettings);
    }
  }

  /// Update user settings
  static Future<Result<UserSettings>> updateUserSettings(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const DatabaseException(
        message: 'Database not available.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    try {
      // Always use auth.uid() for RLS compliance
      final currentUserId = SupabaseConfig.client.auth.currentUser?.id;
      if (currentUserId == null) {
        return Result.failure(const DatabaseException(
          message: 'User not authenticated. Please sign in.',
          code: 'NOT_AUTHENTICATED',
        ));
      }

      // Remove fields that don't exist in schema
      updates.remove('quiet_hours_end');
      updates.remove('quiet_hours_start');
      updates.remove('temp_unit');

      updates['updated_at'] = DateTime.now().toIso8601String();

      // ── Columns to select back ──
      const selectCols =
          'id, dark_mode, push_notifications, high_risk_alerts, '
          'daily_forecast, health_tips, language, location_permission, '
          'lat, lon, created_at, updated_at';

      // Try UPDATE first (row already exists for authenticated user).
      // Falls back to UPSERT only when the row doesn't exist yet.
      Map<String, dynamic> response;
      try {
        final updateData = Map<String, dynamic>.from(updates)..remove('id');
        final rows = await SupabaseConfig.client
            .from('user_settings')
            .update(updateData)
            .eq('id', currentUserId)
            .select(selectCols);
        if (rows != null && (rows as List).isNotEmpty) {
          response = Map<String, dynamic>.from(rows.first);
        } else {
          // Row doesn't exist yet – insert via upsert
          updates['id'] = currentUserId;
          response = await SupabaseConfig.client
              .from('user_settings')
              .upsert(updates)
              .select(selectCols)
              .single();
        }
      } catch (_) {
        // Fallback: upsert (handles first-time creation)
        updates['id'] = currentUserId;
        response = await SupabaseConfig.client
            .from('user_settings')
            .upsert(updates)
            .select(selectCols)
            .single();
      }

      // Clean response before parsing
      final cleanResponse = Map<String, dynamic>.from(response);
      cleanResponse.remove('quiet_hours_start');
      cleanResponse.remove('quiet_hours_end');
      cleanResponse.remove('sms_notifications');
      cleanResponse.remove('temp_unit');
      
      final settings = UserSettings.fromJson(cleanResponse);
      
      // Update cache (remove non-existent fields)
      final settingsJson = settings.toJson();
      settingsJson.remove('quiet_hours_start');
      settingsJson.remove('quiet_hours_end');
      settingsJson.remove('sms_notifications');
      settingsJson.remove('temp_unit');
      await CacheService.setCacheJson(
        CacheService.userSettingsCacheKey(currentUserId),
        settingsJson,
      );

      return Result.success(settings);
    } catch (e) {
      debugPrint('❌ updateUserSettings error: $e');
      return Result.failure(DatabaseException(
        message: 'Failed to update settings.',
        code: 'UPDATE_ERROR',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Location Logging
  // ===========================================

  /// Log user location with risk score
  /// 
  /// Used for corporate fleet tracking and analytics
  static Future<Result<bool>> logUserLocation(
    String userId,
    double lat,
    double lon,
    int? riskScore,
    String? riskLabel,
  ) async {
    if (!SupabaseConfig.isAvailable) {
      // Silently succeed in offline mode
      return Result.success(true);
    }

    // Guard: Only log if risk score is valid
    if (riskScore == null) {
      print('⚠️ DatabaseService: Skipping location log - risk score is null');
      return Result.success(false);
    }

    try {
      final payload = {
        'user_id': userId,
        'current_lat': lat,
        'current_lon': lon,
        'risk_score': riskScore,
        'risk_label': riskLabel,
        'logged_at': DateTime.now().toIso8601String(),
      };

      await SupabaseConfig.client
          .from('employee_risk_logs')
          .insert(payload);

      print('✅ DatabaseService: Location logged');
      return Result.success(true);
    } catch (e) {
      print('❌ DatabaseService: Error logging location: $e');
      // Don't fail the whole operation for logging errors
      return Result.success(false);
    }
  }

  /// Get recent location logs for a user
  static Future<Result<List<UserLocation>>> getLocationHistory(
    String userId, {
    int limit = 50,
  }) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.success([]);
    }

    try {
      final response = await SupabaseConfig.client
          .from('employee_risk_logs')
          .select()
          .eq('user_id', userId)
          .order('logged_at', ascending: false)
          .limit(limit);

      final logs = (response as List)
          .map((json) => UserLocation.fromJson(json))
          .toList();

      return Result.success(logs);
    } catch (e) {
      return Result.failure(DatabaseException(
        message: 'Failed to load location history.',
        code: 'FETCH_ERROR',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Account Management
  // ===========================================

  /// Delete user account and all associated data
  static Future<Result<bool>> deleteUserAccount(String userId) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const DatabaseException(
        message: 'Database not available.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    try {
      print('🗑️ DatabaseService: Deleting user account...');

      // Delete in order to respect foreign key constraints
      // 1. Delete location logs
      await SupabaseConfig.client
          .from('employee_risk_logs')
          .delete()
          .eq('user_id', userId);

      // 2. Delete settings
      await SupabaseConfig.client
          .from('user_settings')
          .delete()
          .eq('id', userId);

      // 3. Delete profile
      await SupabaseConfig.client
          .from('profiles')
          .delete()
          .eq('id', userId);

      // Clear cache
      await CacheService.remove(CacheService.userProfileCacheKey(userId));
      await CacheService.remove(CacheService.userSettingsCacheKey(userId));

      print('✅ DatabaseService: Account deleted');
      return Result.success(true);
    } catch (e) {
      print('❌ DatabaseService: Error deleting account: $e');
      return Result.failure(DatabaseException(
        message: 'Failed to delete account. Please contact support.',
        code: 'DELETE_ERROR',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Helper Methods
  // ===========================================

  /// Normalize phone number to E.164 format for India
  static String? _normalizePhone(dynamic phone) {
    if (phone == null) return null;
    
    String phoneStr = phone.toString().replaceAll(RegExp(r'\s+'), '');
    
    if (phoneStr.isEmpty) return null;
    
    // Remove any non-digit characters except leading +
    if (phoneStr.startsWith('+')) {
      phoneStr = '+${phoneStr.substring(1).replaceAll(RegExp(r'[^\d]'), '')}';
    } else {
      phoneStr = phoneStr.replaceAll(RegExp(r'[^\d]'), '');
    }
    
    // Add +91 if not present
    if (!phoneStr.startsWith('+')) {
      if (phoneStr.startsWith('91') && phoneStr.length == 12) {
        phoneStr = '+$phoneStr';
      } else if (phoneStr.length == 10) {
        phoneStr = '+91$phoneStr';
      }
    }
    
    return phoneStr;
  }

  /// Parse age from various input types
  static int? _parseAge(dynamic age) {
    if (age == null) return null;
    if (age is int) return age;
    if (age is String) return int.tryParse(age);
    if (age is num) return age.toInt();
    return null;
  }
}

