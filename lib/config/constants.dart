import 'package:flutter/material.dart';

/// App-wide constants - matches React app configuration
class Constants {
  // ===========================================
  // API Base URLs
  // ===========================================
  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String openMeteoBaseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const String overpassApiUrl = 'https://overpass-api.de/api/interpreter';
  static const String groqApiUrl = 'https://api.groq.com/openai/v1/chat/completions';

  // ===========================================
  // Cache Durations (in milliseconds) - MUST MATCH REACT APP
  // ===========================================
  static const int weatherCacheDuration = 10 * 60 * 1000; // 10 minutes
  static const int advisoryCacheDuration = 60 * 60 * 1000; // 1 hour
  static const int heatmapCacheDuration = 10 * 60 * 1000; // 10 minutes

  // ===========================================
  // Supported Cities for Weather
  // ===========================================
  static const List<String> supportedCities = [
    'Delhi',
    'Mumbai',
    'Bangalore',
    'Chennai',
    'Kolkata',
    'Hyderabad',
    'Pune',
    'Ahmedabad',
  ];

  // ===========================================
  // Supported Languages
  // ===========================================
  static const List<String> supportedLanguages = ['en', 'hi', 'ta', 'mr'];

  static const Map<String, String> languageNames = {
    'en': 'English',
    'hi': 'हिंदी',
    'ta': 'தமிழ்',
    'mr': 'मराठी',
  };

  // ===========================================
  // Risk Level Thresholds - MUST MATCH REACT APP
  // ===========================================
  static const int lowRiskMax = 30;
  static const int mediumRiskMax = 60;
  static const int highRiskMax = 80;
  // Above 80 = Critical

  // ===========================================
  // Risk Level Colors (Hex) - MUST MATCH REACT APP
  // ===========================================
  static const String lowRiskColorHex = '#10B981'; // Green
  static const String mediumRiskColorHex = '#F59E0B'; // Amber
  static const String highRiskColorHex = '#F97316'; // Orange
  static const String criticalRiskColorHex = '#EF4444'; // Red

  // ===========================================
  // Risk Level Colors (Flutter Color objects)
  // ===========================================
  static const Color lowRiskColor = Color(0xFF10B981);
  static const Color mediumRiskColor = Color(0xFFF59E0B);
  static const Color highRiskColor = Color(0xFFF97316);
  static const Color criticalRiskColor = Color(0xFFEF4444);

  /// Get Flutter Color from risk level string
  static Color getRiskColor(String level) {
    switch (level.toLowerCase()) {
      case 'low':
        return lowRiskColor;
      case 'medium':
        return mediumRiskColor;
      case 'high':
        return highRiskColor;
      case 'critical':
        return criticalRiskColor;
      default:
        return lowRiskColor;
    }
  }

  /// Get hex color string from risk level
  static String getRiskColorHex(String level) {
    switch (level.toLowerCase()) {
      case 'low':
        return lowRiskColorHex;
      case 'medium':
        return mediumRiskColorHex;
      case 'high':
        return highRiskColorHex;
      case 'critical':
        return criticalRiskColorHex;
      default:
        return lowRiskColorHex;
    }
  }

  // ===========================================
  // Housing Types (for indoor temp calculation)
  // ===========================================
  static const List<String> housingTypes = [
    'concrete',
    'tin_sheet',
    'asbestos',
    'tiled',
    'hut',
  ];

  static const Map<String, String> housingTypeLabels = {
    'concrete': 'Concrete/RCC',
    'tin_sheet': 'Metal/Tin Sheet',
    'asbestos': 'Asbestos Sheet',
    'tiled': 'Tiled Roof',
    'hut': 'Thatched/Hut',
  };

  // ===========================================
  // Occupation Categories
  // ===========================================
  static const List<String> occupations = [
    'outdoor_worker',
    'delivery',
    'construction',
    'student',
    'homemaker',
    'indoor_office',
    'senior_citizen',
    'pregnant_woman',
    'other',
  ];

  static const Map<String, String> occupationLabels = {
    'outdoor_worker': 'Outdoor Worker',
    'delivery': 'Delivery Personnel',
    'construction': 'Construction Worker',
    'student': 'Student',
    'homemaker': 'Homemaker',
    'indoor_office': 'Indoor/Office Worker',
    'senior_citizen': 'Senior Citizen',
    'pregnant_woman': 'Pregnant Woman',
    'other': 'Other',
  };

  // ===========================================
  // Health Conditions
  // ===========================================
  static const List<String> healthConditions = [
    'heart_disease',
    'diabetes',
    'respiratory',
    'hypertension',
    'kidney_disease',
    'none',
  ];

  static const Map<String, String> healthConditionLabels = {
    'heart_disease': 'Heart Disease',
    'diabetes': 'Diabetes',
    'respiratory': 'Respiratory Issues',
    'hypertension': 'High Blood Pressure',
    'kidney_disease': 'Kidney Disease',
    'none': 'None',
  };

  // ===========================================
  // App Theme Colors (matching existing UI)
  // ===========================================
  static const Color primaryBackground = Color(0xFFFFF9F5); // Cream
  static const Color primaryText = Color(0xFF1A2342); // Dark
  static const Color secondaryText = Color(0xFF757575); // Grey
  static const Color accentOrange = Color(0xFFFF5F26); // HeatSense Orange
}

