import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../config/env.dart';
import '../models/models.dart';
import 'cache_service.dart';
import 'advisory_service.dart';
import 'result.dart';

/// AI Service - Groq LLM integration for personalized advisories
/// 
/// Uses Groq's fast inference API with Llama 3.3 70B model.
/// Includes request deduplication, caching, and fallback to static advisories.
/// 
/// Matches React app's src/services/aiService.js
class AIService {
  static Future<HeatAdvisory?>? _inFlightRequest;
  static const Duration _requestTimeout = Duration(seconds: 30);
  static const Duration _cacheTtl = Duration(hours: 1);

  /// Check if AI service is available (Groq API key configured)
  static bool get isAvailable => Env.isGroqConfigured;

  /// Get AI-generated heat advisory
  /// 
  /// Features:
  /// - Cache-first with 1-hour TTL
  /// - Request deduplication (prevents duplicate API calls)
  /// - Automatic fallback to static advisories on failure
  static Future<Result<HeatAdvisory>> getHeatAdvisory({
    required UserProfile profile,
    required CurrentWeather weather,
    required RiskResult riskScore,
    String language = 'en',
    bool forceRefresh = false,
  }) async {
    try {
      // Generate cache key
      final cacheKey = CacheService.advisoryCacheKey(
        profile.id,
        riskScore.score,
        riskScore.level.displayName,
        profile.housingType ?? 'none',
        language,
      );

      // Check cache first
      if (!forceRefresh) {
        final cached = CacheService.getCachedJson(cacheKey);
        if (cached != null) {
          print('⚡ AIService: Serving from cache');
          return Result.success(_parseAdvisory(cached, language));
        }
      }

      // Check if Groq is configured
      if (!isAvailable) {
        print('⚠️ AIService: Groq not configured, using fallback');
        return Result.success(_getFallbackAdvisory(profile, weather, riskScore));
      }

      // Request deduplication - prevent duplicate concurrent requests
      if (_inFlightRequest != null) {
        print('🛡️ AIService: Reusing in-flight request');
        final result = await _inFlightRequest;
        return Result.success(result!);
      }

      print('🚀 AIService: Starting new API call');

      _inFlightRequest = _makeGroqRequest(profile, weather, riskScore, language);
      
      try {
        final result = await _inFlightRequest;
        _inFlightRequest = null;

        if (result != null) {
          // Cache the result
          await CacheService.setCacheJson(cacheKey, _advisoryToJson(result), ttl: _cacheTtl);
          print('💾 AIService: Advisory cached');
          return Result.success(result);
        }
      } finally {
        _inFlightRequest = null;
      }

      // If we get here, something went wrong
      return Result.success(_getFallbackAdvisory(profile, weather, riskScore));
    } catch (e) {
      print('❌ AIService Error: $e');
      _inFlightRequest = null;
      return Result.success(_getFallbackAdvisory(profile, weather, riskScore));
    }
  }

