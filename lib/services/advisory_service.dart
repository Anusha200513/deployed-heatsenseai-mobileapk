import '../models/models.dart';

/// Static Advisory Service
/// 
/// Provides pre-defined heat advisories, health tips, and emergency contacts.
/// Used as fallback when AI service is unavailable.
/// 
/// Matches React app's src/services/advisoryService.js
class AdvisoryService {
  static String _norm(String? x) => (x ?? '').trim().toLowerCase();

  // ===========================================
  // Risk-Based Advisories
  // ===========================================

  /// Get static advisories by risk level
  /// 
  /// EXACT MATCH with React: getAdvisories()
  static StaticAdvisories getAdvisories(String riskLevel) {
    final lvl = _norm(riskLevel);

    if (lvl == 'critical') {
      return const StaticAdvisories(categories: {
        'hydration': ['Drink water every 15-20 minutes'],
        'activity': ['Avoid all outdoor activities'],
        'location': ['Stay in air-conditioned spaces'],
        'warning': ['Seek medical help if dizzy or nauseous'],
        'safety': ['Inform family/colleagues of whereabouts'],
      });
    }

    if (lvl == 'high') {
      return const StaticAdvisories(categories: {
        'hydration': ['Increase water intake significantly'],
        'activity': ['Limit outdoor activities to morning/evening'],
        'clothing': ['Wear light-colored, loose-fitting clothes'],
        'breaks': ['Take frequent breaks in shade'],
        'timing': ['Avoid peak sun hours (11 AM - 4 PM)'],
      });
    }

    if (lvl == 'medium') {
      return const StaticAdvisories(categories: {
        'activity': ['Be cautious during outdoor activities'],
        'hydration': ['Stay hydrated throughout the day'],
        'clothing': ['Wear breathable clothing'],
        'protection': ['Use sunscreen and hat'],
        'planning': ['Plan outdoor work during cooler hours'],
      });
    }

    // Low risk
    return const StaticAdvisories(categories: {
      'normal': ['Normal activities are safe'],
      'hydration': ['Maintain regular hydration'],
      'monitoring': ['Monitor weather updates'],
      'preparation': ['Dress appropriately for weather'],
    });
  }

  /// Get all advisories as a flat list
  static List<String> advisoriesFor(String level) {
    final adv = getAdvisories(level);
    return adv.allAdvisories;
  }

  // ===========================================
  // Emergency Contacts
  // ===========================================

  /// Get emergency contacts for India
  /// 
  /// EXACT MATCH with React: getEmergencyContacts()
  static List<EmergencyContact> getEmergencyContacts() {
    return const [
      EmergencyContact(
        name: 'National Emergency',
        number: '112',
        type: 'emergency',
        icon: 'emergency',
      ),
      EmergencyContact(
        name: 'Ambulance',
        number: '108',
        type: 'medical',
        icon: 'local_hospital',
      ),
      EmergencyContact(
        name: 'Fire',
        number: '101',
        type: 'fire',
        icon: 'local_fire_department',
      ),
      EmergencyContact(
        name: 'Police',
        number: '100',
        type: 'police',
        icon: 'local_police',
      ),
      EmergencyContact(
        name: 'Women Helpline',
        number: '1091',
        type: 'helpline',
        icon: 'support',
      ),
      EmergencyContact(
        name: 'Disaster Management',
        number: '1078',
        type: 'disaster',
        icon: 'warning',
      ),
    ];
  }

  // ===========================================
  // Health Tips
  // ===========================================

