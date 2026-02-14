import 'package:json_annotation/json_annotation.dart';

part 'user_settings.g.dart';

/// User settings model - matches Supabase 'user_settings' table schema
/// 
/// Contains notification preferences, language settings, and location data.
/// All notification fields support Twilio/DLT SMS and push notification toggles.
@JsonSerializable(explicitToJson: true)
class UserSettings {
  /// User ID (foreign key to profiles)
  final String id;

  /// Dark mode preference
  @JsonKey(name: 'dark_mode', defaultValue: false)
  final bool darkMode;

  /// Master push notification toggle
  @JsonKey(name: 'push_notifications', defaultValue: true)
  final bool pushNotifications;

  /// High risk heat alerts (SMS + Push)
  @JsonKey(name: 'high_risk_alerts', defaultValue: true)
  final bool highRiskAlerts;

  /// Daily weather forecast notifications
  @JsonKey(name: 'daily_forecast', defaultValue: true)
  final bool dailyForecast;

  /// Health tips notifications
  @JsonKey(name: 'health_tips', defaultValue: true)
  final bool healthTips;

  /// SMS notifications enabled (requires DLT-compliant phone)
  /// Note: This field is not in the database schema, kept for backward compatibility
  @JsonKey(name: 'sms_notifications', includeFromJson: false, includeToJson: false, defaultValue: false)
  final bool smsNotifications;

  /// Preferred language code (en, hi, ta, mr)
  @JsonKey(defaultValue: 'en')
  final String language;

  /// Location permission granted
  @JsonKey(name: 'location_permission', defaultValue: false)
  final bool locationPermission;

  /// User's last known latitude
  final double? lat;

  /// User's last known longitude
  final double? lon;

  /// Preferred temperature unit (celsius, fahrenheit)
  /// Note: This field is not in the database schema, kept for backward compatibility
  @JsonKey(name: 'temp_unit', includeFromJson: false, includeToJson: false, defaultValue: 'celsius')
  final String tempUnit;

  /// Notification quiet hours start (0-23)
  /// Note: This field is not in the database schema, kept for backward compatibility
  @JsonKey(name: 'quiet_hours_start', includeFromJson: false, includeToJson: false)
  final int? quietHoursStart;

  /// Settings creation timestamp
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  /// Last update timestamp
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  const UserSettings({
    required this.id,
    this.darkMode = false,
    this.pushNotifications = true,
    this.highRiskAlerts = true,
    this.dailyForecast = true,
    this.healthTips = true,
    this.smsNotifications = false,
    this.language = 'en',
    this.locationPermission = false,
    this.lat,
    this.lon,
    this.tempUnit = 'celsius',
    this.quietHoursStart,
    this.createdAt,
    this.updatedAt,
  });

  /// Empty settings for initial/loading states
  factory UserSettings.empty() => const UserSettings(id: '');

  /// Default settings for a new user
  factory UserSettings.initial(String userId) => UserSettings(
        id: userId,
        darkMode: false,
        pushNotifications: true,
        highRiskAlerts: true,
        dailyForecast: true,
        healthTips: true,
        smsNotifications: false,
        language: 'en',
        locationPermission: false,
        tempUnit: 'celsius',
        createdAt: DateTime.now(),
      );

  /// Create from Supabase JSON response
  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  /// Convert to JSON for Supabase
  Map<String, dynamic> toJson() => _$UserSettingsToJson(this);

  /// Check if settings are empty/uninitialized
  bool get isEmpty => id.isEmpty;

  /// Check if user has location set
  bool get hasLocation => lat != null && lon != null;

  /// Check if any notifications are enabled
  bool get hasAnyNotifications =>
      pushNotifications && (highRiskAlerts || dailyForecast || healthTips);

  /// Check if currently in quiet hours
  /// Note: quiet_hours_end removed from schema, only checking start time
  bool get isQuietHours {
    if (quietHoursStart == null) return false;
    final now = DateTime.now().hour;
    // Simple check: if current hour is before start time, we're in quiet hours
    // This is a simplified version since end time is not available
    return now < quietHoursStart!;
  }

  /// Create a copy with updated fields
  UserSettings copyWith({
    String? id,
    bool? darkMode,
    bool? pushNotifications,
    bool? highRiskAlerts,
    bool? dailyForecast,
    bool? healthTips,
    bool? smsNotifications,
    String? language,
    bool? locationPermission,
    double? lat,
    double? lon,
    String? tempUnit,
    int? quietHoursStart,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      id: id ?? this.id,
      darkMode: darkMode ?? this.darkMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      highRiskAlerts: highRiskAlerts ?? this.highRiskAlerts,
      dailyForecast: dailyForecast ?? this.dailyForecast,
      healthTips: healthTips ?? this.healthTips,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      language: language ?? this.language,
      locationPermission: locationPermission ?? this.locationPermission,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      tempUnit: tempUnit ?? this.tempUnit,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() => 'UserSettings(id: $id, lang: $language, dark: $darkMode)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettings &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