  /// Make actual Groq API request
  static Future<HeatAdvisory?> _makeGroqRequest(
    UserProfile profile,
    CurrentWeather weather,
    RiskResult riskScore,
    String language,
  ) async {
    final apiKey = Env.groqApiKey;

    // Build context
    final currentHour = DateTime.now().hour;
    final isPeakHeat = currentHour >= 12 && currentHour <= 16;
    final timeContext = isPeakHeat
        ? 'CURRENT TIME: $currentHour:00 - This is PEAK HEAT HOURS (12PM-4PM). Extreme caution required.'
        : 'CURRENT TIME: $currentHour:00';

    // Build housing context
    String housingContext = '';
    if (profile.housingType != null) {
      final normalizedHousing = profile.housingType!.toLowerCase();
      if (normalizedHousing == 'tin_sheet' || normalizedHousing == 'asbestos') {
        housingContext =
            'HOUSING: User lives in a temporary structure (${normalizedHousing == 'tin_sheet' ? 'Metal/Tin Sheet Roof' : 'Asbestos Sheet'}) with high heat retention. Indoor temperatures can be 3-5°C hotter than outside.';
      } else if (normalizedHousing == 'concrete') {
        housingContext = 'HOUSING: User lives in a standard concrete home.';
      }
    }

    // Build user prompt
    final healthConditionsText = profile.healthConditions.isNotEmpty
        ? profile.healthConditions.join(', ')
        : 'None';

    final userPrompt = '''
User: ${profile.age ?? 'Unknown'}yo ${profile.gender ?? 'Unknown'}, Occupation: ${profile.occupation ?? 'Unknown'}.

Health Conditions: $healthConditionsText.

Current Weather: ${weather.temp}°C, Humidity ${weather.humidity}%, Feels Like ${weather.feelsLike}°C.

${housingContext.isNotEmpty ? '$housingContext\n\n' : ''}$timeContext

Risk Level: ${riskScore.level.displayName} (${riskScore.score}/100).
''';

    // Get language name
    String langName = 'English';
    if (language == 'ta') {
      langName = 'Tamil';
    } else if (language == 'hi') {
      langName = 'Hindi';
    } else if (language == 'mr') {
      langName = 'Marathi';
    }

    // Determine urgency based on conditions
    String urgencyRule;
    if (weather.temp < 30) {
      urgencyRule = 'Current temperature is safe. Be informative but calm.';
    } else if (weather.temp > 35 || riskScore.isHighRisk) {
      urgencyRule = 'Temperature is dangerously high. Be urgent in recommendations.';
    } else {
      urgencyRule = 'Temperature is moderate. Provide balanced advice.';
    }

    // Build system prompt
    final systemPrompt = '''
You are an expert Occupational Health & Safety Officer specializing in India's heatwaves. Return a comprehensive, actionable safety plan in JSON format.

RULES:
1. Do NOT hallucinate dangers if temperature is safe (< 30°C).
2. $urgencyRule
3. Tailor advice to the user's occupation, age, and health conditions.
4. Include specific, actionable tips - not generic advice.
5. Return ONLY valid JSON with this exact structure:
{
  "summary": "One sentence alert tailored to user's situation",
  "dos": ["Specific action 1", "Specific action 2", "Specific action 3"],
  "donts": ["Specific thing to avoid 1", "Specific thing to avoid 2", "Specific thing to avoid 3"],
  "hydration": {"amount": "e.g., 250ml", "frequency": "e.g., every 20 mins", "message": "Personalized explanation"},
  "activity_management": ["Specific tip 1", "Specific tip 2"],
  "clothing": ["Specific recommendation 1", "Specific recommendation 2"],
  "warning_signs": ["Symptom to watch 1", "Symptom to watch 2"],
  "housing_tips": ["Cooling tip for their housing type 1", "Cooling tip 2"]
}

${language != 'en' ? 'OUTPUT RULE: All values MUST be in $langName. Only JSON keys in English.' : ''}
''';

    try {
      final response = await http
          .post(
            Uri.parse(Constants.groqApiUrl),
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': 'llama-3.3-70b-versatile',
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              'temperature': 0.7,
              'max_tokens': 1000,
              'response_format': {'type': 'json_object'},
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        print('❌ Groq API error: ${response.statusCode} - ${response.body}');
        return _getFallbackAdvisory(profile, weather, riskScore);
      }

      final responseJson = jsonDecode(response.body);
      final content = responseJson['choices'][0]['message']['content'];
      final advisoryData = jsonDecode(content);

      print('✅ AIService: Advisory generated');
      return _parseAdvisory(advisoryData, language);
    } on SocketException {
      print('❌ AIService: Network error');
      return _getFallbackAdvisory(profile, weather, riskScore);
    } on FormatException catch (e) {
      print('❌ AIService: JSON parse error: $e');
      return _getFallbackAdvisory(profile, weather, riskScore);
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        print('❌ AIService: Request timeout');
      } else {
        print('❌ AIService: Error: $e');
      }
      return _getFallbackAdvisory(profile, weather, riskScore);
    }
  }

  /// Parse advisory from JSON
  static HeatAdvisory _parseAdvisory(Map<String, dynamic> json, String language) {
    return HeatAdvisory(
      summary: json['summary'] as String? ?? 'Stay safe in the heat.',
      dos: _parseStringList(json['dos']),
      donts: _parseStringList(json['donts']),
      hydration: json['hydration'] != null
          ? HydrationGuide.fromJson(json['hydration'])
          : HydrationGuide.empty(),
      activityManagement: _parseStringList(json['activity_management']),
      clothing: _parseStringList(json['clothing']),
      warningSigns: _parseStringList(json['warning_signs']),
      housingTips: _parseStringList(json['housing_tips']),
      generatedAt: DateTime.now(),
      language: language,
    );
  }

  /// Convert advisory to JSON for caching
  static Map<String, dynamic> _advisoryToJson(HeatAdvisory advisory) {
    return {
      'summary': advisory.summary,
      'dos': advisory.dos,
      'donts': advisory.donts,
      'hydration': {
        'amount': advisory.hydration.amount,
        'frequency': advisory.hydration.frequency,
        'message': advisory.hydration.message,
      },
      'activity_management': advisory.activityManagement,
      'clothing': advisory.clothing,
      'warning_signs': advisory.warningSigns,
      'housing_tips': advisory.housingTips,
      'generated_at': advisory.generatedAt?.toIso8601String(),
      'language': advisory.language,
    };
  }

  /// Parse list of strings from JSON (handles null/missing gracefully)
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  /// Generate fallback advisory when AI is unavailable
  static HeatAdvisory _getFallbackAdvisory(
    UserProfile profile,
    CurrentWeather weather,
    RiskResult riskScore,
  ) {
    final isHighRisk = riskScore.isHighRisk || weather.temp > 35;
    final housingTips = AdvisoryService.getHousingTips(profile.housingType);
    final healthTips = AdvisoryService.getHealthTips(
      profile.occupation,
      profile.healthConditions,
    );
    final hydration = AdvisoryService.getHydrationGuide(
      riskScore.level,
      profile.occupation,
    );

    return HeatAdvisory(
      summary: isHighRisk
          ? 'High heat risk detected. Take immediate precautions and stay hydrated.'
          : 'Stay safe in the heat. Monitor your health and stay hydrated.',
      dos: [
        'Drink water regularly throughout the day',
        'Take breaks in shaded or air-conditioned areas',
        'Wear light-colored, loose-fitting clothing',
        if (healthTips.isNotEmpty) healthTips.first,
      ],
      donts: [
        'Avoid prolonged sun exposure during peak hours (12PM-4PM)',
        "Don't skip meals or hydration",
        'Avoid alcohol and caffeinated beverages',
      ],
      hydration: hydration,
      activityManagement: [
        'Take frequent breaks in shaded areas',
        'Avoid strenuous activity during peak heat hours',
        'Plan outdoor work for early morning or evening',
      ],
      clothing: [
        'Wear light-colored, breathable fabrics',
        'Use a wide-brimmed hat or cap',
        'Wear sunglasses to protect eyes',
      ],
      warningSigns: AdvisoryService.getWarningSigns().take(5).toList(),
      housingTips: housingTips,
      generatedAt: DateTime.now(),
      language: 'en',
    );
  }

  /// Get AI-generated hydration advisory
  /// 
  /// Returns personalized hydration recommendations based on:
  /// - Current temperature and humidity
  /// - User's age, occupation, and health conditions
  /// - Calculated risk score
  static Future<Result<HydrationGuide>> getHydrationAdvisory({
    required UserProfile profile,
    required CurrentWeather weather,
    required RiskResult riskResult,
    String language = 'en',
    bool forceRefresh = false,
  }) async {
    try {
      // Generate cache key for hydration
      final cacheKey = 'hydration_cache_${profile.id}_${riskResult.score}_$language';

      // Check cache first
      if (!forceRefresh) {
        final cached = CacheService.getCachedJson(cacheKey);
        if (cached != null) {
          final cacheAge = CacheService.getCacheAgeSeconds(cacheKey);
          print('⚡ AIService: Hydration advisory from cache (age: ${cacheAge}s)');
          return Result.success(HydrationGuide.fromJson(cached));
        } else {
          print('🔄 AIService: No cached hydration advisory found, calling Groq API...');
        }
      } else {
        print('🔄 AIService: Force refresh requested, calling Groq API...');
      }

      // Check if Groq is configured
      if (!isAvailable) {
        print('⚠️ AIService: Groq not configured, using fallback hydration');
        return Result.success(_getFallbackHydration(profile, weather, riskResult));
      }

      print('🚀 AIService: Fetching AI hydration advisory');

      // Build prompt for hydration-specific advisory
      final healthConditionsText = profile.healthConditions.isNotEmpty
          ? profile.healthConditions.join(', ')
          : 'None';

      final userPrompt = '''
User Profile:
- Age: ${profile.age ?? 'Unknown'}
- Occupation: ${profile.occupation ?? 'Unknown'}
- Health Conditions: $healthConditionsText
- Housing Type: ${profile.housingType ?? 'Unknown'}

Current Weather:
- Temperature: ${weather.temp}°C
- Feels Like: ${weather.feelsLike}°C
- Humidity: ${weather.humidity}%

Risk Level: ${riskResult.level.displayName} (Score: ${riskResult.score}/100)
''';

      final systemPrompt = '''
You are a medical expert specializing in heat-related health and hydration.
You MUST provide all advice in the following language: $language.
If the language is Tamil (ta), Hindi (hi), or Marathi (mr), do NOT include any English translations.
Provide personalized hydration recommendations in JSON format.

Return ONLY valid JSON with this structure:
{
  "amount": "e.g., 250ml or 500ml",
  "frequency": "e.g., every 20 minutes or every 1 hour",
  "message": "A clear, descriptive hydration tip (150-200 characters). Include why it's important and any specific considerations for the user's profile."
}

Guidelines:
- Low Risk (0-30): Recommend 250ml every 1 hour
- Medium Risk (31-60): Recommend 250-300ml every 30-45 minutes
- High Risk (61-80): Recommend 400-500ml every 20-30 minutes
- Critical Risk (81-100): Recommend 500ml every 15-20 minutes
- Adjust for outdoor workers, elderly (>60), and those with health conditions
- Messages should be informative and personalized, explaining the importance of hydration for their specific situation
- Example good message: "Drink water regularly to prevent dehydration, especially during physical activity. Monitor your body's signals and increase intake if you feel thirsty."
''';

      final response = await http
          .post(
            Uri.parse(Constants.groqApiUrl),
            headers: {
              'Authorization': 'Bearer ${Env.groqApiKey}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': 'llama-3.3-70b-versatile',
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              'temperature': 0.7,
              'max_tokens': 200,
              'response_format': {'type': 'json_object'},
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        print('❌ AIService: Hydration API error: ${response.statusCode}');
        return Result.success(_getFallbackHydration(profile, weather, riskResult));
      }

      final responseJson = jsonDecode(response.body);
      final content = responseJson['choices'][0]['message']['content'];
      final hydrationData = jsonDecode(content);

      final guide = HydrationGuide.fromJson(hydrationData);

      // Cache the result (reduced TTL to 10 minutes for more frequent updates)
      await CacheService.setCacheJson(cacheKey, guide.toJson(), ttl: const Duration(minutes: 10));
      print('✅ AIService: Hydration advisory generated from Groq API and cached (TTL: 10m)');

      return Result.success(guide);
    } catch (e) {
      print('❌ AIService: Hydration error: $e');
      return Result.success(_getFallbackHydration(profile, weather, riskResult));
    }
  }

  /// Get fallback hydration guide based on risk level
  /// 
  /// Static fallback when AI is slow or offline:
  /// - Low Risk: 250ml every 1 hour
  /// - High/Critical Risk: 500ml every 20 minutes
  static HydrationGuide _getFallbackHydration(
    UserProfile profile,
    CurrentWeather weather,
    RiskResult riskResult,
  ) {
    final riskLevel = riskResult.level;
    
    // Match user's exact requirements
    if (riskLevel == RiskLevel.low) {
      return const HydrationGuide(
        amount: '250ml',
        frequency: 'every 1 hour',
        message: 'Drink water regularly to prevent dehydration, especially during physical activity.',
      );
    } else if (riskLevel == RiskLevel.high || riskLevel == RiskLevel.critical) {
      return const HydrationGuide(
        amount: '500ml',
        frequency: 'every 20 minutes',
        message: 'Drink water regularly to prevent dehydration, especially during physical activity.',
      );
    } else {
      // Medium risk - use AdvisoryService
      final occupation = profile.occupation;
      return AdvisoryService.getHydrationGuide(riskResult.level, occupation);
    }
  }

  /// Clear cached advisories & hydration guides for a user
  static Future<void> clearCache(String profileId) async {
    await CacheService.removeByPrefix('advisory_cache_$profileId');
    await CacheService.removeByPrefix('hydration_cache_$profileId');
  }

  /// Get full advisory report for the Advisory Page
  /// 
  /// This is a convenience wrapper around getHeatAdvisory() that provides
  /// a more descriptive name for the advisory screen context.
  /// Returns a comprehensive report with hydration, activity management,
  /// clothing, and home cooling recommendations.
  static Future<Result<HeatAdvisory>> getFullAdvisoryReport({
    required UserProfile profile,
    required CurrentWeather weather,
    required RiskResult riskScore,
    String language = 'en',
    bool forceRefresh = false,
  }) async {
    return await getHeatAdvisory(
      profile: profile,
      weather: weather,
      riskScore: riskScore,
      language: language,
      forceRefresh: forceRefresh,
    );
  }
}

