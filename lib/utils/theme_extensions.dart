import 'package:flutter/material.dart';

import '../config/constants.dart';
import '../models/models.dart';

// ===========================================
// RiskLevel Theme Extensions
// ===========================================

/// Extension on RiskLevel for theming
extension RiskLevelTheme on RiskLevel {
  /// Get the primary color for this risk level
  Color get primaryColor => Constants.getRiskColor(displayName);

  /// Get a lighter shade for backgrounds
  Color get backgroundColor => primaryColor.withValues(alpha: 0.1);

  /// Get a medium shade for borders
  Color get borderColor => primaryColor.withValues(alpha: 0.3);

  /// Get text color (contrasting)
  Color get textColor => primaryColor;

  /// Get gradient colors for backgrounds
  List<Color> get gradientColors {
    switch (this) {
      case RiskLevel.low:
        return [
          const Color(0xFF10B981),
          const Color(0xFF34D399),
        ];
      case RiskLevel.medium:
        return [
          const Color(0xFFF59E0B),
          const Color(0xFFFBBF24),
        ];
      case RiskLevel.high:
        return [
          const Color(0xFFF97316),
          const Color(0xFFFB923C),
        ];
      case RiskLevel.critical:
        return [
          const Color(0xFFEF4444),
          const Color(0xFFF87171),
        ];
    }
  }

  /// Get icon for risk level
  IconData get icon {
    switch (this) {
      case RiskLevel.low:
        return Icons.check_circle_outline;
      case RiskLevel.medium:
        return Icons.info_outline;
      case RiskLevel.high:
        return Icons.warning_amber_outlined;
      case RiskLevel.critical:
        return Icons.dangerous_outlined;
    }
  }

  /// Get emoji for risk level (for notifications/messages)
  String get emoji {
    switch (this) {
      case RiskLevel.low:
        return '✅';
      case RiskLevel.medium:
        return '⚠️';
      case RiskLevel.high:
        return '🔶';
      case RiskLevel.critical:
        return '🔴';
    }
  }
}

// ===========================================
// HeatSense App Theme
// ===========================================

/// Custom theme data for HeatSense app
class HeatSenseTheme {
  HeatSenseTheme._();

  // Primary Colors
  static const Color primaryBackground = Color(0xFFFFF9F5); // Cream
  static const Color primaryText = Color(0xFF1A2342); // Dark
  static const Color secondaryText = Color(0xFF757575); // Grey
  static const Color accentOrange = Color(0xFFFF5F26); // HeatSense Orange

  // Risk Colors
  static const Color lowRisk = Color(0xFF10B981);
  static const Color mediumRisk = Color(0xFFF59E0B);
  static const Color highRisk = Color(0xFFF97316);
  static const Color criticalRisk = Color(0xFFEF4444);

  /// Get the light theme for the app
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: primaryBackground,
      cardColor: Colors.white,
      primaryColor: primaryText,
      canvasColor: secondaryText,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentOrange,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      
      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBackground,
        foregroundColor: primaryText,
        elevation: 0,
        centerTitle: true,
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentOrange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentOrange,
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentOrange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: criticalRisk),
        ),
        hintStyle: TextStyle(color: Colors.grey.shade500),
      ),
      
      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: accentOrange,
        unselectedItemColor: secondaryText,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      
      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  /// Get the dark theme for the app
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF121212),
      cardColor: const Color(0xFF1E1E1E),
      primaryColor: Colors.white,
      canvasColor: Colors.grey.shade400,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentOrange,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF121212),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      
      cardTheme: CardThemeData(
        color: const Color(0xFF1E1E1E),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentOrange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2A2A2A),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentOrange, width: 2),
        ),
      ),
    );
  }
}

// ===========================================
// Widget Extensions
// ===========================================

/// Extension on BuildContext for quick access to theme
extension ThemeContextExtension on BuildContext {
  /// Get the current theme data
  ThemeData get theme => Theme.of(this);

  /// Get the current color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Get the current text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Check if dark mode is active
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if device is in landscape mode
  bool get isLandscape =>
      MediaQuery.of(this).orientation == Orientation.landscape;

  /// Get safe area padding
  EdgeInsets get safeAreaPadding => MediaQuery.of(this).padding;

  // ===========================================
  // Theme-Aware Color Helpers
  // ===========================================
  
  /// Get theme-aware primary background color
  /// Light: Cream (#FFF9F5), Dark: Dark slate (#0F172A)
  Color get primaryBackground => isDarkMode 
      ? const Color(0xFF0F172A) 
      : Constants.primaryBackground;

  /// Get theme-aware primary text color
  /// Light: Dark navy (#1A2342), Dark: White
  Color get primaryText => isDarkMode 
      ? Colors.white 
      : Constants.primaryText;

  /// Get theme-aware secondary text color
  /// Light: Grey (#757575), Dark: Light grey (#B0B0B0)
  Color get secondaryText => isDarkMode 
      ? const Color(0xFFB0B0B0) 
      : Constants.secondaryText;

  /// Get theme-aware accent orange (same in both themes)
  Color get accentOrange => Constants.accentOrange;

  /// Get theme-aware card background color
  /// Light: White, Dark: Dark grey (#1E293B)
  Color get cardBackground => isDarkMode 
      ? const Color(0xFF1E293B) 
      : Colors.white;

  /// Get theme-aware surface color (for containers, etc.)
  /// Light: White, Dark: Slightly lighter than card (#334155)
  Color get surfaceColor => isDarkMode 
      ? const Color(0xFF334155) 
      : Colors.white;
}

// ===========================================
// Color Utilities
// ===========================================

/// Convert hex string to Color
Color hexToColor(String hex) {
  hex = hex.replaceAll('#', '');
  if (hex.length == 6) {
    hex = 'FF$hex';
  }
  return Color(int.parse(hex, radix: 16));
}

/// Get contrasting text color (black or white) for a background
Color getContrastingTextColor(Color background) {
  final luminance = background.computeLuminance();
  return luminance > 0.5 ? Colors.black : Colors.white;
}

/// Darken a color by a percentage
Color darken(Color color, [double amount = 0.1]) {
  assert(amount >= 0 && amount <= 1);
  final hsl = HSLColor.fromColor(color);
  final darkened = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
  return darkened.toColor();
}

/// Lighten a color by a percentage
Color lighten(Color color, [double amount = 0.1]) {
  assert(amount >= 0 && amount <= 1);
  final hsl = HSLColor.fromColor(color);
  final lightened = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
  return lightened.toColor();
}

