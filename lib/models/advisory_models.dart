import 'package:json_annotation/json_annotation.dart';

part 'advisory_models.g.dart';

/// Hydration guide from AI advisory
@JsonSerializable()
class HydrationGuide {
  /// Amount to drink (e.g., "250ml", "500ml")
  final String amount;

  /// How often to drink (e.g., "every 20 mins")
  final String frequency;

  /// Additional hydration message/tip
  final String message;

  const HydrationGuide({
    required this.amount,
    required this.frequency,
    required this.message,
  });

  /// Default hydration guide
  factory HydrationGuide.empty() => const HydrationGuide(
        amount: '250ml',
        frequency: 'every 30 minutes',
        message: 'Stay hydrated',
      );

  /// Create from JSON
  factory HydrationGuide.fromJson(Map<String, dynamic> json) =>
      _$HydrationGuideFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$HydrationGuideToJson(this);

  /// Create a copy with updated fields
  HydrationGuide copyWith({
    String? amount,
    String? frequency,
    String? message,
  }) {
    return HydrationGuide(
      amount: amount ?? this.amount,
      frequency: frequency ?? this.frequency,
      message: message ?? this.message,
    );
  }

  @override
  String toString() => 'HydrationGuide($amount $frequency)';
}

/// Complete AI-generated heat advisory
/// 
/// Contains personalized recommendations based on user profile,
/// current weather, and risk level.
@JsonSerializable(explicitToJson: true)
class HeatAdvisory {
  /// One-line summary of the current heat situation
  final String summary;

  /// List of things the user should do
  final List<String> dos;

  /// List of things the user should avoid
  final List<String> donts;

  /// Personalized hydration recommendations
  final HydrationGuide hydration;

  /// Activity management tips
  @JsonKey(name: 'activity_management', defaultValue: [])
  final List<String> activityManagement;

  /// Clothing recommendations
  @JsonKey(defaultValue: [])
  final List<String> clothing;

  /// Heat-related warning signs to watch for
  @JsonKey(name: 'warning_signs', defaultValue: [])
  final List<String> warningSigns;

  /// Housing-specific cooling tips
  @JsonKey(name: 'housing_tips', defaultValue: [])
  final List<String> housingTips;

  /// Timestamp when advisory was generated
  @JsonKey(name: 'generated_at')
  final DateTime? generatedAt;

  /// Language code of the advisory
  final String? language;

  const HeatAdvisory({
    required this.summary,
    required this.dos,
    required this.donts,
    required this.hydration,
    this.activityManagement = const [],
    this.clothing = const [],
    this.warningSigns = const [],
    this.housingTips = const [],
    this.generatedAt,
    this.language,
  });

  /// Empty advisory for initial/loading states
  factory HeatAdvisory.empty() => HeatAdvisory(
        summary: 'Loading advisory...',
        dos: const [],
        donts: const [],
        hydration: HydrationGuide.empty(),
        generatedAt: DateTime.now(),
      );

  /// Default fallback advisory when AI is unavailable
  factory HeatAdvisory.fallback() => HeatAdvisory(
        summary: 'Stay safe in the heat. Monitor your health and stay hydrated.',
        dos: const [
          'Drink water regularly throughout the day',
          'Take breaks in shaded or air-conditioned areas',
          'Wear light-colored, loose-fitting clothing',
        ],
        donts: const [
          'Avoid prolonged sun exposure during peak hours (12PM-4PM)',
          "Don't skip meals or hydration",
          'Avoid alcohol and caffeinated beverages',
        ],
        hydration: const HydrationGuide(
          amount: '250-500ml',
          frequency: 'every 20-30 minutes',
          message: 'Drink water regularly to prevent dehydration',
        ),
        activityManagement: const [
          'Take frequent breaks in shaded areas',
          'Avoid strenuous activity during peak heat hours',
        ],
        clothing: const [
          'Wear light-colored, breathable fabrics',
          'Use a wide-brimmed hat or cap',
        ],
        warningSigns: const [
          'Dizziness or lightheadedness',
          'Nausea or vomiting',
          'Excessive sweating or lack of sweating',
          'Rapid heartbeat',
        ],
        housingTips: const [
          'Keep curtains closed during peak afternoon hours',
          'Use fans to circulate air',
        ],
        generatedAt: DateTime.now(),
        language: 'en',
      );

