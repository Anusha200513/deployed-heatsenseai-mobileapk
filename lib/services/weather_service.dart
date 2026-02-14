import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../config/constants.dart';
import '../config/env.dart';
import '../models/models.dart';
import 'cache_service.dart';
import 'result.dart';

/// Weather Service - fetches weather from OpenWeatherMap API
/// 
/// Implements Cache-First strategy:
/// 1. Check cache (valid for 10-15 minutes)
/// 2. If valid cache exists, return immediately
/// 3. If cache miss/expired, fetch from API
/// 4. Store fresh data in cache
/// 
/// Matches React app's src/services/weatherService.js
class WeatherService {
  static const Duration _cacheTtl = Duration(minutes: 15);

  /// Map app language to OpenWeatherMap supported language
  /// 
  /// EXACT MATCH with React: mapLanguageToOWM()
  static String _mapLanguageToOWM(String language) {
    final lang = language.toLowerCase();
    // Marathi (mr) falls back to Hindi (hi) since OWM doesn't support Marathi
    if (lang == 'mr') return 'hi';

    const supportedLanguages = ['en', 'hi', 'ta'];
    return supportedLanguages.contains(lang) ? lang : 'en';
  }

  /// Capitalize city name
  static String _capitalize(String city) {
    if (city.isEmpty) return '';
    final s = city.trim();
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  /// Check if city is in supported list
  static bool isSupportedCity(String city) {
    return Constants.supportedCities.contains(_capitalize(city));
  }

  /// Fetch dashboard weather data (current + forecast)
  /// 
  /// Uses Cache-First strategy with 15-minute TTL.
  /// 
  /// MATCHES React: getDashboardWeather()
  static Future<Result<DashboardWeather>> getDashboardWeather({
    double? lat,
    double? lon,
    String? city,
    String language = 'en',
    bool forceRefresh = false,
  }) async {
    final apiKey = Env.openWeatherApiKey;

    if (apiKey.isEmpty) {
      return Result.failure(const ApiException(
        message: 'OpenWeatherMap API key is missing. Please configure OPENWEATHER_API_KEY in .env file.',
        code: 'MISSING_API_KEY',
      ));
    }

    try {
      // Build cache key
      final locationKey = lat != null && lon != null
          ? '${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}'
          : _capitalize(city ?? Env.defaultCity);
      final cacheKey = CacheService.weatherCacheKey(locationKey, language);

      // Check cache first (unless force refresh requested)
      if (!forceRefresh) {
        final cached = CacheService.getCachedJson(cacheKey);
        if (cached != null) {
          print('⚡ WeatherService: Serving from cache (${CacheService.getCacheAgeSeconds(cacheKey)}s old)');
          return Result.success(_parseWeatherResponse(cached, locationKey));
        }
      }

      // Build query parameters
      String currentQuery;
      String forecastQuery;

      if (lat != null && lon != null) {
        currentQuery = 'lat=$lat&lon=$lon';
        forecastQuery = 'lat=$lat&lon=$lon';
      } else {
        final cityName = Uri.encodeComponent(_capitalize(city ?? Env.defaultCity));
        currentQuery = 'q=$cityName,IN';
        forecastQuery = 'q=$cityName,IN';
      }

      final owmLang = _mapLanguageToOWM(language);

      print('🌤️ WeatherService: Fetching from API...');

      // Make parallel API calls for current weather and forecast
      final results = await Future.wait([
        http.get(Uri.parse(
          '${Constants.openWeatherBaseUrl}/weather?$currentQuery&units=metric&lang=$owmLang&appid=$apiKey',
        )).timeout(const Duration(seconds: 15)),
        http.get(Uri.parse(
          '${Constants.openWeatherBaseUrl}/forecast?$forecastQuery&units=metric&lang=$owmLang&appid=$apiKey',
        )).timeout(const Duration(seconds: 15)),
      ]);

      final currentRes = results[0];
      final forecastRes = results[1];

      // Handle current weather errors
      if (currentRes.statusCode != 200) {
        final error = jsonDecode(currentRes.body);
        return Result.failure(ApiException.fromStatusCode(
          currentRes.statusCode,
          error['message'] ?? 'Failed to fetch current weather',
        ));
      }

      // Handle forecast errors
      if (forecastRes.statusCode != 200) {
        final error = jsonDecode(forecastRes.body);
        return Result.failure(ApiException.fromStatusCode(
          forecastRes.statusCode,
          error['message'] ?? 'Failed to fetch forecast',
        ));
      }

      final currentData = jsonDecode(currentRes.body);
      final forecastData = jsonDecode(forecastRes.body);

      // Process and cache data
      final processedData = _processWeatherData(currentData, forecastData);
      await CacheService.setCacheJson(cacheKey, processedData, ttl: _cacheTtl);

      print('✅ WeatherService: Data fetched and cached');

      return Result.success(_parseWeatherResponse(processedData, locationKey));
    } on SocketException {
      return Result.failure(NetworkException.noConnection());
    } on http.ClientException {
      return Result.failure(NetworkException.noConnection());
    } on FormatException catch (e) {
      return Result.failure(ApiException(
        message: 'Invalid response from weather API',
        code: 'PARSE_ERROR',
        originalError: e,
      ));
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return Result.failure(NetworkException.timeout());
      }
      return Result.failure(ApiException(
        message: 'Failed to fetch weather data: ${e.toString()}',
        code: 'UNKNOWN',
        originalError: e,
      ));
    }
  }

