import 'package:json_annotation/json_annotation.dart';

part 'weather_models.g.dart';

/// Current weather data from OpenWeatherMap API
@JsonSerializable()
class CurrentWeather {
  /// Current temperature in Celsius
  final int temp;

  /// Feels like temperature in Celsius
  @JsonKey(name: 'feels_like')
  final int feelsLike;

  /// Humidity percentage (0-100)
  final int humidity;

  /// Wind speed in m/s
  @JsonKey(name: 'wind_speed')
  final double windSpeed;

  /// Weather condition (Clear, Clouds, Rain, etc.)
  final String condition;

  /// OpenWeatherMap icon code (e.g., "01d", "02n")
  final String icon;

  /// Weather description (e.g., "clear sky")
  final String? description;

  /// Atmospheric pressure in hPa
  final int? pressure;

  /// Visibility in meters
  final int? visibility;

  /// UV index
  @JsonKey(name: 'uv_index')
  final double? uvIndex;

  /// Timestamp of weather data
  final DateTime? timestamp;

  const CurrentWeather({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.icon,
    this.description,
    this.pressure,
    this.visibility,
    this.uvIndex,
    this.timestamp,
  });

  /// Empty weather for initial/loading states
  factory CurrentWeather.empty() => CurrentWeather(
        temp: 0,
        feelsLike: 0,
        humidity: 0,
        windSpeed: 0,
        condition: 'Loading...',
        icon: '01d',
        timestamp: DateTime.now(),
      );

  /// Create from JSON
  factory CurrentWeather.fromJson(Map<String, dynamic> json) =>
      _$CurrentWeatherFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$CurrentWeatherToJson(this);

  /// Get icon URL for OpenWeatherMap icon
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';

  /// Get small icon URL
  String get iconUrlSmall => 'https://openweathermap.org/img/wn/$icon.png';

  /// Check if temperature is in dangerous range (>= 40°C)
  bool get isDangerous => feelsLike >= 40;

  /// Check if temperature is hot (>= 35°C)
  bool get isHot => feelsLike >= 35;

  /// Get formatted temperature string
  String get tempFormatted => '$temp°C';

  /// Get formatted feels like string
  String get feelsLikeFormatted => '$feelsLike°C';

