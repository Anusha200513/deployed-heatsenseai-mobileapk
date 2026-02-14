import 'package:json_annotation/json_annotation.dart';

part 'cooling_center.g.dart';

/// Cooling center / shelter location
/// 
/// Represents a nearby public facility where users can seek shelter
/// from extreme heat. Data sourced from OpenStreetMap via Overpass API.
@JsonSerializable()
class CoolingCenter {
  /// Unique identifier (OSM node ID)
  final String id;

  /// Name of the facility
  final String name;

  /// Type of facility (Community Center, Library, Mall, Hospital, etc.)
  final String type;

  /// Latitude coordinate
  final double lat;

  /// Longitude coordinate
  final double lon;

  /// Distance from user in meters
  final int distance;

  /// Full street address
  final String? address;

  /// Phone number
  final String? phone;

  /// Website URL
  final String? website;

  /// Opening hours (OSM format)
  @JsonKey(name: 'opening_hours')
  final String? openingHours;

  /// Whether facility has air conditioning
  @JsonKey(name: 'has_ac')
  final bool? hasAc;

  /// Whether facility has drinking water
  @JsonKey(name: 'has_water')
  final bool? hasWater;

  /// Accessibility features
  final String? accessibility;

  /// Additional notes
  final String? notes;

  const CoolingCenter({
    required this.id,
    required this.name,
    required this.type,
    required this.lat,
    required this.lon,
    required this.distance,
    this.address,
    this.phone,
    this.website,
    this.openingHours,
    this.hasAc,
    this.hasWater,
    this.accessibility,
    this.notes,
  });

  /// Empty cooling center for initial states
  factory CoolingCenter.empty() => const CoolingCenter(
        id: '',
        name: 'Loading...',
        type: 'Unknown',
        lat: 0,
        lon: 0,
        distance: 0,
      );

  /// Create from JSON
  factory CoolingCenter.fromJson(Map<String, dynamic> json) =>
      _$CoolingCenterFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$CoolingCenterToJson(this);

