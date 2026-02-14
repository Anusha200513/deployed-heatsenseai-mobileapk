import '../config/constants.dart';
import '../models/models.dart';

/// Risk Calculator Service
/// 
/// CRITICAL: This MUST match the React app's calculation exactly
/// Source: React app's src/services/riskCalculator.js
/// 
/// The risk score is calculated based on:
/// - Temperature (adjusted for housing type)
/// - Humidity
/// - User age
/// - Occupation
/// - Health conditions
class RiskCalculator {
  /// Normalize string for comparison (lowercase, trimmed)
  static String _norm(String? str) {
    return (str ?? '').trim().toLowerCase();
  }

  /// Get indoor temperature penalty based on housing/roof type
  /// 
  /// EXACT MATCH with React: getIndoorTempPenalty()
  /// 
  /// Tin sheet roofs can be 3-5°C hotter inside
  /// Asbestos sheets retain heat moderately
  /// Thatched roofs actually provide cooling
  static double getIndoorTempPenalty(String? housingType) {
    if (housingType == null || housingType.isEmpty) return 0;

    final normalized = housingType.trim().toLowerCase();

    switch (normalized) {
      case 'tin_sheet':
        return 4.0; // Metal roofs get very hot
      case 'asbestos':
        return 2.0; // Asbestos retains heat moderately
      case 'hut':
      case 'thatched':
        return -1.0; // Natural materials provide some cooling
      case 'concrete':
      case 'tiled':
      default:
        return 0.0; // Standard construction
    }
  }

  /// Calculate risk score from user profile and weather data
  /// 
  /// EXACT MATCH with React: calculateRiskScore()
  /// 
  /// Returns a RiskResult with:
  /// - score: 0-100 integer
  /// - level: Low/Medium/High/Critical
  /// - colorHex: Color for UI display
  /// - adjustedTemp: Temperature adjusted for housing
  static RiskResult calculateRisk(UserProfile? userData, CurrentWeather? weatherData) {
    // Return safe default if data is missing
    if (userData == null || userData.isEmpty || weatherData == null) {
      return RiskResult(
        score: 0,
        level: RiskLevel.low,
        colorHex: Constants.lowRiskColorHex,
        adjustedTemp: 0,
        calculatedAt: DateTime.now(),
        factors: {'error': 0},
      );
    }

    // Extract weather data
    final feels = weatherData.feelsLike.toDouble();
    final hum = weatherData.humidity;

    // Extract user data
    final age = userData.age ?? 0;
    final occ = _norm(userData.occupation);
    final conds = userData.healthConditions.map(_norm).toList();
    final housingType = userData.housingType;

    // Calculate adjusted temperature based on housing type
    final tempPenalty = getIndoorTempPenalty(housingType);
    final adjustedTemp = feels + tempPenalty;

    // Track contributing factors for debugging
    final factors = <String, int>{};
    int score = 0;

    // ===========================================
    // Temperature scoring - EXACT MATCH with React
    // ===========================================
    int tempScore = 0;
    if (adjustedTemp > 45) {
      tempScore = 40;
    } else if (adjustedTemp >= 40) {
      tempScore = 30;
    } else if (adjustedTemp >= 35) {
      tempScore = 20;
    } else if (adjustedTemp >= 30) {
      tempScore = 10;
    }
    score += tempScore;
    factors['temperature'] = tempScore;

    // ===========================================
    // Humidity scoring - EXACT MATCH with React
    // ===========================================
    int humidityScore = 0;
    if (hum > 70) {
      humidityScore = 10;
    }
    score += humidityScore;
    factors['humidity'] = humidityScore;

    // ===========================================
    // Age scoring - EXACT MATCH with React
    // ===========================================
    int ageScore = 0;
    if (age < 5 || age > 60) {
      ageScore = 20; // Very young or elderly are most vulnerable
    } else if ((age >= 5 && age <= 18) || (age >= 50 && age <= 60)) {
      ageScore = 10; // Children and older adults are somewhat vulnerable
    }
    score += ageScore;
    factors['age'] = ageScore;

    // ===========================================
    // Occupation-based risk scoring - EXACT MATCH with React
    // ===========================================
    int occScore = 0;
    if (occ.contains('outdoor') ||
        occ.contains('delivery') ||
        occ.contains('construction')) {
      occScore = 20; // High outdoor exposure
    } else if (occ.contains('pregnant')) {
      occScore = 25; // Pregnant women are highly vulnerable
    } else if (occ.contains('senior')) {
      occScore = 20; // Seniors are highly vulnerable
    } else if (occ.contains('student')) {
      occScore = 10; // Students may have outdoor activities
    } else if (occ.contains('homemaker')) {
      occScore = 5; // Mostly indoors but may lack AC
    } else if (occ.contains('indoor') || occ.contains('office')) {
      occScore = 5; // Low exposure if indoors
    }
    score += occScore;
    factors['occupation'] = occScore;

    // ===========================================
    // Health conditions scoring - EXACT MATCH with React
    // ===========================================
    final chronicKeys = ['heart', 'diabetes', 'respiratory', 'bp', 'hypertension'];
    int chronicCount = 0;

    for (final cond in conds) {
      for (final key in chronicKeys) {
        if (cond.contains(key)) {
          chronicCount++;
          break; // Count each condition only once
        }
      }
    }

    final healthScore = chronicCount * 15; // 15 points per condition
    score += healthScore;
    factors['health_conditions'] = healthScore;
    factors['chronic_count'] = chronicCount;

    // ===========================================
    // Clamp score to 0-100
    // ===========================================
    if (score < 0) score = 0;
    if (score > 100) score = 100;

    // Determine risk level and color
    final level = getRiskLevel(score);
    final color = getRiskColorHex(level);

    return RiskResult(
      score: score,
      level: level,
      colorHex: color,
      adjustedTemp: adjustedTemp,
      calculatedAt: DateTime.now(),
      factors: factors,
    );
  }

