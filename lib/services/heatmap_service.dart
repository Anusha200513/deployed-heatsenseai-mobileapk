import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../models/models.dart';
import 'cache_service.dart';
import 'result.dart';

/// Heatmap Service - fetches weather for multiple Indian cities
/// 
/// Uses Open-Meteo API (FREE, no API key required)
/// Data is cached for 10 minutes to reduce API load.
/// 
/// Matches React app's src/services/heatmapService.js
class HeatmapService {
  static const Duration _cacheTtl = Duration(minutes: 10);
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// List of 50+ Indian cities with coordinates
  /// Organized by region for efficient batch processing
  static const List<Map<String, dynamic>> _cities = [
    // Major Metros
    {'name': 'Delhi', 'lat': 28.6139, 'lon': 77.2090, 'state': 'Delhi'},
    {'name': 'Mumbai', 'lat': 19.0760, 'lon': 72.8777, 'state': 'Maharashtra'},
    {'name': 'Bangalore', 'lat': 12.9716, 'lon': 77.5946, 'state': 'Karnataka'},
    {'name': 'Kolkata', 'lat': 22.5726, 'lon': 88.3639, 'state': 'West Bengal'},
    {'name': 'Chennai', 'lat': 13.0827, 'lon': 80.2707, 'state': 'Tamil Nadu'},
    {'name': 'Hyderabad', 'lat': 17.3850, 'lon': 78.4867, 'state': 'Telangana'},
    {'name': 'Pune', 'lat': 18.5204, 'lon': 73.8567, 'state': 'Maharashtra'},
    {'name': 'Ahmedabad', 'lat': 23.0225, 'lon': 72.5714, 'state': 'Gujarat'},

    // Tier-1 Cities
    {'name': 'Jaipur', 'lat': 26.9124, 'lon': 75.7873, 'state': 'Rajasthan'},
    {'name': 'Surat', 'lat': 21.1702, 'lon': 72.8311, 'state': 'Gujarat'},
    {'name': 'Lucknow', 'lat': 26.8467, 'lon': 80.9462, 'state': 'Uttar Pradesh'},
    {'name': 'Kanpur', 'lat': 26.4499, 'lon': 80.3319, 'state': 'Uttar Pradesh'},
    {'name': 'Nagpur', 'lat': 21.1458, 'lon': 79.0882, 'state': 'Maharashtra'},
    {'name': 'Indore', 'lat': 22.7196, 'lon': 75.8577, 'state': 'Madhya Pradesh'},
    {'name': 'Thane', 'lat': 19.2183, 'lon': 72.9781, 'state': 'Maharashtra'},
    {'name': 'Bhopal', 'lat': 23.2599, 'lon': 77.4126, 'state': 'Madhya Pradesh'},
    {'name': 'Visakhapatnam', 'lat': 17.6868, 'lon': 83.2185, 'state': 'Andhra Pradesh'},
    {'name': 'Patna', 'lat': 25.5941, 'lon': 85.1376, 'state': 'Bihar'},
    {'name': 'Vadodara', 'lat': 22.3072, 'lon': 73.1812, 'state': 'Gujarat'},
    {'name': 'Ghaziabad', 'lat': 28.6692, 'lon': 77.4538, 'state': 'Uttar Pradesh'},
    {'name': 'Ludhiana', 'lat': 30.9010, 'lon': 75.8573, 'state': 'Punjab'},
    {'name': 'Agra', 'lat': 27.1767, 'lon': 78.0081, 'state': 'Uttar Pradesh'},
    {'name': 'Nashik', 'lat': 19.9975, 'lon': 73.7898, 'state': 'Maharashtra'},
    {'name': 'Faridabad', 'lat': 28.4089, 'lon': 77.3178, 'state': 'Haryana'},
    {'name': 'Meerut', 'lat': 28.9845, 'lon': 77.7064, 'state': 'Uttar Pradesh'},
    {'name': 'Rajkot', 'lat': 22.3039, 'lon': 70.8022, 'state': 'Gujarat'},
    {'name': 'Varanasi', 'lat': 25.3176, 'lon': 82.9739, 'state': 'Uttar Pradesh'},
    {'name': 'Srinagar', 'lat': 34.0837, 'lon': 74.7973, 'state': 'J&K'},
    {'name': 'Amritsar', 'lat': 31.6340, 'lon': 74.8723, 'state': 'Punjab'},
    {'name': 'Chandigarh', 'lat': 30.7333, 'lon': 76.7794, 'state': 'Chandigarh'},

    // South India
    {'name': 'Coimbatore', 'lat': 11.0168, 'lon': 76.9558, 'state': 'Tamil Nadu'},
    {'name': 'Madurai', 'lat': 9.9252, 'lon': 78.1198, 'state': 'Tamil Nadu'},
    {'name': 'Tiruchirappalli', 'lat': 10.7905, 'lon': 78.7047, 'state': 'Tamil Nadu'},
    {'name': 'Salem', 'lat': 11.6643, 'lon': 78.1460, 'state': 'Tamil Nadu'},
    {'name': 'Mysore', 'lat': 12.2958, 'lon': 76.6394, 'state': 'Karnataka'},
    {'name': 'Mangalore', 'lat': 12.9141, 'lon': 74.8560, 'state': 'Karnataka'},
    {'name': 'Vijayawada', 'lat': 16.5062, 'lon': 80.6480, 'state': 'Andhra Pradesh'},
    {'name': 'Kochi', 'lat': 9.9312, 'lon': 76.2673, 'state': 'Kerala'},
    {'name': 'Thiruvananthapuram', 'lat': 8.5241, 'lon': 76.9366, 'state': 'Kerala'},

    // East India
    {'name': 'Bhubaneswar', 'lat': 20.2961, 'lon': 85.8245, 'state': 'Odisha'},
    {'name': 'Cuttack', 'lat': 20.4625, 'lon': 85.8829, 'state': 'Odisha'},
    {'name': 'Ranchi', 'lat': 23.3441, 'lon': 85.3096, 'state': 'Jharkhand'},
    {'name': 'Jamshedpur', 'lat': 22.8046, 'lon': 86.2029, 'state': 'Jharkhand'},
    {'name': 'Guwahati', 'lat': 26.1445, 'lon': 91.7362, 'state': 'Assam'},

    // Central India
    {'name': 'Raipur', 'lat': 21.2514, 'lon': 81.6296, 'state': 'Chhattisgarh'},
    {'name': 'Jabalpur', 'lat': 23.1815, 'lon': 79.9864, 'state': 'Madhya Pradesh'},
    {'name': 'Gwalior', 'lat': 26.2183, 'lon': 78.1828, 'state': 'Madhya Pradesh'},

    // Rajasthan
    {'name': 'Jodhpur', 'lat': 26.2389, 'lon': 73.0243, 'state': 'Rajasthan'},
    {'name': 'Kota', 'lat': 25.2138, 'lon': 75.8648, 'state': 'Rajasthan'},
    {'name': 'Bikaner', 'lat': 28.0229, 'lon': 73.3119, 'state': 'Rajasthan'},
    {'name': 'Udaipur', 'lat': 24.5854, 'lon': 73.7125, 'state': 'Rajasthan'},

    // North India
    {'name': 'Dehradun', 'lat': 30.3165, 'lon': 78.0322, 'state': 'Uttarakhand'},
    {'name': 'Shimla', 'lat': 31.1048, 'lon': 77.1734, 'state': 'Himachal Pradesh'},
  ];