  /// Process raw API responses into structured format
  /// 
  /// MATCHES React processing logic
  static Map<String, dynamic> _processWeatherData(
    Map<String, dynamic> currentData,
    Map<String, dynamic> forecastData,
  ) {
    // Process current weather
    final current = {
      'temp': (currentData['main']['temp'] as num).round(),
      'feels_like': (currentData['main']['feels_like'] as num).round(),
      'humidity': currentData['main']['humidity'],
      'wind_speed': (currentData['wind']['speed'] as num).toDouble(),
      'condition': currentData['weather'][0]['main'],
      'icon': currentData['weather'][0]['icon'],
      'description': currentData['weather'][0]['description'],
      'pressure': currentData['main']['pressure'],
      'visibility': currentData['visibility'],
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Process graph data (next 12 hours - first 4 items, 3-hour intervals)
    final graphData = <Map<String, dynamic>>[];
    final forecastList = forecastData['list'] as List? ?? [];

    for (int i = 0; i < 4 && i < forecastList.length; i++) {
      final item = forecastList[i];
      final itemDate = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
      final hours = itemDate.hour;

      String timeStr;
      if (hours == 0) {
        timeStr = '12 AM';
      } else if (hours < 12) {
        timeStr = '$hours AM';
      } else if (hours == 12) {
        timeStr = '12 PM';
      } else {
        timeStr = '${hours - 12} PM';
      }

      graphData.add({
        'time': timeStr,
        'temp': (item['main']['temp'] as num).round(),
        'icon': item['weather'][0]['icon'],
        'hour': hours,
      });
    }

    // Process daily forecast (next 5 days)
    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final dayEntries = <String, Map<String, dynamic>>{};

    // Find entries around 12:00 PM for each day
    for (final item in forecastList) {
      final itemDate = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
      final hours = itemDate.hour;
      final dateKey = DateFormat('yyyy-MM-dd').format(itemDate);

      if (hours >= 11 && hours <= 14) {
        if (!dayEntries.containsKey(dateKey) || hours == 12) {
          dayEntries[dateKey] = item;
        }
      }
    }

    // Fill missing days if needed
    if (dayEntries.length < 5) {
      for (final item in forecastList) {
        if (dayEntries.length >= 5) break;
        final itemDate = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
        final dateKey = DateFormat('yyyy-MM-dd').format(itemDate);
        if (!dayEntries.containsKey(dateKey)) {
          dayEntries[dateKey] = item;
        }
      }
    }

    // Sort and format daily forecast
    final sortedDates = dayEntries.keys.toList()..sort();
    final dailyForecast = <Map<String, dynamic>>[];

    for (int i = 0; i < 5 && i < sortedDates.length; i++) {
      final item = dayEntries[sortedDates[i]]!;
      final itemDate = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);

      dailyForecast.add({
        'day': dayNames[itemDate.weekday % 7],
        'temp': (item['main']['temp'] as num).round(),
        'icon': item['weather'][0]['icon'],
        'condition': item['weather'][0]['main'],
        'temp_min': (item['main']['temp_min'] as num?)?.round(),
        'temp_max': (item['main']['temp_max'] as num?)?.round(),
        'date': itemDate.toIso8601String(),
      });
    }

    return {
      'current': current,
      'graph_data': graphData,
      'daily_forecast': dailyForecast,
      'last_updated': DateTime.now().toIso8601String(),
    };
  }

  /// Parse cached/processed data into model
  static DashboardWeather _parseWeatherResponse(
    Map<String, dynamic> data,
    String city,
  ) {
    final currentJson = data['current'] as Map<String, dynamic>;
    final current = CurrentWeather(
      temp: currentJson['temp'] as int,
      feelsLike: currentJson['feels_like'] as int,
      humidity: currentJson['humidity'] as int,
      windSpeed: (currentJson['wind_speed'] as num).toDouble(),
      condition: currentJson['condition'] as String,
      icon: currentJson['icon'] as String,
      description: currentJson['description'] as String?,
      pressure: currentJson['pressure'] as int?,
      visibility: currentJson['visibility'] as int?,
      timestamp: currentJson['timestamp'] != null
          ? DateTime.tryParse(currentJson['timestamp'])
          : null,
    );

    final graphData = (data['graph_data'] as List).map((item) {
      return GraphDataPoint(
        time: item['time'] as String,
        temp: item['temp'] as int,
        icon: item['icon'] as String,
        hour: item['hour'] as int?,
      );
    }).toList();

    final dailyForecast = (data['daily_forecast'] as List).map((item) {
      return DailyForecast(
        day: item['day'] as String,
        temp: item['temp'] as int,
        icon: item['icon'] as String,
        condition: item['condition'] as String,
        tempMin: item['temp_min'] as int?,
        tempMax: item['temp_max'] as int?,
        date: item['date'] != null ? DateTime.tryParse(item['date']) : null,
      );
    }).toList();

    return DashboardWeather(
      current: current,
      graphData: graphData,
      dailyForecast: dailyForecast,
      city: city,
      lastUpdated: data['last_updated'] != null
          ? DateTime.tryParse(data['last_updated'])
          : DateTime.now(),
    );
  }

  /// Get current temperature only (lightweight call)
  static Future<Result<int>> getCurrentTemperature({
    double? lat,
    double? lon,
    String? city,
  }) async {
    final result = await getDashboardWeather(lat: lat, lon: lon, city: city);
    return result.map((data) => data.current.temp);
  }

  /// Clear weather cache for a location
  static Future<void> clearCache({String? city, double? lat, double? lon}) async {
    if (city != null) {
      await CacheService.remove(
        CacheService.weatherCacheKey(_capitalize(city), 'en'),
      );
    }
    if (lat != null && lon != null) {
      await CacheService.remove(
        CacheService.weatherCacheKey('${lat}_$lon', 'en'),
      );
    }
  }
}