  /// Get health tips based on occupation and conditions
  /// 
  /// EXACT MATCH with React: getHealthTips()
  static List<String> getHealthTips(String? occupation, List<String> healthConditions) {
    final occ = _norm(occupation);
    final conds = healthConditions.map(_norm).toList();
    final tips = <String>[];

    // Occupation-based tips
    if (occ.contains('outdoor') ||
        occ.contains('delivery') ||
        occ.contains('construction')) {
      tips.addAll([
        'Carry water and ORS; sip regularly',
        'Take shade breaks every 30 minutes',
        'Avoid peak sun (11 AM - 4 PM)',
        'Wear a wide-brimmed hat and sunglasses',
        'Use wet towels on neck and wrists for cooling',
      ]);
    } else if (occ.contains('indoor') || occ.contains('office')) {
      tips.addAll([
        'Ensure good ventilation and fans',
        'Drink water at regular intervals',
        'Take short walking breaks',
        'Keep a water bottle at your desk',
      ]);
    } else if (occ.contains('student')) {
      tips.addAll([
        'Schedule sports in early morning or evening',
        'Use cap and sunscreen for outdoor activities',
        'Carry water bottle to school',
        'Stay in shade during lunch breaks',
      ]);
    } else if (occ.contains('homemaker')) {
      tips.addAll([
        'Avoid cooking during peak afternoon hours',
        'Use exhaust fans while cooking',
        'Keep windows open for ventilation in mornings',
        'Take rest during the hottest part of the day',
      ]);
    } else if (occ.contains('pregnant')) {
      tips.addAll([
        'Stay in cool, well-ventilated areas',
        'Drink extra fluids throughout the day',
        'Avoid prolonged standing or walking in heat',
        'Wear loose, breathable cotton clothing',
        'Monitor for signs of overheating',
      ]);
    } else if (occ.contains('senior')) {
      tips.addAll([
        'Stay indoors during peak heat hours',
        'Drink water even if not feeling thirsty',
        'Take medications as prescribed',
        'Have someone check on you regularly',
        'Know the signs of heat exhaustion',
      ]);
    }

    // Health condition-based tips
    if (conds.any((c) => c.contains('heart'))) {
      tips.addAll([
        'Avoid strenuous activity in heat',
        'Monitor for unusual fatigue or chest discomfort',
        'Take medications on time',
        'Rest in air-conditioned spaces when possible',
      ]);
    }
    
    if (conds.any((c) => c.contains('diabetes'))) {
      tips.addAll([
        'Monitor blood glucose more frequently in heat',
        'Stay well-hydrated',
        'Store insulin properly (keep cool)',
        'Carry glucose tablets or snacks',
      ]);
    }
    
    if (conds.any((c) => c.contains('respiratory'))) {
      tips.addAll([
        'Avoid polluted, hot air',
        'Carry inhaler at all times',
        'Stay in filtered/air-conditioned environments',
        'Avoid outdoor exercise during high pollution days',
      ]);
    }
    
    if (conds.any((c) => c.contains('bp') || c.contains('hypertension'))) {
      tips.addAll([
        'Limit heat exposure',
        'Take blood pressure medication on time',
        'Avoid sudden temperature changes',
        'Monitor blood pressure regularly',
      ]);
    }

    if (conds.any((c) => c.contains('kidney'))) {
      tips.addAll([
        'Drink fluids as recommended by your doctor',
        'Avoid excessive salt intake',
        'Stay cool to prevent dehydration',
      ]);
    }

    // Remove duplicates and return
    return tips.toSet().toList();
  }

  // ===========================================
  // Housing Tips
  // ===========================================

