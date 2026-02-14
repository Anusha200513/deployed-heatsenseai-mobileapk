import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../services/services.dart';
import '../models/models.dart';
import '../config/env.dart';

/// Weather loading state
enum WeatherStatus {
  initial,
  loading,
  loaded,
  error,
}

/// Provider for weather data
/// 
/// Handles:
/// - Current weather and forecasts
/// - Risk calculation based on user profile
/// - Automatic refresh
/// - Location-based weather
class WeatherProvider extends ChangeNotifier {
  WeatherStatus _status = WeatherStatus.initial;
  DashboardWeather? _weather;
  RiskResult? _riskResult;
  String? _errorMessage;
  String? _currentCity; // Start with null to force GPS fetch
  double? _lat;
  double? _lon;
  DateTime? _lastFetched;

  // Getters
  WeatherStatus get status => _status;
  DashboardWeather? get weather => _weather;
  RiskResult? get riskResult => _riskResult;
  String? get errorMessage => _errorMessage;
  String get currentCity => _currentCity ?? ''; // Return empty string if null (loading state)
  double? get lat => _lat;
  double? get lon => _lon;
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  // Convenience getters
  CurrentWeather? get current => _weather?.current;
  List<GraphDataPoint> get graphData => _weather?.graphData ?? [];
  List<DailyForecast> get dailyForecast => _weather?.dailyForecast ?? [];
  int get currentTemp => current?.temp ?? 0;
  int get feelsLike => current?.feelsLike ?? 0;
  int get humidity => current?.humidity ?? 0;
  String get condition => current?.condition ?? 'Unknown';

  /// Fetch weather data for a city
  Future<void> fetchWeather({
    String? city,
    double? lat,
    double? lon,
    String language = 'en',
    bool forceRefresh = false,
  }) async {
    // Update location info BEFORE setting status to loading
    // This ensures city name appears immediately even while weather is fetching
    if (city != null && city.isNotEmpty) {
      _currentCity = city;
      notifyListeners(); // Notify UI of city change immediately
    }
    if (lat != null) _lat = lat;
    if (lon != null) _lon = lon;

    _status = WeatherStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // If no city/lat/lon provided and _currentCity is null, we're still loading location
      final finalCity = city ?? _currentCity;
      final finalLat = lat ?? _lat;
      final finalLon = lon ?? _lon;
      
      // Don't fetch if we have no location info at all (need either city OR lat/lon)
      if ((finalCity == null || finalCity.isEmpty) && finalLat == null && finalLon == null) {
        print('⚠️ WeatherProvider: No location data available, skipping fetch');
        _status = WeatherStatus.initial;
        notifyListeners();
        return;
      }
      
      final result = await WeatherService.getDashboardWeather(
        city: finalCity,
        lat: finalLat,
        lon: finalLon,
        language: language,
        forceRefresh: forceRefresh,
      );

      result.when(
        success: (data) {
          _weather = data;
          _lastFetched = DateTime.now();
          _status = WeatherStatus.loaded;
        },
        failure: (error) {
          _errorMessage = error.message;
          _status = WeatherStatus.error;
        },
      );
    } catch (e) {
      _errorMessage = 'Failed to fetch weather: $e';
      _status = WeatherStatus.error;
    }

