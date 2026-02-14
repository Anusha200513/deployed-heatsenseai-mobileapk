import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/constants.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'main_dashboard_screen.dart';
import 'welcome_intro_screen.dart';

/// Premium animated splash screen for HeatSense AI
/// 
/// Features:
/// - Centered logo with fade-in and scale animations
/// - Typography using Manrope font
/// - 3-second minimum display time
/// - Background session recovery
/// - Smooth navigation to appropriate screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  User? _user;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
    _navigateAfterDelay();
  }

  /// Initialize auth service and recover session in the background
  Future<void> _initializeAuth() async {
    try {
      final user = await AuthService.initializeAndRecoverSession();
      if (mounted) {
        setState(() {
          _user = user;
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('❌ SplashScreen: Auth initialization error: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  /// Navigate after minimum 3 seconds display time
  void _navigateAfterDelay() {
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      
      // Wait for auth initialization if not complete yet
      if (!_isInitialized) {
        // Check again after a short delay
        Timer(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          _navigateToNextScreen();
        });
      } else {
        _navigateToNextScreen();
      }
    });
  }

  /// Navigate to appropriate screen based on auth state
  void _navigateToNextScreen() {
    if (!mounted) return;

    final targetScreen = _user != null
        ? const MainDashboardScreen()
        : const WelcomeIntroScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.primaryBackground, // Cream color
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo with animations
            Image.asset(
              'assets/images/logo.png',
              width: 120,
              height: 120,
            )
                .animate()
                .fadeIn(duration: 800.ms)
                .scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.0, 1.0),
                  duration: 2000.ms,
                  curve: Curves.easeOut,
                ),

            const SizedBox(height: 24),

            // App name with animations
            Text(
              'HeatSense AI',
              style: GoogleFonts.manrope(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Constants.primaryText,
              ),
            )
                .animate()
                .fadeIn(duration: 800.ms, delay: 200.ms)
                .scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.0, 1.0),
                  duration: 2000.ms,
                  delay: 200.ms,
                  curve: Curves.easeOut,
                ),
          ],
        ),
      ),
    );
  }
}