  /// Get list of all city names
  static List<String> get cityNames => _cities.map((c) => c['name'] as String).toList();

  /// Fetch weather data for all cities
  /// 
  /// Uses batch requests to Open-Meteo API for efficiency.
  /// Returns cached data if available and not expired.
  static Future<Result<List<CityWeather>>> fetchBulkHeatMapData({
    bool forceRefresh = false,
  }) async {
    try {
      // Check cache first
      if (!forceRefresh) {
        final cached = CacheService.getCachedList(CacheService.heatmapCacheKey);
        if (cached != null) {
          print('⚡ HeatmapService: Serving from cache');
          final cities = cached
              .map((c) => CityWeather(
                    name: c['name'] as String,
                    lat: (c['lat'] as num).toDouble(),
                    lon: (c['lon'] as num).toDouble(),
                    temp: c['temp'] as int,
                    state: c['state'] as String?,
                    lastUpdated: c['last_updated'] != null
                        ? DateTime.tryParse(c['last_updated'])
                        : null,
                  ))
              .toList();
          return Result.success(cities);
        }
      }

      print('🌡️ HeatmapService: Fetching from Open-Meteo API...');

      // Build batch request URLs (Open-Meteo supports comma-separated coords)
      // Process in batches of 10 to avoid URL length issues
      final List<CityWeather> allResults = [];
      final batches = <List<Map<String, dynamic>>>[];

      for (int i = 0; i < _cities.length; i += 10) {
        batches.add(_cities.sublist(
          i,
          i + 10 > _cities.length ? _cities.length : i + 10,
        ));
      }

      for (final batch in batches) {
        final lats = batch.map((c) => c['lat'].toString()).join(',');
        final lons = batch.map((c) => c['lon'].toString()).join(',');

        final url =
            '${Constants.openMeteoBaseUrl}?latitude=$lats&longitude=$lons&current=temperature_2m&timezone=Asia/Kolkata';

        try {
          final response = await http.get(Uri.parse(url)).timeout(_requestTimeout);

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);

            // Handle both single and array responses
            if (data is List) {
              for (int i = 0; i < data.length && i < batch.length; i++) {
                final cityData = batch[i];
                final temp = data[i]['current']?['temperature_2m'] as num?;
                allResults.add(CityWeather(
                  name: cityData['name'] as String,
                  lat: (cityData['lat'] as num).toDouble(),
                  lon: (cityData['lon'] as num).toDouble(),
                  temp: temp?.round() ?? 35,
                  state: cityData['state'] as String?,
                  lastUpdated: DateTime.now(),
                ));
              }
            } else if (data is Map && batch.length == 1) {
              // Single city response
              final cityData = batch[0];
              final temp = data['current']?['temperature_2m'] as num?;
              allResults.add(CityWeather(
                name: cityData['name'] as String,
                lat: (cityData['lat'] as num).toDouble(),
                lon: (cityData['lon'] as num).toDouble(),
                temp: temp?.round() ?? 35,
                state: cityData['state'] as String?,
                lastUpdated: DateTime.now(),
              ));
            }
          }
        } catch (e) {
          print('⚠️ Batch fetch error: $e');
          // Add fallback data for failed batch
          for (final city in batch) {
            allResults.add(CityWeather(
              name: city['name'] as String,
              lat: (city['lat'] as num).toDouble(),
              lon: (city['lon'] as num).toDouble(),
              temp: 35, // Fallback temperature
              state: city['state'] as String?,
              lastUpdated: DateTime.now(),
            ));
          }
        }
      }

