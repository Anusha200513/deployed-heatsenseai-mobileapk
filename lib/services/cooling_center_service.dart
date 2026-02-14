import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../models/models.dart';
import 'cache_service.dart';
import 'result.dart';

/// Cooling Center Service - finds nearby shelters using OpenStreetMap
/// 
/// Uses Overpass API to query OSM data for nearby public facilities
/// that can serve as cooling centers during heat emergencies.
/// 
/// Matches React app's src/services/coolingCenterService.js
class CoolingCenterService {
  static const Duration _cacheTtl = Duration(minutes: 30);
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Find nearby cooling centers
  /// 
  /// Searches for various facility types within the specified radius.
  /// Returns results sorted by distance (nearest first).
  static Future<Result<List<CoolingCenter>>> findNearbyCoolingCenters(
    double lat,
    double lon, {
    int radiusMeters = 5000,
    bool forceRefresh = false,
  }) async {
    try {
      // Check cache first
      final cacheKey = CacheService.coolingCentersCacheKey(lat, lon);
      if (!forceRefresh) {
        final cached = CacheService.getCachedList(cacheKey);
        if (cached != null) {
          print('⚡ CoolingCenterService: Serving from cache');
          final centers = cached
              .map((c) => CoolingCenter.fromJson(c as Map<String, dynamic>))
              .toList();
          return Result.success(centers);
        }
      }

      print('🏛️ CoolingCenterService: Searching nearby facilities...');

      // Overpass QL query - EXACT MATCH with web app's query structure
      // Includes nodes, ways, and relations for comprehensive coverage
      final query = '''
[out:json][timeout:30];
(
  // Community centers, community halls
  node["amenity"="community_centre"](around:$radiusMeters,$lat,$lon);
  way["amenity"="community_centre"](around:$radiusMeters,$lat,$lon);
  relation["amenity"="community_centre"](around:$radiusMeters,$lat,$lon);
  
  // Libraries
  node["amenity"="library"](around:$radiusMeters,$lat,$lon);
  way["amenity"="library"](around:$radiusMeters,$lat,$lon);
  relation["amenity"="library"](around:$radiusMeters,$lat,$lon);
  
  // Shopping malls
  node["shop"="mall"](around:$radiusMeters,$lat,$lon);
  way["shop"="mall"](around:$radiusMeters,$lat,$lon);
  relation["shop"="mall"](around:$radiusMeters,$lat,$lon);
  
  // Hospitals and clinics
  node["amenity"~"^(hospital|clinic)\$"](around:$radiusMeters,$lat,$lon);
  way["amenity"~"^(hospital|clinic)\$"](around:$radiusMeters,$lat,$lon);
  relation["amenity"~"^(hospital|clinic)\$"](around:$radiusMeters,$lat,$lon);
  
  // Public buildings
  node["building"="public"](around:$radiusMeters,$lat,$lon);
  way["building"="public"](around:$radiusMeters,$lat,$lon);
  relation["building"="public"](around:$radiusMeters,$lat,$lon);
  
  // Public parks
  node["leisure"="park"](around:$radiusMeters,$lat,$lon);
  way["leisure"="park"](around:$radiusMeters,$lat,$lon);
  relation["leisure"="park"](around:$radiusMeters,$lat,$lon);
  
  // Gardens
  node["leisure"="garden"](around:$radiusMeters,$lat,$lon);
  way["leisure"="garden"](around:$radiusMeters,$lat,$lon);
  relation["leisure"="garden"](around:$radiusMeters,$lat,$lon);
  
  // Metro stations (India-specific)
  node["railway"="station"]["station"="subway"](around:$radiusMeters,$lat,$lon);
  way["railway"="station"]["station"="subway"](around:$radiusMeters,$lat,$lon);
  relation["railway"="station"]["station"="subway"](around:$radiusMeters,$lat,$lon);
  
  // Railway stations
  node["railway"="station"](around:$radiusMeters,$lat,$lon);
  way["railway"="station"](around:$radiusMeters,$lat,$lon);
  relation["railway"="station"](around:$radiusMeters,$lat,$lon);
  
  // Bus stations
  node["amenity"="bus_station"](around:$radiusMeters,$lat,$lon);
  way["amenity"="bus_station"](around:$radiusMeters,$lat,$lon);
  relation["amenity"="bus_station"](around:$radiusMeters,$lat,$lon);
  
  // Religious places (temples, mosques, churches - often have cooling areas)
  node["amenity"~"^(place_of_worship|temple|mosque|church)\$"](around:$radiusMeters,$lat,$lon);
  way["amenity"~"^(place_of_worship|temple|mosque|church)\$"](around:$radiusMeters,$lat,$lon);
  relation["amenity"~"^(place_of_worship|temple|mosque|church)\$"](around:$radiusMeters,$lat,$lon);
  
  // Museums
  node["tourism"="museum"](around:$radiusMeters,$lat,$lon);
  way["tourism"="museum"](around:$radiusMeters,$lat,$lon);
  relation["tourism"="museum"](around:$radiusMeters,$lat,$lon);
  
  // Community halls
  node["amenity"="community_hall"](around:$radiusMeters,$lat,$lon);
  way["amenity"="community_hall"](around:$radiusMeters,$lat,$lon);
  relation["amenity"="community_hall"](around:$radiusMeters,$lat,$lon);
);
out center meta;
''';

      final response = await http
          .post(
            Uri.parse(Constants.overpassApiUrl),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: 'data=${Uri.encodeComponent(query)}',
          )
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        print('⚠️ Overpass API error: ${response.statusCode}');

        // If Overpass is overloaded (e.g., 504), retry once with a smaller radius
        if ((response.statusCode == 502 || response.statusCode == 504) &&
            radiusMeters > 3000) {
          print(
              '🔁 Retrying cooling center search with smaller radius (3km)...');
          return await findNearbyCoolingCenters(
            lat,
            lon,
            radiusMeters: 3000,
            forceRefresh: true,
          );
        }

        return Result.failure(ApiException(
          message: 'Failed to load cooling centers. Please try again.',
          code: 'COOLING_CENTERS_ERROR',
        ));
      }

      final data = jsonDecode(response.body);
      final elements = data['elements'] as List? ?? [];

      if (elements.isEmpty) {
        print('ℹ️ No facilities found for this area');
        return Result.success(<CoolingCenter>[]);
      }

      final centers = <CoolingCenter>[];

      for (final e in elements) {
        // Get coordinates (handle both nodes and ways)
        double? centerLat;
        double? centerLon;

        if (e['lat'] != null && e['lon'] != null) {
          centerLat = (e['lat'] as num).toDouble();
          centerLon = (e['lon'] as num).toDouble();
        } else if (e['center'] != null) {
          centerLat = (e['center']['lat'] as num).toDouble();
          centerLon = (e['center']['lon'] as num).toDouble();
        }

        if (centerLat == null || centerLon == null) continue;

        final tags = e['tags'] as Map<String, dynamic>? ?? {};
        // Match web app's name extraction priority
        final name = tags['name'] ?? 
                     tags['name:en'] ?? 
                     tags['name:hi'] ?? 
                     tags['name:ta'];

        if (name == null || name.toString().trim().isEmpty) continue;

        final distance = calculateDistance(lat, lon, centerLat, centerLon);

        // Only include facilities within the radius
        if (distance > radiusMeters) continue;

        String type = _mapFacilityType(tags);

        centers.add(CoolingCenter(
          id: e['id'].toString(),
          name: name.toString(),
          type: type,
          lat: centerLat,
          lon: centerLon,
          distance: distance.round(),
          address: _buildAddress(tags),
          phone: tags['phone'] ?? tags['contact:phone'],
          website: tags['website'] ?? tags['contact:website'],
          openingHours: tags['opening_hours'],
          hasAc: tags['air_conditioning'] == 'yes',
          hasWater: tags['drinking_water'] == 'yes',
          accessibility: tags['wheelchair'],
        ));
      }

      // Sort by distance
      centers.sort((a, b) => a.distance.compareTo(b.distance));

      // Limit to 20 results to keep responses lightweight
      final limitedCenters = centers.take(20).toList();

      // Cache results
      await CacheService.setCacheList(
        cacheKey,
        limitedCenters.map((c) => c.toJson()).toList(),
        ttl: _cacheTtl,
      );

      print('✅ CoolingCenterService: Found ${limitedCenters.length} facilities');
      return Result.success(limitedCenters);
    } on SocketException {
      return Result.failure(NetworkException.noConnection());
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return Result.failure(NetworkException.timeout());
      }
      print('❌ CoolingCenterService Error: $e');
      return Result.failure(ApiException(
        message: 'Failed to load cooling centers. Please try again.',
        code: 'COOLING_CENTERS_ERROR',
        originalError: e,
      ));
    }
  }

  /// Search cooling centers by city name using Nominatim + Overpass
  ///
  /// Mirrors web `searchCoolingCentersByCity(cityName)`:
  /// 1. Geocode city with Nominatim
  /// 2. Call [findNearbyCoolingCenters] with resulting coordinates
  static Future<Result<List<CoolingCenter>>> searchCoolingCentersByCity(
    String cityName, {
    int radiusMeters = 4000,
  }) async {
    if (cityName.trim().isEmpty) {
      return Result.success(<CoolingCenter>[]);
    }

    try {
      final query = Uri.encodeQueryComponent(cityName.trim());
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=json&q=$query&limit=1',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'HeatSenseAI/1.0 (cooling-centers)',
        },
      ).timeout(_requestTimeout);

      if (response.statusCode != 200) {
        print('⚠️ Nominatim error: ${response.statusCode}');
        return Result.success(<CoolingCenter>[]);
      }

      final data = jsonDecode(response.body);
      if (data is! List || data.isEmpty) {
        print('ℹ️ Nominatim: no results for "$cityName"');
        return Result.success(<CoolingCenter>[]);
      }

      final first = data.first;
      final lat = double.tryParse(first['lat'] as String? ?? '');
      final lon = double.tryParse(first['lon'] as String? ?? '');
      if (lat == null || lon == null) {
        return Result.success(<CoolingCenter>[]);
      }

      return await findNearbyCoolingCenters(
        lat,
        lon,
        radiusMeters: radiusMeters,
        forceRefresh: true,
      );
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return Result.failure(NetworkException.timeout());
      }
      print('❌ searchCoolingCentersByCity error: $e');
      return Result.failure(ApiException(
        message: 'Failed to search cooling centers',
        code: 'CITY_SEARCH_ERROR',
        originalError: e,
      ));
    }
  }

  /// Map OSM tags to facility type - EXACT MATCH with web app
  static String _mapFacilityType(Map<String, dynamic> tags) {
    if (tags['amenity'] == 'community_centre' || tags['amenity'] == 'community_hall') {
      return 'Community Center';
    }
    if (tags['amenity'] == 'library') return 'Library';
    if (tags['shop'] == 'mall') return 'Shopping Mall';
    if (tags['amenity'] == 'hospital') return 'Hospital';
    if (tags['amenity'] == 'clinic') return 'Clinic';
    if (tags['leisure'] == 'park') return 'Public Park';
    if (tags['leisure'] == 'garden') return 'Garden';
    if (tags['railway'] == 'station' && tags['station'] == 'subway') {
      return 'Metro Station';
    }
    if (tags['railway'] == 'station') return 'Railway Station';
    if (tags['amenity'] == 'bus_station') return 'Bus Station';
    if (tags['amenity'] == 'place_of_worship' || 
        tags['amenity'] == 'temple' || 
        tags['amenity'] == 'mosque' || 
        tags['amenity'] == 'church') {
      return 'Place of Worship';
    }
    if (tags['tourism'] == 'museum') return 'Museum';
    return 'Public Facility';
  }

  /// Build address string from OSM tags
  static String? _buildAddress(Map<String, dynamic> tags) {
    final parts = <String>[];
    
    if (tags['addr:full'] != null) {
      return tags['addr:full'] as String;
    }
    
    if (tags['addr:housename'] != null) parts.add(tags['addr:housename']);
    if (tags['addr:housenumber'] != null) parts.add(tags['addr:housenumber']);
    if (tags['addr:street'] != null) parts.add(tags['addr:street']);
    if (tags['addr:city'] != null) parts.add(tags['addr:city']);
    
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// Calculate distance using Haversine formula
  /// 
  /// EXACT MATCH with React: calculateDistance()
  /// Returns distance in meters
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const R = 6371e3; // Earth's radius in meters
    final phi1 = lat1 * pi / 180;
    final phi2 = lat2 * pi / 180;
    final deltaPhi = (lat2 - lat1) * pi / 180;
    final deltaLambda = (lon2 - lon1) * pi / 180;

    final a = sin(deltaPhi / 2) * sin(deltaPhi / 2) +
        cos(phi1) * cos(phi2) * sin(deltaLambda / 2) * sin(deltaLambda / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c;
  }

  /// Generate Google Maps directions URL
  static String getGoogleMapsDirectionsUrl(
    double destLat,
    double destLon, {
    double? userLat,
    double? userLon,
    String destinationName = '',
  }) {
    if (userLat != null && userLon != null) {
      final encodedName = Uri.encodeComponent(
        destinationName.isEmpty ? 'Cooling Center' : destinationName,
      );
      return 'https://www.google.com/maps/dir/?api=1&origin=$userLat,$userLon&destination=$destLat,$destLon&destination_place_id=$encodedName';
    }
    return 'https://www.google.com/maps/search/?api=1&query=$destLat,$destLon';
  }

  /// Open Google Maps directions
  static Future<Result<bool>> openGoogleMapsDirections(
    double destLat,
    double destLon, {
    double? userLat,
    double? userLon,
    String destinationName = '',
  }) async {
    try {
      final url = getGoogleMapsDirectionsUrl(
        destLat,
        destLon,
        userLat: userLat,
        userLon: userLon,
        destinationName: destinationName,
      );

      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return Result.success(true);
      }
      
      return Result.failure(const ApiException(
        message: 'Could not open Google Maps',
        code: 'LAUNCH_ERROR',
      ));
    } catch (e) {
      return Result.failure(ApiException(
        message: 'Failed to open directions',
        code: 'LAUNCH_ERROR',
        originalError: e,
      ));
    }
  }

  /// Call a phone number
  static Future<Result<bool>> callPhoneNumber(String phoneNumber) async {
    try {
      final uri = Uri.parse('tel:$phoneNumber');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return Result.success(true);
      }
      
      return Result.failure(const ApiException(
        message: 'Could not open phone dialer',
        code: 'LAUNCH_ERROR',
      ));
    } catch (e) {
      return Result.failure(ApiException(
        message: 'Failed to initiate call',
        code: 'LAUNCH_ERROR',
        originalError: e,
      ));
    }
  }

  /// Open a website URL
  static Future<Result<bool>> openWebsite(String websiteUrl) async {
    try {
      String url = websiteUrl;
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }

      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return Result.success(true);
      }
      
      return Result.failure(const ApiException(
        message: 'Could not open website',
        code: 'LAUNCH_ERROR',
      ));
    } catch (e) {
      return Result.failure(ApiException(
        message: 'Failed to open website',
        code: 'LAUNCH_ERROR',
        originalError: e,
      ));
    }
  }

  /// Mock cooling centers for testing/fallback
  static List<CoolingCenter> _getMockCoolingCenters(double lat, double lon) {
    return [
      CoolingCenter(
        id: 'mock-1',
        name: 'Community Center',
        type: 'Community Center',
        lat: lat + 0.01,
        lon: lon + 0.01,
        distance: 1200,
        address: '123 Main Street',
        openingHours: 'Mon-Fri 9:00-17:00',
        hasAc: true,
        hasWater: true,
      ),
      CoolingCenter(
        id: 'mock-2',
        name: 'Public Library',
        type: 'Library',
        lat: lat - 0.008,
        lon: lon + 0.012,
        distance: 1500,
        openingHours: 'Mon-Sat 10:00-18:00',
        hasAc: true,
        hasWater: true,
      ),
      CoolingCenter(
        id: 'mock-3',
        name: 'City Mall',
        type: 'Shopping Mall',
        lat: lat + 0.015,
        lon: lon - 0.005,
        distance: 2000,
        openingHours: 'Daily 10:00-21:00',
        hasAc: true,
        hasWater: true,
      ),
      CoolingCenter(
        id: 'mock-4',
        name: 'Railway Station',
        type: 'Railway Station',
        lat: lat - 0.02,
        lon: lon - 0.01,
        distance: 2500,
        openingHours: '24/7',
        hasWater: true,
      ),
      CoolingCenter(
        id: 'mock-5',
        name: 'District Hospital',
        type: 'Hospital',
        lat: lat + 0.025,
        lon: lon + 0.02,
        distance: 3000,
        phone: '108',
        openingHours: '24/7',
        hasAc: true,
        hasWater: true,
      ),
    ];
  }

  /// Clear cache for a location
  static Future<void> clearCache(double lat, double lon) async {
    await CacheService.remove(CacheService.coolingCentersCacheKey(lat, lon));
  }

  /// Clear all cooling center caches
  static Future<void> clearAllCache() async {
    await CacheService.removeByPrefix('cooling_centers_');
  }
}

