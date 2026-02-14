import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase show AuthException;

import '../config/supabase_config.dart';
import 'result.dart';
import 'cache_service.dart';
import 'database_service.dart';

/// Authentication Service - Supabase auth with persistent sessions
/// 
/// Handles:
/// - Email/password authentication
/// - Google OAuth
/// - Session persistence and recovery
/// - Auth state changes
/// 
/// Matches React app's src/context/AuthContext.jsx
class AuthService {
  static StreamSubscription<AuthState>? _authSubscription;

  // ===========================================
  // Initialization & Session Recovery
  // ===========================================

  /// Initialize auth service and recover any existing session
  /// 
  /// Call this after Supabase is initialized in main.dart
  /// This enables persistent login - users stay logged in after app restart
  static Future<User?> initializeAndRecoverSession() async {
    if (!SupabaseConfig.isAvailable) {
      print('⚠️ AuthService: Supabase not available');
      return null;
    }

    try {
      // Supabase Flutter automatically persists sessions
      // Just check if we have a current user
      final user = SupabaseConfig.currentUser;
      
      if (user != null) {
        print('✅ AuthService: Session recovered for ${user.email}');
        return user;
      }
      
      print('ℹ️ AuthService: No existing session found');
      return null;
    } catch (e) {
      print('❌ AuthService: Session recovery failed: $e');
      return null;
    }
  }

  /// Listen to auth state changes
  /// 
  /// Use this to update UI when user signs in/out
  static void listenToAuthChanges(void Function(AuthState) callback) {
    if (!SupabaseConfig.isAvailable) return;

    _authSubscription?.cancel();
    _authSubscription = SupabaseConfig.client.auth.onAuthStateChange.listen(
      callback,
      onError: (error) {
        print('❌ AuthService: Auth state error: $error');
      },
    );
  }

  /// Stop listening to auth changes
  static void stopListening() {
    _authSubscription?.cancel();
    _authSubscription = null;
  }

  // ===========================================
  // Sign In Methods
  // ===========================================

  /// Sign in with email and password
  static Future<Result<User>> signInWithEmail(String email, String password) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const HeatAuthException(
        message: 'Authentication service not available. Please check your internet connection.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    // Validate inputs
    if (email.isEmpty || !email.contains('@')) {
      return Result.failure(const HeatAuthException(
        message: 'Please enter a valid email address.',
        code: 'INVALID_EMAIL',
      ));
    }

    if (password.isEmpty || password.length < 6) {
      return Result.failure(const HeatAuthException(
        message: 'Password must be at least 6 characters.',
        code: 'INVALID_PASSWORD',
      ));
    }

    try {
      print('🔐 AuthService: Signing in with email...');
      
      final response = await SupabaseConfig.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      if (response.user == null) {
        return Result.failure(HeatAuthException.invalidCredentials());
      }

      print('✅ AuthService: Sign in successful for ${response.user!.email}');
      return Result.success(response.user!);
    } on supabase.AuthException catch (e) {
      print('❌ AuthService: Sign in failed: ${e.message}');
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e) {
      print('❌ AuthService: Sign in error: $e');
      return Result.failure(HeatAuthException(
        message: 'Failed to sign in. Please try again.',
        code: 'UNKNOWN',
        originalError: e,
      ));
    }
  }

  /// Sign in with Google OAuth
  static Future<Result<void>> signInWithGoogle() async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const HeatAuthException(
        message: 'Authentication service not available.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    try {
      print('🔐 AuthService: Starting Google sign-in...');
      
      await SupabaseConfig.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.heatsenseai://login-callback/',
      );

