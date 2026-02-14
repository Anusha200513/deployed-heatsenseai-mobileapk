import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import '../config/constants.dart';

// ===========================================
// Temperature Formatting
// ===========================================

/// Format temperature with degree symbol
/// Returns '--°C' for null values
String formatTemp(num? temp, {bool showUnit = true}) {
  if (temp == null) return showUnit ? '--°C' : '--';
  final rounded = temp.round();
  return showUnit ? '$rounded°C' : '$rounded';
}

/// Format temperature range (min - max)
String formatTempRange(num? min, num? max) {
  if (min == null && max == null) return '--';
  if (min == null) return '↑${formatTemp(max)}';
  if (max == null) return '↓${formatTemp(min)}';
  return '${min.round()}° - ${max.round()}°';
}

/// Format feels like temperature with context
String formatFeelsLike(num? feelsLike, num? actual) {
  if (feelsLike == null) return 'Feels like --';
  final diff = (feelsLike - (actual ?? feelsLike)).round();
  if (diff > 2) return 'Feels ${feelsLike.round()}°C (warmer)';
  if (diff < -2) return 'Feels ${feelsLike.round()}°C (cooler)';
  return 'Feels ${feelsLike.round()}°C';
}

// ===========================================
// Distance Formatting
// ===========================================

/// Format distance in meters to human-readable format
/// - Under 1000m: shows meters (e.g., "850m")
/// - 1km+: shows kilometers with 1 decimal (e.g., "2.5km")
String formatDistance(int? meters) {
  if (meters == null) return '--';
  if (meters < 1000) {
    return '${meters}m';
  }
  final km = meters / 1000;
  if (km < 10) {
    return '${km.toStringAsFixed(1)}km';
  }
  return '${km.round()}km';
}

/// Format distance with "away" suffix
String formatDistanceAway(int? meters) {
  if (meters == null) return 'Distance unknown';
  return '${formatDistance(meters)} away';
}

/// Format walking time estimate (average 5 km/h)
String formatWalkingTime(int? meters) {
  if (meters == null) return '--';
  final minutes = (meters / 83.33).round(); // 5km/h = 83.33m/min
  if (minutes < 1) return '< 1 min walk';
  if (minutes < 60) return '$minutes min walk';
  final hours = minutes ~/ 60;
  final remainingMins = minutes % 60;
  if (remainingMins == 0) return '$hours hr walk';
  return '$hours hr $remainingMins min walk';
}

// ===========================================
// Percentage & Number Formatting
// ===========================================

/// Format percentage with % symbol
String formatPercent(num? value, {int decimals = 0}) {
  if (value == null) return '--%';
  if (decimals == 0) return '${value.round()}%';
  return '${value.toStringAsFixed(decimals)}%';
}

/// Format humidity with appropriate context
String formatHumidity(int? humidity) {
  if (humidity == null) return 'Humidity: --';
  String level;
  if (humidity < 30) {
    level = 'Low';
  } else if (humidity < 60) {
    level = 'Comfortable';
  } else if (humidity < 80) {
    level = 'High';
  } else {
    level = 'Very High';
  }
  return '$humidity% ($level)';
}

/// Format wind speed with unit
String formatWindSpeed(num? speed, {String unit = 'm/s'}) {
  if (speed == null) return '-- $unit';
  return '${speed.toStringAsFixed(1)} $unit';
}

/// Format risk score with level
String formatRiskScore(int? score, {bool showLevel = true}) {
  if (score == null) return '--';
  if (!showLevel) return '$score/100';
  final level = RiskLevel.fromScore(score);
  return '$score/100 (${level.displayName})';
}

// ===========================================
// Date & Time Formatting
// ===========================================

/// Get greeting based on time of day
String getGreeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good Morning';
  if (hour < 18) return 'Good Afternoon';
  return 'Good Evening';
}

/// Time-based theme data for weather card
class TimeBasedTheme {
  final List<Color> gradientColors;
  final Color textColor;
  final String timeOfDay;

  const TimeBasedTheme({
    required this.gradientColors,
    required this.textColor,
    required this.timeOfDay,
  });
}

/// Get time-based theme for weather card
/// Morning (06:00-11:00): Soft Yellow/Gold gradient
/// Day (11:00-17:00): Sky Blue gradient
/// Evening (17:00-20:00): Sunset Orange/Pink gradient
/// Night (20:00-06:00): Deep Midnight Blue gradient
TimeBasedTheme getTimeBasedTheme() {
  final hour = DateTime.now().hour;
  
  if (hour >= 6 && hour < 11) {
    // Morning: Soft Yellow/Gold gradient
    return const TimeBasedTheme(
      gradientColors: [
        Color(0xFFFFFDF3), // Very soft cream-yellow
        Color(0xFFFFF3C4), // Gentle warm gold
      ],
      textColor: Color(0xFF1A2342), // Dark text
      timeOfDay: 'Morning',
    );
  } else if (hour >= 11 && hour < 17) {
    // Day: Sky Blue gradient
    return const TimeBasedTheme(
      gradientColors: [
        Color(0xFFE0F2FF), // Pale sky blue
        Color(0xFFB3E0FF), // Soft light blue
      ],
      textColor: Color(0xFF1A2342), // Dark text
      timeOfDay: 'Day',
    );
  } else if (hour >= 17 && hour < 20) {
    // Evening: Sunset Orange/Pink gradient
    // Use dark text for better contrast on the soft pastel background
    return const TimeBasedTheme(
      gradientColors: [
        Color(0xFFFFF1E6), // Soft peach
        Color(0xFFFFD6E7), // Light pink
      ],
      textColor: Color(0xFF1A2342), // Deep navy text
      timeOfDay: 'Evening',
    );
  } else {
    // Night: Deep Midnight Blue gradient
    return const TimeBasedTheme(
      gradientColors: [
        Color(0xFF111827), // Soft charcoal navy
        Color(0xFF1F2937), // Gentle slate blue
      ],
      textColor: Colors.white, // White text
      timeOfDay: 'Night',
    );
  }
}