  /// Create a copy with updated fields
  CurrentWeather copyWith({
    int? temp,
    int? feelsLike,
    int? humidity,
    double? windSpeed,
    String? condition,
    String? icon,
    String? description,
    int? pressure,
    int? visibility,
    double? uvIndex,
    DateTime? timestamp,
  }) {
    return CurrentWeather(
      temp: temp ?? this.temp,
      feelsLike: feelsLike ?? this.feelsLike,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      condition: condition ?? this.condition,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      pressure: pressure ?? this.pressure,
      visibility: visibility ?? this.visibility,
      uvIndex: uvIndex ?? this.uvIndex,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() => 'CurrentWeather(temp: $temp°C, feels: $feelsLike°C)';
}

/// Graph data point for hourly forecast (12-hour view)
@JsonSerializable()
class GraphDataPoint {
  /// Time label (e.g., "2 PM")
  final String time;

  /// Temperature in Celsius
  final int temp;

  /// Weather icon code
  final String icon;

  /// Hour of day (0-23) for sorting
  final int? hour;

  const GraphDataPoint({
    required this.time,
    required this.temp,
    required this.icon,
    this.hour,
  });

  /// Empty data point
  factory GraphDataPoint.empty() => const GraphDataPoint(
        time: '--',
        temp: 0,
        icon: '01d',
      );

  /// Create from JSON
  factory GraphDataPoint.fromJson(Map<String, dynamic> json) =>
      _$GraphDataPointFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$GraphDataPointToJson(this);

  /// Get icon URL
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon.png';

  /// Create a copy with updated fields
  GraphDataPoint copyWith({
    String? time,
    int? temp,
    String? icon,
    int? hour,
  }) {
    return GraphDataPoint(
      time: time ?? this.time,
      temp: temp ?? this.temp,
      icon: icon ?? this.icon,
      hour: hour ?? this.hour,
    );
  }
}

/// Daily forecast for 5-day forecast view
@JsonSerializable()
class DailyForecast {
  /// Day name (e.g., "Mon", "Tue")
  final String day;

  /// Temperature in Celsius (usually max temp)
  final int temp;

  /// Weather icon code
  final String icon;

  /// Weather condition
  final String condition;

  /// Minimum temperature
  @JsonKey(name: 'temp_min')
  final int? tempMin;

  /// Maximum temperature
  @JsonKey(name: 'temp_max')
  final int? tempMax;

  /// Date of forecast
  final DateTime? date;

  const DailyForecast({
    required this.day,
    required this.temp,
    required this.icon,
    required this.condition,
    this.tempMin,
    this.tempMax,
    this.date,
  });

  /// Empty forecast
  factory DailyForecast.empty() => const DailyForecast(
        day: '--',
        temp: 0,
        icon: '01d',
        condition: 'Loading...',
      );

  /// Create from JSON
  factory DailyForecast.fromJson(Map<String, dynamic> json) =>
      _$DailyForecastFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$DailyForecastToJson(this);

  /// Check if this day is hot (>= 37°C)
  bool get isHot => temp >= 37;

  /// Get icon URL
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon.png';

  /// Create a copy with updated fields
  DailyForecast copyWith({
    String? day,
    int? temp,
    String? icon,
    String? condition,
    int? tempMin,
    int? tempMax,
    DateTime? date,
  }) {
    return DailyForecast(
      day: day ?? this.day,
      temp: temp ?? this.temp,
      icon: icon ?? this.icon,
      condition: condition ?? this.condition,
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
      date: date ?? this.date,
    );
  }
}

/// Complete dashboard weather data (current + forecasts)
@JsonSerializable(explicitToJson: true)
class DashboardWeather {
  /// Current weather conditions
  final CurrentWeather current;

  /// Hourly forecast data (next 12 hours)
  @JsonKey(name: 'graph_data', defaultValue: [])
  final List<GraphDataPoint> graphData;

  /// Daily forecast (next 5 days)
  @JsonKey(name: 'daily_forecast', defaultValue: [])
  final List<DailyForecast> dailyForecast;

  /// City name
  final String? city;

  /// Last updated timestamp
  @JsonKey(name: 'last_updated')
  final DateTime? lastUpdated;

  const DashboardWeather({
    required this.current,
    this.graphData = const [],
    this.dailyForecast = const [],
    this.city,
    this.lastUpdated,
  });

  /// Empty dashboard weather for initial/loading states
  factory DashboardWeather.empty() => DashboardWeather(
        current: CurrentWeather.empty(),
        graphData: const [],
        dailyForecast: const [],
        lastUpdated: DateTime.now(),
      );

  /// Create from JSON
  factory DashboardWeather.fromJson(Map<String, dynamic> json) =>
      _$DashboardWeatherFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$DashboardWeatherToJson(this);

  /// Check if data is stale (older than 10 minutes)
  bool get isStale {
    if (lastUpdated == null) return true;
    return DateTime.now().difference(lastUpdated!).inMinutes > 10;
  }

  /// Get max temperature in forecast
  int get maxForecastTemp {
    if (dailyForecast.isEmpty) return current.temp;
    return dailyForecast.map((d) => d.temp).reduce((a, b) => a > b ? a : b);
  }

  /// Create a copy with updated fields
  DashboardWeather copyWith({
    CurrentWeather? current,
    List<GraphDataPoint>? graphData,
    List<DailyForecast>? dailyForecast,
    String? city,
    DateTime? lastUpdated,
  }) {
    return DashboardWeather(
      current: current ?? this.current,
      graphData: graphData ?? this.graphData,
      dailyForecast: dailyForecast ?? this.dailyForecast,
      city: city ?? this.city,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  String toString() => 'DashboardWeather(city: $city, temp: ${current.temp}°C)';
}