      // OAuth redirects the user, so we return success here
      // The actual user will be available after the redirect
      return Result.success(null);
    } on supabase.AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e) {
      return Result.failure(HeatAuthException(
        message: 'Failed to sign in with Google. Please try again.',
        code: 'OAUTH_ERROR',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Sign Up Methods
  // ===========================================

  /// Sign up with email and password
  static Future<Result<User>> signUp(String email, String password) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const HeatAuthException(
        message: 'Authentication service not available.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    // Validate inputs
    if (email.isEmpty || !email.contains('@')) {
      return Result.failure(const HeatAuthException(
        message: 'Please enter a valid email address.',
        code: 'INVALID_EMAIL',
      ));
    }

    if (password.isEmpty || password.length < 6) {
      return Result.failure(const HeatAuthException(
        message: 'Password must be at least 6 characters.',
        code: 'WEAK_PASSWORD',
      ));
    }

    try {
      print('📝 AuthService: Creating new account...');
      
      final response = await SupabaseConfig.client.auth.signUp(
        email: email.trim(),
        password: password,
      );

      if (response.user == null) {
        return Result.failure(const HeatAuthException(
          message: 'Failed to create account. Please try again.',
          code: 'SIGNUP_FAILED',
        ));
      }

      // Check if email confirmation is required
      if (response.user!.emailConfirmedAt == null) {
        print('📧 AuthService: Email confirmation required');
        // Still return success, but UI should show email confirmation message
      }

      print('✅ AuthService: Account created for ${response.user!.email}');
      return Result.success(response.user!);
    } on supabase.AuthException catch (e) {
      // Handle case where email already exists but profile might be missing
      final errorMessage = e.message.toLowerCase();
      if (errorMessage.contains('user already registered') ||
          errorMessage.contains('already exists')) {
        print('⚠️ AuthService: Email already exists, checking for orphaned user...');
        
        // Try to sign in to check if user exists and can authenticate
        try {
          final signInResponse = await SupabaseConfig.client.auth.signInWithPassword(
            email: email.trim(),
            password: password,
          );
          
          if (signInResponse.user != null) {
            // User exists and can sign in - check if profile exists
            final profileResult = await DatabaseService.getUserProfile(signInResponse.user!.id);
            
            if (profileResult.isSuccess && profileResult.dataOrNull == null) {
              // Orphaned user: auth exists but no profile
              print('🔧 AuthService: Found orphaned user, profile will be created on sign-in');
              return Result.failure(HeatAuthException(
                message: 'An account with this email already exists. Please sign in instead.',
                code: 'EMAIL_EXISTS_SIGN_IN',
                originalError: e,
              ));
            }
          }
        } catch (_) {
          // Sign in failed, user doesn't exist or wrong password
        }
      }
      
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e) {
      return Result.failure(HeatAuthException(
        message: 'Failed to create account. Please try again.',
        code: 'UNKNOWN',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Password Reset
  // ===========================================

  /// Send password reset email
  static Future<Result<void>> sendPasswordResetEmail(String email) async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(const HeatAuthException(
        message: 'Authentication service not available.',
        code: 'SERVICE_UNAVAILABLE',
      ));
    }

    if (email.isEmpty || !email.contains('@')) {
      return Result.failure(const HeatAuthException(
        message: 'Please enter a valid email address.',
        code: 'INVALID_EMAIL',
      ));
    }

    try {
      print('📧 AuthService: Sending password reset email...');
      
      await SupabaseConfig.client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: 'io.supabase.heatsenseai://reset-password/',
      );

      print('✅ AuthService: Password reset email sent');
      return Result.success(null);
    } on supabase.AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e) {
      return Result.failure(HeatAuthException(
        message: 'Failed to send reset email. Please try again.',
        code: 'UNKNOWN',
        originalError: e,
      ));
    }
  }

  /// Update password (when user is logged in)
  static Future<Result<void>> updatePassword(String newPassword) async {
    if (!SupabaseConfig.isAvailable || !isSignedIn) {
      return Result.failure(HeatAuthException.notAuthenticated());
    }

    if (newPassword.isEmpty || newPassword.length < 6) {
      return Result.failure(const HeatAuthException(
        message: 'Password must be at least 6 characters.',
        code: 'WEAK_PASSWORD',
      ));
    }

    try {
      await SupabaseConfig.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      print('✅ AuthService: Password updated');
      return Result.success(null);
    } on supabase.AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e) {
      return Result.failure(HeatAuthException(
        message: 'Failed to update password.',
        code: 'UNKNOWN',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Sign Out
  // ===========================================

  /// Sign out current user
  static Future<Result<void>> signOut() async {
    if (!SupabaseConfig.isAvailable) {
      return Result.success(null); // Already signed out effectively
    }

    try {
      print('🚪 AuthService: Signing out...');
      
      // Clear all cached user data
      final userId = currentUser?.id;
      if (userId != null) {
        await CacheService.remove(CacheService.userProfileCacheKey(userId));
        await CacheService.remove(CacheService.userSettingsCacheKey(userId));
      }
      
      await SupabaseConfig.client.auth.signOut();
      
      print('✅ AuthService: Signed out successfully');
      return Result.success(null);
    } catch (e) {
      print('❌ AuthService: Sign out error: $e');
      // Still consider it a success - user data is cleared
      return Result.success(null);
    }
  }

  // ===========================================
  // Session & User State
  // ===========================================

  /// Get current user (null if not signed in)
  static User? get currentUser => SupabaseConfig.currentUser;

  /// Get current user ID (null if not signed in)
  static String? get currentUserId => currentUser?.id;

  /// Get current user email
  static String? get currentUserEmail => currentUser?.email;

  /// Check if user is signed in
  static bool get isSignedIn => currentUser != null;

  /// Check if email is confirmed
  static bool get isEmailConfirmed => currentUser?.emailConfirmedAt != null;

  /// Get current session
  static Session? get currentSession => SupabaseConfig.currentSession;

  /// Check if session is valid (not expired)
  static bool get hasValidSession {
    final session = currentSession;
    if (session == null) return false;
    
    // Check if token is expired
    final expiresAt = session.expiresAt;
    if (expiresAt == null) return true;
    
    return DateTime.now().millisecondsSinceEpoch < expiresAt * 1000;
  }

  /// Refresh the current session
  static Future<Result<Session>> refreshSession() async {
    if (!SupabaseConfig.isAvailable) {
      return Result.failure(HeatAuthException.notAuthenticated());
    }

    try {
      final response = await SupabaseConfig.client.auth.refreshSession();
      
      if (response.session == null) {
        return Result.failure(HeatAuthException.sessionExpired());
      }
      
      print('✅ AuthService: Session refreshed');
      return Result.success(response.session!);
    } on supabase.AuthException catch (e) {
      return Result.failure(_mapSupabaseAuthError(e));
    } catch (e) {
      return Result.failure(HeatAuthException(
        message: 'Failed to refresh session.',
        code: 'REFRESH_FAILED',
        originalError: e,
      ));
    }
  }

  // ===========================================
  // Error Mapping
  // ===========================================

  /// Map Supabase auth errors to our HeatAuthException
  static HeatAuthException _mapSupabaseAuthError(supabase.AuthException e) {
    final message = e.message.toLowerCase();

    if (message.contains('invalid login credentials') ||
        message.contains('invalid password') ||
        message.contains('user not found')) {
      return HeatAuthException.invalidCredentials();
    }

    if (message.contains('email not confirmed')) {
      return HeatAuthException.emailNotConfirmed();
    }

    if (message.contains('session expired') ||
        message.contains('refresh token')) {
      return HeatAuthException.sessionExpired();
    }

    if (message.contains('user already registered') ||
        message.contains('already exists')) {
      return HeatAuthException(
        message: 'An account with this email already exists.',
        code: 'EMAIL_EXISTS',
        originalError: e,
      );
    }

    if (message.contains('rate limit') || message.contains('too many')) {
      return HeatAuthException(
        message: 'Too many attempts. Please wait and try again.',
        code: 'RATE_LIMITED',
        originalError: e,
      );
    }

    if (message.contains('network') || message.contains('connection')) {
      return HeatAuthException(
        message: 'Network error. Please check your connection.',
        code: 'NETWORK_ERROR',
        originalError: e,
      );
    }

    // Default: return original message
    return HeatAuthException(
      message: e.message,
      code: 'AUTH_ERROR',
      originalError: e,
    );
  }
}