/// Check if current time is peak heat hours (12 PM - 4 PM)
bool isPeakHeatHours() {
  final hour = DateTime.now().hour;
  return hour >= 12 && hour <= 16;
}

/// Get current hour in 12-hour format
String getCurrentTime12h() {
  return DateFormat('h:mm a').format(DateTime.now());
}

/// Format DateTime to readable string
String formatDateTime(DateTime? dateTime, {String format = 'MMM d, h:mm a'}) {
  if (dateTime == null) return '--';
  return DateFormat(format).format(dateTime);
}

/// Format time ago (e.g., "5 min ago", "2 hours ago")
String formatTimeAgo(DateTime? dateTime) {
  if (dateTime == null) return '--';
  final diff = DateTime.now().difference(dateTime);
  
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} hr ago';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  return DateFormat('MMM d').format(dateTime);
}

/// Format cache age for debugging
String formatCacheAge(int? seconds) {
  if (seconds == null || seconds < 0) return 'No cache';
  if (seconds < 60) return '${seconds}s old';
  if (seconds < 3600) return '${seconds ~/ 60}m old';
  return '${seconds ~/ 3600}h old';
}

// ===========================================
// String Formatting
// ===========================================

/// Capitalize first letter of string
String capitalize(String? str) {
  if (str == null || str.isEmpty) return '';
  return str[0].toUpperCase() + str.substring(1).toLowerCase();
}

/// Capitalize each word in string
String capitalizeWords(String? str) {
  if (str == null || str.isEmpty) return '';
  return str.split(' ').map(capitalize).join(' ');
}

/// Truncate string with ellipsis
String truncate(String? str, int maxLength) {
  if (str == null) return '';
  if (str.length <= maxLength) return str;
  return '${str.substring(0, maxLength - 3)}...';
}

/// Get user's first name from full name
String getFirstName(String? fullName) {
  if (fullName == null || fullName.isEmpty) return 'User';
  return fullName.split(' ').first;
}

/// Format phone number for display (without country code)
String formatPhoneDisplay(String? phone) {
  if (phone == null || phone.isEmpty) return '--';
  // Remove +91 prefix if present
  if (phone.startsWith('+91')) {
    phone = phone.substring(3);
  }
  // Format as XXXXX XXXXX
  if (phone.length == 10) {
    return '${phone.substring(0, 5)} ${phone.substring(5)}';
  }
  return phone;
}

// ===========================================
// UI Helpers
// ===========================================

/// Show a SnackBar with error message from ServiceException
void showErrorSnackBar(BuildContext context, String message, {Duration? duration}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
      backgroundColor: Constants.criticalRiskColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: duration ?? const Duration(seconds: 4),
      action: SnackBarAction(
        label: 'Dismiss',
        textColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
    ),
  );
}

/// Show a success SnackBar
void showSuccessSnackBar(BuildContext context, String message, {Duration? duration}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
      backgroundColor: Constants.lowRiskColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: duration ?? const Duration(seconds: 3),
    ),
  );
}

/// Show a warning SnackBar
void showWarningSnackBar(BuildContext context, String message, {Duration? duration}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.warning_amber_outlined, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
      backgroundColor: Constants.mediumRiskColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: duration ?? const Duration(seconds: 4),
    ),
  );
}

/// Show loading indicator overlay
void showLoadingOverlay(BuildContext context, {String? message}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Constants.accentOrange),
              ),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Constants.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Hide loading overlay
void hideLoadingOverlay(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pop();
}

// ===========================================
// Validation Helpers
// ===========================================

/// Validate email format
bool isValidEmail(String? email) {
  if (email == null || email.isEmpty) return false;
  final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
  return regex.hasMatch(email);
}

/// Validate Indian phone number
bool isValidIndianPhone(String? phone) {
  if (phone == null || phone.isEmpty) return false;
  // With or without +91, 10 digits starting with 6-9
  final regex = RegExp(r'^(\+91)?[6-9]\d{9}$');
  return regex.hasMatch(phone.replaceAll(' ', ''));
}

/// Validate password strength
String? validatePassword(String? password) {
  if (password == null || password.isEmpty) {
    return 'Password is required';
  }
  if (password.length < 6) {
    return 'Password must be at least 6 characters';
  }
  return null; // Valid
}

/// Validate age (1-100 range for HeatSense AI)
String? validateAge(String? age) {
  if (age == null || age.isEmpty) {
    return 'Age is required';
  }
  final parsed = int.tryParse(age);
  if (parsed == null) {
    return 'Please enter a valid number';
  }
  if (parsed < 1 || parsed > 100) {
    return 'Age must be between 1 and 100';
  }
  return null; // Valid
}