  /// Create from JSON
  factory HeatAdvisory.fromJson(Map<String, dynamic> json) =>
      _$HeatAdvisoryFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$HeatAdvisoryToJson(this);

  /// Get all tips as a flat list
  List<String> get allTips => [
        ...dos,
        ...activityManagement,
        ...clothing,
        ...housingTips,
      ];

  /// Check if advisory is stale (older than 1 hour)
  bool get isStale {
    if (generatedAt == null) return true;
    return DateTime.now().difference(generatedAt!).inMinutes > 60;
  }

  /// Create a copy with updated fields
  HeatAdvisory copyWith({
    String? summary,
    List<String>? dos,
    List<String>? donts,
    HydrationGuide? hydration,
    List<String>? activityManagement,
    List<String>? clothing,
    List<String>? warningSigns,
    List<String>? housingTips,
    DateTime? generatedAt,
    String? language,
  }) {
    return HeatAdvisory(
      summary: summary ?? this.summary,
      dos: dos ?? this.dos,
      donts: donts ?? this.donts,
      hydration: hydration ?? this.hydration,
      activityManagement: activityManagement ?? this.activityManagement,
      clothing: clothing ?? this.clothing,
      warningSigns: warningSigns ?? this.warningSigns,
      housingTips: housingTips ?? this.housingTips,
      generatedAt: generatedAt ?? this.generatedAt,
      language: language ?? this.language,
    );
  }

  @override
  String toString() => 'HeatAdvisory(summary: $summary)';
}

/// Emergency contact information
@JsonSerializable()
class EmergencyContact {
  /// Contact name/organization
  final String name;

  /// Phone number
  final String number;

  /// Contact type (emergency, medical, fire, police)
  final String? type;

  /// Icon name for display
  final String? icon;

  const EmergencyContact({
    required this.name,
    required this.number,
    this.type,
    this.icon,
  });

  /// Create from JSON
  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      _$EmergencyContactFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$EmergencyContactToJson(this);

  /// Create a copy with updated fields
  EmergencyContact copyWith({
    String? name,
    String? number,
    String? type,
    String? icon,
  }) {
    return EmergencyContact(
      name: name ?? this.name,
      number: number ?? this.number,
      type: type ?? this.type,
      icon: icon ?? this.icon,
    );
  }

  @override
  String toString() => 'EmergencyContact($name: $number)';
}

/// Static advisories organized by category
@JsonSerializable()
class StaticAdvisories {
  /// Advisories grouped by category
  final Map<String, List<String>> categories;

  const StaticAdvisories({
    required this.categories,
  });

  /// Empty advisories
  factory StaticAdvisories.empty() =>
      const StaticAdvisories(categories: {});

  /// Create from JSON
  factory StaticAdvisories.fromJson(Map<String, dynamic> json) =>
      _$StaticAdvisoriesFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$StaticAdvisoriesToJson(this);

  /// Get all advisories as a flat list
  List<String> get allAdvisories =>
      categories.values.expand((x) => x).toList();

  /// Get advisories for a specific category
  List<String> getCategory(String category) =>
      categories[category] ?? [];

  /// Create a copy with updated fields
  StaticAdvisories copyWith({
    Map<String, List<String>>? categories,
  }) {
    return StaticAdvisories(
      categories: categories ?? this.categories,
    );
  }
}

/// Health tip model
@JsonSerializable()
class HealthTip {
  /// Tip content
  final String tip;

  /// Category (hydration, activity, medical, etc.)
  final String? category;

  /// Priority (1 = highest)
  final int? priority;

  /// Target audience (occupation or health condition)
  final String? targetAudience;

  const HealthTip({
    required this.tip,
    this.category,
    this.priority,
    this.targetAudience,
  });

  /// Create from JSON
  factory HealthTip.fromJson(Map<String, dynamic> json) =>
      _$HealthTipFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$HealthTipToJson(this);

  /// Create a copy with updated fields
  HealthTip copyWith({
    String? tip,
    String? category,
    int? priority,
    String? targetAudience,
  }) {
    return HealthTip(
      tip: tip ?? this.tip,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      targetAudience: targetAudience ?? this.targetAudience,
    );
  }
}

