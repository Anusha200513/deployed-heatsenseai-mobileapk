import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'risk_result.g.dart';

/// Risk level enumeration for type-safe risk handling
enum RiskLevel {
  @JsonValue('Low')
  low,
  @JsonValue('Medium')
  medium,
  @JsonValue('High')
  high,
  @JsonValue('Critical')
  critical;

  /// Get display string
  String get displayName {
    switch (this) {
      case RiskLevel.low:
        return 'Low';
      case RiskLevel.medium:
        return 'Medium';
      case RiskLevel.high:
        return 'High';
      case RiskLevel.critical:
        return 'Critical';
    }
  }

  /// Get color for this risk level
  Color get color {
    switch (this) {
      case RiskLevel.low:
        return const Color(0xFF10B981); // Green
      case RiskLevel.medium:
        return const Color(0xFFF59E0B); // Amber
      case RiskLevel.high:
        return const Color(0xFFF97316); // Orange
      case RiskLevel.critical:
        return const Color(0xFFEF4444); // Red
    }
  }

  /// Get hex color string
  String get colorHex {
    switch (this) {
      case RiskLevel.low:
        return '#10B981';
      case RiskLevel.medium:
        return '#F59E0B';
      case RiskLevel.high:
        return '#F97316';
      case RiskLevel.critical:
        return '#EF4444';
    }
  }

  /// Create from string (case-insensitive)
  static RiskLevel fromString(String? value) {
    if (value == null) return RiskLevel.low;
    switch (value.toLowerCase()) {
      case 'low':
        return RiskLevel.low;
      case 'medium':
        return RiskLevel.medium;
      case 'high':
        return RiskLevel.high;
      case 'critical':
        return RiskLevel.critical;
      default:
        return RiskLevel.low;
    }
  }

  /// Create from score (0-100)
  static RiskLevel fromScore(int score) {
    if (score <= 30) return RiskLevel.low;
    if (score <= 60) return RiskLevel.medium;
    if (score <= 80) return RiskLevel.high;
    return RiskLevel.critical;
  }

  /// Get the primary color for this risk level
  Color get primaryColor => color;

  /// Get a lighter shade for backgrounds
  Color get backgroundColor {
    switch (this) {
      case RiskLevel.low:
        return const Color(0xFFD1FAE5); // Light green
      case RiskLevel.medium:
        return const Color(0xFFFEF3C7); // Light amber
      case RiskLevel.high:
        return const Color(0xFFFFEDD5); // Light orange
      case RiskLevel.critical:
        return const Color(0xFFFEE2E2); // Light red
    }
  }

  /// Get a medium shade for borders
  Color get borderColor {
    switch (this) {
      case RiskLevel.low:
        return const Color(0xFF6EE7B7);
      case RiskLevel.medium:
        return const Color(0xFFFCD34D);
      case RiskLevel.high:
        return const Color(0xFFFDBA74);
      case RiskLevel.critical:
        return const Color(0xFFFCA5A5);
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

  /// Get gradient colors for backgrounds
  List<Color> get gradientColors {
    switch (this) {
      case RiskLevel.low:
        return [const Color(0xFF10B981), const Color(0xFF34D399)];
      case RiskLevel.medium:
        return [const Color(0xFFF59E0B), const Color(0xFFFBBF24)];
      case RiskLevel.high:
        return [const Color(0xFFF97316), const Color(0xFFFB923C)];
      case RiskLevel.critical:
        return [const Color(0xFFEF4444), const Color(0xFFF87171)];
    }
  }
}

/// Risk calculation result - matches React app's risk calculation output
/// 
/// This model holds the computed risk score and associated metadata.
/// Used throughout the app for displaying risk status and triggering alerts.
@JsonSerializable()
class RiskResult {
  /// Risk score from 0-100
  final int score;

  /// Risk level (Low, Medium, High, Critical)
  final RiskLevel level;

  /// Hex color code for the risk level
  @JsonKey(name: 'color_hex')
  final String colorHex;

  /// Temperature adjusted for housing type (feels_like + housing penalty)
  @JsonKey(name: 'adjusted_temp')
  final double adjustedTemp;

  /// Timestamp when risk was calculated
  @JsonKey(name: 'calculated_at')
  final DateTime calculatedAt;

  /// Contributing factors (for debugging/display)
  final Map<String, int>? factors;

  const RiskResult({
    required this.score,
    required this.level,
    required this.colorHex,
    required this.adjustedTemp,
    required this.calculatedAt,
    this.factors,
  });

  /// Empty result for initial/loading states
  factory RiskResult.empty() => RiskResult(
        score: 0,
        level: RiskLevel.low,
        colorHex: '#10B981',
        adjustedTemp: 0,
        calculatedAt: DateTime.now(),
      );

  /// Initial result (alias for empty)
  factory RiskResult.initial() => RiskResult.empty();

  /// Create from JSON
  factory RiskResult.fromJson(Map<String, dynamic> json) =>
      _$RiskResultFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$RiskResultToJson(this);

  /// Get Flutter Color object from hex string
  Color get color {
    final hex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  /// Check if risk is high or critical
  bool get isHighRisk => level == RiskLevel.high || level == RiskLevel.critical;

  /// Check if risk is critical
  bool get isCritical => level == RiskLevel.critical;

  /// Check if risk requires immediate action
  bool get requiresAlert => score >= 60;

  /// Get user-friendly risk description
  String get description {
    switch (level) {
      case RiskLevel.low:
        return 'Heat risk is low. Normal activities are safe.';
      case RiskLevel.medium:
        return 'Moderate heat risk. Stay hydrated and take precautions.';
      case RiskLevel.high:
        return 'High heat risk! Limit outdoor activities and stay cool.';
      case RiskLevel.critical:
        return 'CRITICAL heat risk! Avoid outdoor exposure. Seek air-conditioned spaces.';
    }
  }

  /// Get short status text
  String get statusText => '${level.displayName} Risk';

  /// Create a copy with updated fields
  RiskResult copyWith({
    int? score,
    RiskLevel? level,
    String? colorHex,
    double? adjustedTemp,
    DateTime? calculatedAt,
    Map<String, int>? factors,
  }) {
    return RiskResult(
      score: score ?? this.score,
      level: level ?? this.level,
      colorHex: colorHex ?? this.colorHex,
      adjustedTemp: adjustedTemp ?? this.adjustedTemp,
      calculatedAt: calculatedAt ?? this.calculatedAt,
      factors: factors ?? this.factors,
    );
  }

  @override
  String toString() => 'RiskResult(score: $score, level: ${level.displayName})';
}

