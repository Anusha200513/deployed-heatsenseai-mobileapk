import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../services/services.dart';
import '../models/models.dart';

/// Authentication state for the app
enum AuthStatus {
  initial,      // App just started, checking session
  authenticated, // User is logged in
  unauthenticated, // User is not logged in
  loading,      // Auth operation in progress
}

/// Provider for authentication state
/// 
/// Handles:
/// - Login/Signup/Logout
/// - Session recovery on app start
/// - Auth state changes
/// - Profile and settings loading after login
class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  User? _user;
  UserProfile? _profile;
  UserSettings? _settings;
  String? _errorMessage;
  bool _isLoading = false;
  StreamSubscription<AuthState>? _authSubscription;

  // Getters
  AuthStatus get status => _status;
  User? get user => _user;
  UserProfile? get profile => _profile;
  UserSettings? get settings => _settings;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;
  bool get hasProfile => _profile != null && _profile!.isComplete;
  String get userId => _user?.id ?? '';
  String get userEmail => _user?.email ?? '';

  /// Initialize the provider and recover any existing session
  Future<void> initialize() async {
    _setLoading(true);
    _status = AuthStatus.initial;
    
    try {
      // Recover existing session
      final user = await AuthService.initializeAndRecoverSession();
      
      if (user != null) {
        _user = user;
        await _loadUserData(user.id);
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
      
      // Listen to auth state changes
      _listenToAuthChanges();
    } catch (e) {
      debugPrint('AuthProvider init error: $e');
      _status = AuthStatus.unauthenticated;
    } finally {
      _setLoading(false);
    }
  }

  /// Listen to auth state changes from Supabase
  void _listenToAuthChanges() {
    _authSubscription?.cancel();
    AuthService.listenToAuthChanges((authState) async {
      final event = authState.event;
      final session = authState.session;
      
      debugPrint('Auth state changed: $event');
      
      switch (event) {
        case AuthChangeEvent.signedIn:
          if (session?.user != null) {
            _user = session!.user;
            await _loadUserData(_user!.id);
            _status = AuthStatus.authenticated;
            notifyListeners();
          }
          break;
        case AuthChangeEvent.signedOut:
          _clearUserData();
          _status = AuthStatus.unauthenticated;
          notifyListeners();
          break;
        case AuthChangeEvent.tokenRefreshed:
          // Session refreshed, user data should still be valid
          break;
        case AuthChangeEvent.userUpdated:
          _user = session?.user;
          notifyListeners();
          break;
        default:
          break;
      }
    });
  }

  /// Load user profile and settings after login
  Future<void> _loadUserData(String userId) async {
    try {
      // Load profile and settings in parallel
      final results = await Future.wait([
        DatabaseService.getUserProfile(userId),
        DatabaseService.getUserSettings(userId),
      ]);
      
      final profileResult = results[0] as Result<UserProfile?>;
      final settingsResult = results[1] as Result<UserSettings>;
      
      _profile = profileResult.dataOrNull;
      _settings = settingsResult.dataOrNull;
      
      debugPrint('User data loaded: profile=${_profile != null}, settings=${_settings != null}');
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Clear user data on logout
  void _clearUserData() {
    _user = null;
    _profile = null;
    _settings = null;
    _errorMessage = null;
  }

  // ===========================================
  // Authentication Actions
  // ===========================================

  /// Sign in with email and password
  /// After successful sign in, checks profile completeness and returns routing info
  Future<Result<User>> signInWithEmail(String email, String password) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await AuthService.signInWithEmail(email, password);
      
      result.when(
        success: (user) async {
          _user = user;
          
          // Load user data first - wait for it to complete
          await _loadUserData(user.id);
          
          // If profile doesn't exist (orphaned user), create it
          if (_profile == null) {
            print('⚠️ AuthProvider: No profile found for user, creating one...');
            final profileResult = await DatabaseService.upsertProfile(
              user.id,
              {},
            );
            
            profileResult.when(
              success: (profile) {
                _profile = profile;
                print('✅ AuthProvider: Profile created for orphaned user');
              },
              failure: (error) {
                print('❌ AuthProvider: Failed to create profile for orphaned user: ${error.message}');
                // Don't fail sign-in, but log the error
              },
            );
          }
          
          // Debug: Log profile state
          if (_profile != null) {
            print('📋 AuthProvider: Profile loaded - fullName: ${_profile!.fullName}, age: ${_profile!.age}, gender: ${_profile!.gender}, occupation: ${_profile!.occupation}, homeCity: ${_profile!.homeCity}, housingType: ${_profile!.housingType}');
            print('📋 AuthProvider: isProfileComplete = ${isProfileComplete}');
          } else {
            print('📋 AuthProvider: Profile is null');
          }
          
          _status = AuthStatus.authenticated;
          // Notify listeners AFTER profile is loaded so UI can check isProfileComplete correctly
          notifyListeners();
        },
        failure: (error) {
          _setError(error.message);
        },
      );
      
      return result;
    } finally {
      _setLoading(false);
    }
  }

  /// Check if user profile exists and has meaningful data
  /// Profile is considered "complete" if it has at least one meaningful field filled
  /// Empty profiles (only id, created_at, updated_at) are considered incomplete
  bool get isProfileComplete {
    if (_profile == null) {
      print('🔍 isProfileComplete: Profile is null - returning false');
      return false;
    }
    
    final profile = _profile!;
    
    // Check if profile has any meaningful data (not just id, created_at, updated_at)
    // Profile must have at least one of: fullName, age, gender, occupation, homeCity, housingType, or healthConditions
    final hasData = (profile.fullName != null && profile.fullName!.isNotEmpty) ||
           profile.age != null ||
           (profile.gender != null && profile.gender!.isNotEmpty) ||
           (profile.occupation != null && profile.occupation!.isNotEmpty) ||
           (profile.homeCity != null && profile.homeCity!.isNotEmpty) ||
           (profile.housingType != null && profile.housingType!.isNotEmpty) ||
           (profile.healthConditions.isNotEmpty);
    
    if (hasData) {
      print('🔍 isProfileComplete: Profile has data - returning true');
      print('   Profile data: fullName=${profile.fullName}, age=${profile.age}, gender=${profile.gender}, occupation=${profile.occupation}, homeCity=${profile.homeCity}, housingType=${profile.housingType}');
      return true;
    }
    
    print('🔍 isProfileComplete: Profile exists but is empty (only id/created_at/updated_at) - returning false');
    print('   Profile ID: ${profile.id}, created_at: ${profile.createdAt}');
    return false;
  }

  /// Sign up with email and password
  /// Note: Does not automatically sign in the user - they must sign in separately
  Future<Result<User>> signUp(String email, String password) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await AuthService.signUp(email, password);
      
      result.when(
        success: (user) async {
          // Account created successfully, but do NOT sign in automatically
          // User must sign in separately after account creation
          print('✅ AuthProvider: Account created for ${user.email}');
          print('   User must sign in to continue');
          
          // Don't set _user or _status - user is not authenticated yet
          // Don't create profile here - will be created on first sign in if needed
        },
        failure: (error) {
          _setError(error.message);
        },
      );
      
      return result;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Google
  Future<Result<void>> signInWithGoogle() async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await AuthService.signInWithGoogle();
      
      result.when(
        success: (_) {
          // OAuth will redirect, user data loaded via auth listener
        },
        failure: (error) {
          _setError(error.message);
        },
      );
      
      return result;
    } finally {
      _setLoading(false);
    }
  }

  /// Send password reset email
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    _clearError();
    
    try {
      return await AuthService.sendPasswordResetEmail(email);
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    _setLoading(true);
    
    try {
      await AuthService.signOut();
      _clearUserData();
      _status = AuthStatus.unauthenticated;
    } finally {
      _setLoading(false);
    }
  }

  // ===========================================
  // Profile Management
  // ===========================================

  /// Update user profile
  Future<Result<UserProfile>> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) {
      return Result.failure(HeatAuthException.notAuthenticated());
    }
    
    _setLoading(true);
    
    try {
      final result = await DatabaseService.upsertProfile(_user!.id, data);
      
      result.when(
        success: (profile) {
          _profile = profile;
          // Clear AI advisory & hydration cache so dashboard reflects latest profile
          AIService.clearCache(_user!.id);
        },
        failure: (error) {
          _setError(error.message);
        },
      );
      
      return result;
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh profile from database
  Future<void> refreshProfile() async {
    if (_user == null) return;
    
    final result = await DatabaseService.getUserProfile(_user!.id, forceRefresh: true);
    if (result.isSuccess) {
      _profile = result.dataOrNull;
      notifyListeners();
    }
  }

  /// Update user settings
  Future<Result<UserSettings>> updateSettings(Map<String, dynamic> data) async {
    if (_user == null) {
      return Result.failure(HeatAuthException.notAuthenticated());
    }
    
    final result = await DatabaseService.updateUserSettings(_user!.id, data);
    
    result.when(
      success: (settings) {
        _settings = settings;
        notifyListeners();
      },
      failure: (error) {
        _setError(error.message);
      },
    );
    
    return result;
  }

  // ===========================================
  // Helper Methods
  // ===========================================

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _status = AuthStatus.loading;
    }
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Clear any error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    AuthService.stopListening();
    super.dispose();
  }
}