  /// Get risk level from score
  /// 
  /// EXACT MATCH with React: getRiskLevel()
  /// 
  /// Thresholds:
  /// - 0-30: Low
  /// - 31-60: Medium
  /// - 61-80: High
  /// - 81-100: Critical
  static RiskLevel getRiskLevel(int score) {
    if (score <= Constants.lowRiskMax) return RiskLevel.low;
    if (score <= Constants.mediumRiskMax) return RiskLevel.medium;
    if (score <= Constants.highRiskMax) return RiskLevel.high;
    return RiskLevel.critical;
  }

  /// Get risk color hex from level
  /// 
  /// EXACT MATCH with React: getRiskColor()
  static String getRiskColorHex(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return Constants.lowRiskColorHex;
      case RiskLevel.medium:
        return Constants.mediumRiskColorHex;
      case RiskLevel.high:
        return Constants.highRiskColorHex;
      case RiskLevel.critical:
        return Constants.criticalRiskColorHex;
    }
  }

  /// Get human-readable risk description
  static String getRiskDescription(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'Heat risk is low. Normal activities are safe.';
      case RiskLevel.medium:
        return 'Moderate heat risk. Stay hydrated and take precautions.';
      case RiskLevel.high:
        return 'High heat risk! Limit outdoor activities and stay cool.';
      case RiskLevel.critical:
        return 'CRITICAL! Avoid outdoor exposure. Seek air-conditioned spaces immediately.';
    }
  }

  /// Get recommended actions based on risk level
  static List<String> getRecommendedActions(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return [
          'Stay hydrated throughout the day',
          'Monitor weather updates',
          'Normal outdoor activities are safe',
        ];
      case RiskLevel.medium:
        return [
          'Drink water every 30 minutes',
          'Take breaks in shade or AC',
          'Wear light, breathable clothing',
          'Avoid peak sun hours (12-4 PM)',
        ];
      case RiskLevel.high:
        return [
          'Drink water every 15-20 minutes',
          'Minimize outdoor exposure',
          'Stay in air-conditioned spaces',
          'Wear loose, light-colored clothing',
          'Watch for heat exhaustion symptoms',
        ];
      case RiskLevel.critical:
        return [
          'AVOID all outdoor activities',
          'Stay in air-conditioned areas',
          'Drink water continuously',
          'Check on elderly and vulnerable persons',
          'Seek medical help if feeling unwell',
          'Know the nearest cooling center',
        ];
    }
  }

  /// Calculate quick risk estimate from temperature only
  /// Useful for heatmap display where user data isn't available
  static RiskLevel estimateRiskFromTemp(int temperature) {
    if (temperature >= 45) return RiskLevel.critical;
    if (temperature >= 40) return RiskLevel.high;
    if (temperature >= 35) return RiskLevel.medium;
    return RiskLevel.low;
  }
}