    notifyListeners();
  }

  /// Calculate risk based on user profile and current weather
  void calculateRisk(UserProfile? profile) {
    if (_weather == null || profile == null) {
      _riskResult = RiskResult.empty();
      notifyListeners();
      return;
    }

    // Debug logging for risk calculation
    print('🔄 Recalculating risk. Housing: ${profile.housingType}, Age: ${profile.age}, Health Conditions: ${profile.healthConditions}');
    
    _riskResult = RiskCalculator.calculateRisk(profile, _weather!.current);
    
    print('✅ New Risk Score: ${_riskResult!.score}, Level: ${_riskResult!.level.displayName}');
    notifyListeners();
  }

  /// Fetch weather and calculate risk together
  /// If city/lat/lon are not provided, determines city using priority:
  /// 1. GPS location (if permission granted)
  /// 2. Profile homeCity
  /// 3. Default city (only if GPS and profile both unavailable)
  Future<void> fetchWeatherAndCalculateRisk({
    required UserProfile? profile,
    String? city,
    double? lat,
    double? lon,
    String language = 'en',
    bool forceRefresh = false,
    bool forceGPS = false, // New parameter to force GPS fetch on first login
  }) async {
    // If city/lat/lon not provided, determine city using priority
    if (city == null && lat == null && lon == null) {
      city = await determineCity(profile, forceGPS: forceGPS);
      // Use the lat/lon that determineCity may have set
      lat = _lat;
      lon = _lon;
    }
    
    await fetchWeather(
      city: city,
      lat: lat,
      lon: lon,
      language: language,
      forceRefresh: forceRefresh,
    );

    if (_weather != null && profile != null) {
      calculateRisk(profile);
    }
  }

  /// Update city and fetch new weather
  Future<void> changeCity(String newCity, {UserProfile? profile}) async {
    if (newCity == _currentCity && _weather != null) return;
    
    _currentCity = newCity;
    _lat = null;
    _lon = null;
    
    await fetchWeather(city: newCity);
    if (profile != null) {
      calculateRisk(profile);
    }
  }

  /// Update location coordinates and fetch weather
  Future<void> updateLocation(double lat, double lon, {UserProfile? profile}) async {
    _lat = lat;
    _lon = lon;
    
    await fetchWeather(lat: lat, lon: lon);
    if (profile != null) {
      calculateRisk(profile);
    }
  }

  /// Force refresh weather data
  Future<void> refresh({UserProfile? profile}) async {
    await fetchWeather(
      city: _currentCity,
      lat: _lat,
      lon: _lon,
      forceRefresh: true,
    );
    if (profile != null) {
      calculateRisk(profile);
    }
  }

  /// Check if data needs refresh (older than 10 minutes)
  bool get needsRefresh {
    if (_lastFetched == null) return true;
    return DateTime.now().difference(_lastFetched!).inMinutes > 10;
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    if (_status == WeatherStatus.error) {
      _status = _weather != null ? WeatherStatus.loaded : WeatherStatus.initial;
    }
    notifyListeners();
  }

  /// Reset to initial state
  void reset() {
    _status = WeatherStatus.initial;
    _weather = null;
    _riskResult = null;
    _errorMessage = null;
    _currentCity = null; // Reset to null to force GPS fetch on next load
    _lat = null;
    _lon = null;
    _lastFetched = null;
    notifyListeners();
  }

  /// Intelligently determine city / location using priority:
  /// 1. GPS coordinates (always used when permission is granted)
  ///    - Tries to reverse geocode to a city name for display
  ///    - If reverse geocoding fails, still uses GPS but labels as "Current Location"
  /// 2. profile.homeCity (if available)
  /// 3. Fallback to default city (only if GPS and profile both unavailable)
  Future<String> determineCity(UserProfile? profile, {bool forceGPS = false}) async {
    // If forceGPS is true (first-time login), prioritize GPS and wait longer
    if (forceGPS) {
      try {
        print('📍 WeatherProvider: Force GPS mode - attempting to get current position...');
        final position = await _getCurrentPosition();
        if (position != null) {
          _lat = position.latitude;
          _lon = position.longitude;

          // Try to get a friendly city name for display
          final cityFromGPS =
              await _reverseGeocode(position.latitude, position.longitude);
          if (cityFromGPS != null && cityFromGPS.isNotEmpty) {
            print('📍 WeatherProvider: City from GPS: $cityFromGPS');
            _currentCity = cityFromGPS;
            notifyListeners();
            return cityFromGPS;
          }

          // Reverse geocoding failed – still use GPS
          print('📍 WeatherProvider: Using current GPS location (reverse geocoding failed)');
          _currentCity = 'Current Location';
          notifyListeners();
          return _currentCity!; // Safe to use ! since we just assigned it
        }
      } catch (e) {
        print('⚠️ WeatherProvider: GPS failed in force mode: $e');
      }
    }

    // Normal flow: Try GPS first
    try {
      // Primary: Try to get city from GPS coordinates
      // Check location permission first
      final position = await _getCurrentPosition();
      if (position != null) {
        // Always use current GPS coordinates when available
        _lat = position.latitude;
        _lon = position.longitude;

        // Try to get a friendly city name for display
        final cityFromGPS =
            await _reverseGeocode(position.latitude, position.longitude);
        if (cityFromGPS != null && cityFromGPS.isNotEmpty) {
          print('📍 WeatherProvider: City from GPS: $cityFromGPS');
          _currentCity = cityFromGPS;
          notifyListeners(); // Notify UI of city change
          return cityFromGPS;
        }

        // Reverse geocoding failed – still use GPS, but show a generic label
        print(
            '📍 WeatherProvider: Using current GPS location (reverse geocoding failed)');
        _currentCity = 'Current Location';
        notifyListeners(); // Notify UI of city change
        return _currentCity!; // Safe to use ! since we just assigned it
      } else {
        print('📍 WeatherProvider: Location permission not granted or unavailable');
      }
    } catch (e) {
      // Log error but don't show to user - fallback gracefully
      print('⚠️ WeatherProvider: GPS/reverse geocoding failed: $e');
    }

    // Secondary: Use profile home city
    if (profile?.homeCity != null && profile!.homeCity!.isNotEmpty) {
      print('📍 WeatherProvider: City from profile: ${profile.homeCity}');
      _currentCity = profile.homeCity!;
      _lat = null; // Clear GPS coordinates when using profile city
      _lon = null;
      notifyListeners(); // Notify UI of city change
      return profile.homeCity!;
    }

    // Hard Fallback: Default to Chennai (only if GPS and profile both unavailable)
    print('📍 WeatherProvider: Using default city: Chennai (no GPS or profile city)');
    _currentCity = Env.defaultCity;
    _lat = null;
    _lon = null;
    notifyListeners(); // Notify UI of city change
    return Env.defaultCity;
  }

  /// Get current position from Geolocator
  /// Returns null if permission denied or location unavailable
  Future<Position?> _getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('⚠️ WeatherProvider: Location services disabled');
        return null;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('⚠️ WeatherProvider: Location permission denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('⚠️ WeatherProvider: Location permission permanently denied');
        return null;
      }

      // Get current position with timeout (longer timeout for first-time login)
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15), // Increased timeout for better reliability
      ).timeout(
        const Duration(seconds: 15), // Increased timeout
        onTimeout: () {
          print('⚠️ WeatherProvider: Location request timed out');
          throw TimeoutException('Location request timed out');
        },
      );

      return position;
    } catch (e) {
      print('⚠️ WeatherProvider: Error getting position: $e');
      return null;
    }
  }

  /// Reverse geocode coordinates to city name using OpenWeatherMap API
  /// Returns null if geocoding fails
  Future<String?> _reverseGeocode(double lat, double lon) async {
    try {
      final apiKey = Env.openWeatherApiKey;
      if (apiKey.isEmpty) {
        print('⚠️ WeatherProvider: OpenWeatherMap API key missing');
        return null;
      }

      // OpenWeatherMap reverse geocoding endpoint
      final url = Uri.parse(
        'https://api.openweathermap.org/geo/1.0/reverse?lat=$lat&lon=$lon&limit=1&appid=$apiKey',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Reverse geocoding request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          final cityName = data[0]['name'] as String?;
          final state = data[0]['state'] as String?;
          
          // Return city name, or state if city name is not available
          final result = cityName ?? state;
          if (result != null && result.isNotEmpty) {
            print('✅ WeatherProvider: Reverse geocoded to: $result');
            return result;
          }
        }
      } else {
        print('⚠️ WeatherProvider: Reverse geocoding failed with status ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ WeatherProvider: Reverse geocoding error: $e');
    }

    return null;
  }
}

/// Exception for timeout
class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);
  @override
  String toString() => message;
}