      // Cache results
      await CacheService.setCacheList(
        CacheService.heatmapCacheKey,
        allResults.map((c) => {
              'name': c.name,
              'lat': c.lat,
              'lon': c.lon,
              'temp': c.temp,
              'state': c.state,
              'last_updated': c.lastUpdated?.toIso8601String(),
            }).toList(),
        ttl: _cacheTtl,
      );

      print('✅ HeatmapService: Fetched ${allResults.length} cities');
      return Result.success(allResults);
    } on SocketException {
      return Result.failure(NetworkException.noConnection());
    } catch (e) {
      print('❌ HeatmapService Error: $e');
      return Result.failure(ApiException(
        message: 'Failed to fetch heatmap data',
        code: 'FETCH_ERROR',
        originalError: e,
      ));
    }
  }

  /// Get weather for a single city by name
  static Future<Result<CityWeather>> getCityWeather(String cityName) async {
    final result = await fetchBulkHeatMapData();
    return result.flatMap((cities) {
      final city = cities.firstWhere(
        (c) => c.name.toLowerCase() == cityName.toLowerCase(),
        orElse: () => CityWeather.empty(),
      );

      if (city.isEmpty) {
        return Result.failure(DatabaseException.notFound('City'));
      }
      return Result.success(city);
    });
  }

  /// Get hottest cities (sorted by temperature descending)
  static Future<Result<List<CityWeather>>> getHottestCities({int limit = 10}) async {
    final result = await fetchBulkHeatMapData();
    return result.map((cities) {
      final sorted = List<CityWeather>.from(cities)
        ..sort((a, b) => b.temp.compareTo(a.temp));
      return sorted.take(limit).toList();
    });
  }

  /// Get cities in critical heat range (>= 45°C)
  static Future<Result<List<CityWeather>>> getCriticalCities() async {
    final result = await fetchBulkHeatMapData();
    return result.map((cities) => cities.where((c) => c.isCritical).toList());
  }

  /// Clear heatmap cache
  static Future<void> clearCache() async {
    await CacheService.remove(CacheService.heatmapCacheKey);
  }
}