  /// Get distance in human-readable format
  String get distanceText {
    if (distance < 1000) {
      return '${distance}m';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)}km';
    }
  }

  /// Get Google Maps URL for directions
  String getDirectionsUrl({double? userLat, double? userLon}) {
    if (userLat != null && userLon != null) {
      return 'https://www.google.com/maps/dir/?api=1&origin=$userLat,$userLon&destination=$lat,$lon';
    }
    return 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
  }

  /// Get icon name based on facility type
  String get iconName {
    switch (type.toLowerCase()) {
      case 'community center':
        return 'groups';
      case 'library':
        return 'library_books';
      case 'shopping mall':
      case 'mall':
        return 'store';
      case 'hospital':
        return 'local_hospital';
      case 'clinic':
        return 'medical_services';
      case 'public park':
      case 'park':
        return 'park';
      case 'railway station':
        return 'train';
      case 'bus station':
        return 'directions_bus';
      case 'place of worship':
      case 'temple':
      case 'mosque':
      case 'church':
        return 'place';
      default:
        return 'location_on';
    }
  }

  /// Check if empty/invalid
  bool get isEmpty => id.isEmpty;

  /// Create a copy with updated fields
  CoolingCenter copyWith({
    String? id,
    String? name,
    String? type,
    double? lat,
    double? lon,
    int? distance,
    String? address,
    String? phone,
    String? website,
    String? openingHours,
    bool? hasAc,
    bool? hasWater,
    String? accessibility,
    String? notes,
  }) {
    return CoolingCenter(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      distance: distance ?? this.distance,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      openingHours: openingHours ?? this.openingHours,
      hasAc: hasAc ?? this.hasAc,
      hasWater: hasWater ?? this.hasWater,
      accessibility: accessibility ?? this.accessibility,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() => 'CoolingCenter($name, $distanceText away)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoolingCenter &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// City weather data for heatmap display
@JsonSerializable()
class CityWeather {
  /// City name
  final String name;

  /// Latitude coordinate
  final double lat;

  /// Longitude coordinate
  final double lon;

  /// Current temperature in Celsius
  final int temp;

  /// State/Region name
  final String? state;

  /// Last updated timestamp
  @JsonKey(name: 'last_updated')
  final DateTime? lastUpdated;

  const CityWeather({
    required this.name,
    required this.lat,
    required this.lon,
    required this.temp,
    this.state,
    this.lastUpdated,
  });

  /// Empty city weather
  factory CityWeather.empty() => CityWeather(
        name: 'Unknown',
        lat: 0,
        lon: 0,
        temp: 0,
        lastUpdated: DateTime.now(),
      );

  /// Create from JSON
  factory CityWeather.fromJson(Map<String, dynamic> json) =>
      _$CityWeatherFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$CityWeatherToJson(this);

  /// Create from Open-Meteo API response
  factory CityWeather.fromOpenMeteo(
    Map<String, dynamic> json,
    String cityName,
    double lat,
    double lon,
  ) {
    final temp = json['current']?['temperature_2m'] as num?;
    return CityWeather(
      name: cityName,
      lat: lat,
      lon: lon,
      temp: temp?.round() ?? 35,
      lastUpdated: DateTime.now(),
    );
  }

  /// Check if this is an empty/placeholder city
  bool get isEmpty => name == 'Unknown' || name.isEmpty;

  /// Check if temperature is in critical range
  bool get isCritical => temp >= 45;

  /// Check if temperature is high
  bool get isHigh => temp >= 40;

  /// Check if temperature is moderate
  bool get isModerate => temp >= 35;

  /// Get heat intensity level (0-3)
  int get heatLevel {
    if (temp >= 45) return 3; // Critical
    if (temp >= 40) return 2; // High
    if (temp >= 35) return 1; // Moderate
    return 0; // Low
  }

  /// Create a copy with updated fields
  CityWeather copyWith({
    String? name,
    double? lat,
    double? lon,
    int? temp,
    String? state,
    DateTime? lastUpdated,
  }) {
    return CityWeather(
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      temp: temp ?? this.temp,
      state: state ?? this.state,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  String toString() => 'CityWeather($name: $temp°C)';
}

/// User location data for location logging
@JsonSerializable()
class UserLocation {
  /// User ID
  @JsonKey(name: 'user_id')
  final String userId;

  /// Current latitude
  @JsonKey(name: 'current_lat')
  final double lat;

  /// Current longitude
  @JsonKey(name: 'current_lon')
  final double lon;

  /// Risk score at this location
  @JsonKey(name: 'risk_score')
  final int? riskScore;

  /// Risk level label
  @JsonKey(name: 'risk_label')
  final String? riskLabel;

  /// Timestamp of location log
  @JsonKey(name: 'logged_at')
  final DateTime? loggedAt;

  /// City name (reverse geocoded)
  final String? city;

  const UserLocation({
    required this.userId,
    required this.lat,
    required this.lon,
    this.riskScore,
    this.riskLabel,
    this.loggedAt,
    this.city,
  });

  /// Empty location
  factory UserLocation.empty() => UserLocation(
        userId: '',
        lat: 0,
        lon: 0,
        loggedAt: DateTime.now(),
      );

  /// Create from JSON
  factory UserLocation.fromJson(Map<String, dynamic> json) =>
      _$UserLocationFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$UserLocationToJson(this);

  /// Check if empty
  bool get isEmpty => userId.isEmpty;

  /// Create a copy with updated fields
  UserLocation copyWith({
    String? userId,
    double? lat,
    double? lon,
    int? riskScore,
    String? riskLabel,
    DateTime? loggedAt,
    String? city,
  }) {
    return UserLocation(
      userId: userId ?? this.userId,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      riskScore: riskScore ?? this.riskScore,
      riskLabel: riskLabel ?? this.riskLabel,
      loggedAt: loggedAt ?? this.loggedAt,
      city: city ?? this.city,
    );
  }
}

