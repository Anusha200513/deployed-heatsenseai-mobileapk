import 'package:json_annotation/json_annotation.dart';

part 'user_profile.g.dart';

/// User profile model - matches Supabase 'profiles' table schema
/// 
/// Phone number is stored in E.164 format (+91XXXXXXXXXX) for Twilio/DLT compliance.
/// All fields are nullable to handle partial API responses gracefully.
@JsonSerializable(explicitToJson: true)
class UserProfile {
  /// Unique user ID (matches Supabase auth.users.id)
  final String id;

  /// User's full name
  @JsonKey(name: 'full_name')
  final String? fullName;

  /// Company name (for corporate users)
  @JsonKey(name: 'company_name')
  final String? companyName;

  /// Occupation category (outdoor_worker, delivery, construction, etc.)
  final String? occupation;

  /// Phone number in E.164 format (+91XXXXXXXXXX) for Twilio/DLT SMS compliance
  /// Must include country code for Indian regulatory compliance
  final String? phone;

  /// User's home city for weather defaults
  @JsonKey(name: 'home_city')
  final String? homeCity;

  /// User's age (used for risk calculation)
  final int? age;

  /// Gender (male, female, other)
  final String? gender;

  /// List of health conditions (heart_disease, diabetes, respiratory, etc.)
  @JsonKey(name: 'health_conditions', defaultValue: [])
  final List<String> healthConditions;

  /// Housing/roof type for indoor temperature adjustment
  /// Values: concrete, tin_sheet, asbestos, tiled, hut
  @JsonKey(name: 'housing_type')
  final String? housingType;

  /// Profile creation timestamp
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  /// Last update timestamp
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  /// Email address (from auth, may be stored in profile)
  final String? email;

  const UserProfile({
    required this.id,
    this.fullName,
    this.companyName,
    this.occupation,
    this.phone,
    this.homeCity,
    this.age,
    this.gender,
    this.healthConditions = const [],
    this.housingType,
    this.createdAt,
    this.updatedAt,
    this.email,
  });

  /// Empty profile for initial/loading states
  factory UserProfile.empty() => const UserProfile(
        id: '',
        healthConditions: [],
      );

  /// Create a new profile with just the user ID (for new signups)
  factory UserProfile.initial(String userId) => UserProfile(
        id: userId,
        healthConditions: const [],
        createdAt: DateTime.now(),
      );

  /// Create from Supabase JSON response
  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  /// Convert to JSON for Supabase
  Map<String, dynamic> toJson() => _$UserProfileToJson(this);

  /// Check if profile is empty/uninitialized
  bool get isEmpty => id.isEmpty;

  /// Check if profile is complete (has essential fields filled)
  bool get isComplete =>
      fullName != null &&
      fullName!.isNotEmpty &&
      age != null &&
      occupation != null;

  /// Check if phone is in valid E.164 format for India
  bool get hasValidPhone {
    if (phone == null || phone!.isEmpty) return false;
    // Indian E.164: +91 followed by 10 digits
    final regex = RegExp(r'^\+91[6-9]\d{9}$');
    return regex.hasMatch(phone!);
  }

  /// Get phone formatted for display (without country code)
  String? get displayPhone {
    if (phone == null) return null;
    if (phone!.startsWith('+91')) {
      return phone!.substring(3);
    }
    return phone;
  }

  /// Get first name for greetings
  String get firstName {
    if (fullName == null || fullName!.isEmpty) return 'User';
    return fullName!.split(' ').first;
  }

  /// Create a copy with updated fields
  UserProfile copyWith({
    String? id,
    String? fullName,
    String? companyName,
    String? occupation,
    String? phone,
    String? homeCity,
    int? age,
    String? gender,
    List<String>? healthConditions,
    String? housingType,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? email,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      companyName: companyName ?? this.companyName,
      occupation: occupation ?? this.occupation,
      phone: phone ?? this.phone,
      homeCity: homeCity ?? this.homeCity,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      healthConditions: healthConditions ?? this.healthConditions,
      housingType: housingType ?? this.housingType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      email: email ?? this.email,
    );
  }

  @override
  String toString() => 'UserProfile(id: $id, name: $fullName, city: $homeCity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