  /// Get housing-specific cooling tips
  /// 
  /// EXACT MATCH with React: getHousingTips()
  static List<String> getHousingTips(String? housingType) {
    if (housingType == null || housingType.isEmpty) {
      return const [
        'Keep curtains and windows closed during peak afternoon hours (12 PM - 4 PM) to trap cool air inside.',
        'Use fans to circulate air',
        'Stay in the coolest room of the house during peak heat hours',
      ];
    }

    final normalized = housingType.trim().toLowerCase();

    if (normalized == 'tin_sheet') {
      return const [
        'Cover your roof with wet gunny bags or coir mats during peak hours',
        'Sprinkle water on the roof at 2 PM and 6 PM to reduce indoor heat',
        'Ensure cross-ventilation by opening windows on opposite sides',
        'Use light-colored materials to reflect heat if possible',
        'Consider installing a false ceiling to reduce direct heat transfer',
      ];
    }

    if (normalized == 'asbestos') {
      return const [
        'Hang wet bedsheets inside windows to cool incoming air',
        'Do not wet asbestos sheets directly when hot to avoid damage',
        'Use fans to circulate air and create a cooling effect',
        'Keep the house well-ventilated during cooler hours',
        'Consider whitewashing the roof to reflect sunlight',
      ];
    }

    if (normalized == 'hut' || normalized == 'thatched') {
      return const [
        'Thatch provides natural insulation - keep it well-maintained',
        'Ensure good air circulation',
        'Use mud flooring to keep the interior cool',
        'Sprinkle water on the floor to reduce temperature',
      ];
    }

    if (normalized == 'tiled') {
      return const [
        'Tiles reflect heat better than most materials',
        'Keep windows shaded during afternoon',
        'Use fans for air circulation',
        'Consider roof gardens or reflective coating for additional cooling',
      ];
    }

    // Default for concrete and others
    return const [
      'Keep curtains and windows closed during peak afternoon hours (12 PM - 4 PM) to trap cool air inside.',
      'Use fans or air circulation to maintain airflow',
      'Stay in the coolest room of the house during peak heat hours',
      'Use exhaust fans to remove hot air from kitchen',
      'Consider using reflective window films to reduce heat gain',
    ];
  }

  // ===========================================
  // Warning Signs
  // ===========================================

  /// Get heat-related warning signs to watch for
  static List<String> getWarningSigns() {
    return const [
      'Heavy sweating or no sweating at all',
      'Cold, pale, and clammy skin',
      'Fast, weak pulse',
      'Nausea or vomiting',
      'Muscle cramps',
      'Tiredness or weakness',
      'Dizziness or fainting',
      'Headache',
      'Confusion or disorientation',
      'High body temperature (above 103°F / 39.4°C)',
      'Hot, red, dry skin',
      'Rapid, strong pulse',
    ];
  }

  /// Get immediate actions for heat emergency
  static List<String> getEmergencyActions() {
    return const [
      'Move to a cool, shaded area immediately',
      'Call for medical help (108 or 112)',
      'Cool the body with water, wet cloths, or ice packs',
      'Give sips of cool water if person is conscious',
      'Loosen tight clothing',
      'Fan the person to increase cooling',
      'Do not give fluids if person is unconscious',
      'Monitor breathing and consciousness',
    ];
  }

  // ===========================================
  // Hydration Guidelines
  // ===========================================

  /// Get hydration recommendations based on risk level and activity
  static HydrationGuide getHydrationGuide(RiskLevel riskLevel, String? occupation) {
    final occ = _norm(occupation);
    final isOutdoor = occ.contains('outdoor') ||
        occ.contains('delivery') ||
        occ.contains('construction');

    switch (riskLevel) {
      case RiskLevel.critical:
        return HydrationGuide(
          amount: isOutdoor ? '500ml' : '300ml',
          frequency: 'every 15 minutes',
          message: 'CRITICAL: Drink water continuously. Add ORS if sweating heavily.',
        );
      case RiskLevel.high:
        return HydrationGuide(
          amount: isOutdoor ? '400ml' : '250ml',
          frequency: 'every 20 minutes',
          message: 'Increase water intake significantly. Consider electrolyte drinks.',
        );
      case RiskLevel.medium:
        return const HydrationGuide(
          amount: '250ml',
          frequency: 'every 30 minutes',
          message: 'Stay hydrated throughout the day. Carry a water bottle.',
        );
      case RiskLevel.low:
        return const HydrationGuide(
          amount: '200ml',
          frequency: 'every hour',
          message: 'Maintain regular hydration. Drink water with meals.',
        );
    }
  }
}

