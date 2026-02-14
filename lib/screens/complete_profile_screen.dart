import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';
import '../utils/utils.dart';
import '../config/constants.dart';
import '../localization/app_localizations.dart';
import 'location_access_screen.dart';
import 'terms_and_conditions_dialog.dart';

class CompleteProfileScreen extends StatefulWidget {
  final bool isEditMode;
  
  const CompleteProfileScreen({
    super.key,
    this.isEditMode = false,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _otherHealthController = TextEditingController();

  String? _selectedGender;
  String? _selectedCity;
  String? _selectedOccupation;
  String? _selectedHousingType;
  List<String> _selectedHealthConditions = [];
  bool _agreeToTerms = false;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Others'];
  final List<String> _cities = [
    'Delhi',
    'Mumbai',
    'Chennai',
    'Kolkata',
    'Bengaluru',
    'Hyderabad',
    'Pune',
    'Ahmedabad',
    'Jaipur',
    'Surat',
    'Lucknow',
    'Kanpur',
    'Nagpur',
    'Indore',
    'Thane',
    'Bhopal',
    'Visakhapatnam',
    'Patna',
    'Vadodara',
    'Ghaziabad',
    'Punjab',
  ];
  // Base occupations list (all available options)
  final List<String> _allOccupations = [
    'Senior Citizen',
    'Pregnant Woman',
    'Delivery',
    'Construction Worker',
    'Outdoor Worker',
    'Indoor/Office',
    'Student',
    'Child (<18)',
    'Other',
  ];
  final List<String> _housingTypes = [
    'Concrete / Pucca House',
    'Tin/Metal Sheet',
    'Asbestos Sheet',
    'Hut/Katcha House',
    'Tiled',
    'Other',
  ];
  final List<String> _healthConditions = [
    'Heart Disease',
    'Diabetes',
    'Respiratory Issues',
    'High Blood Pressure',
    'Others',
    'None',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing profile data if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingProfile();
    });
  }

  void _loadExistingProfile() {
    final authProvider = context.read<AuthProvider>();
    final profile = authProvider.profile;

    if (profile != null) {
      setState(() {
        if (profile.fullName != null) _fullNameController.text = profile.fullName!;
        if (profile.age != null) {
          _ageController.text = profile.age.toString();
          // Trigger occupation filtering based on loaded age
          final newOccupation = _updateOccupationFilter();
          if (newOccupation != null && newOccupation != _selectedOccupation) {
            _selectedOccupation = newOccupation;
          }
        }
        _selectedGender = profile.gender;
        _selectedCity = profile.homeCity;
        _selectedOccupation = profile.occupation;
        _selectedHousingType = profile.housingType;
        if (profile.healthConditions.isNotEmpty) {
          _selectedHealthConditions = List<String>.from(profile.healthConditions);
        } else {
          _selectedHealthConditions = [];
        }
      });
    }
  }

  /// Get filtered occupations based on age and gender
  /// This method only returns the filtered list - it does NOT modify state
  List<String> _getFilteredOccupations() {
    final age = int.tryParse(_ageController.text.trim());
    List<String> filtered = List.from(_allOccupations);

    // Gender-based filtering: Remove 'Pregnant Woman' for Male or Others
    if (_selectedGender == 'Male' || _selectedGender == 'Others') {
      filtered.remove('Pregnant Woman');
    }

    if (age != null) {
      // Age > 60: Hide Student, Child, Construction Worker (Senior Citizen stays visible)
      if (age > 60) {
        filtered.remove('Student');
        filtered.remove('Child (<18)');
        filtered.remove('Construction Worker');
      }
      // Age > 22 and <= 60: Remove Student, Child, and Senior Citizen
      else if (age > 22) {
        filtered.remove('Student');
        filtered.remove('Child (<18)');
        filtered.remove('Senior Citizen'); // Hide Senior Citizen for ages 23-60
      }
      // Age < 18: Hide professional categories and Senior Citizen
      else if (age < 18) {
        filtered.remove('Delivery');
        filtered.remove('Construction Worker');
        filtered.remove('Outdoor Worker');
        filtered.remove('Senior Citizen');
      }
      // Age 18-22: Hide Senior Citizen and Child
      else {
        filtered.remove('Child (<18)');
        filtered.remove('Senior Citizen'); // Hide Senior Citizen for ages 18-22
      }
    } else {
      // If no age entered, show all options (no filtering)
    }

    return filtered;
  }

  /// Update occupation filter when age or gender changes
  /// Returns the new occupation value if auto-selection is needed
  String? _updateOccupationFilter() {
    final filteredOccupations = _getFilteredOccupations();
    final age = int.tryParse(_ageController.text.trim());
    
    // If current selection is not in filtered list, auto-select appropriate option
    if (_selectedOccupation != null && !filteredOccupations.contains(_selectedOccupation)) {
      if (age != null) {
        if (age > 60) {
          return 'Senior Citizen';
        } else if (age < 18) {
          return 'Child (<18)';
        }
      }
      return null; // Clear selection if no auto-select needed
    }
    
    // Auto-select based on age if no selection exists
    if (_selectedOccupation == null && age != null) {
      if (age > 60) {
        return 'Senior Citizen';
      } else if (age < 18) {
        return 'Child (<18)';
      }
    }
    
    return _selectedOccupation; // Keep current selection
  }

  /// Check if profile should be flagged as vulnerable
  bool _isVulnerableProfile() {
    final age = int.tryParse(_ageController.text.trim());
    if (age != null) {
      if (age < 18 || age > 60) return true;
      if (_selectedOccupation == 'Senior Citizen' || 
          _selectedOccupation == 'Child (<18)') {
        return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _otherHealthController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) return;

    // Only require terms agreement in onboarding mode, not edit mode
    if (!widget.isEditMode && !_agreeToTerms) {
      showWarningSnackBar(context, AppLocalizations.of(context).text('profile.terms_required'));
      return;
    }

    setState(() => _isLoading = true);
    showLoadingOverlay(context, message: AppLocalizations.of(context).text('profile.saving_profile'));

    try {
      final authProvider = context.read<AuthProvider>();

      // Prepare health conditions list (multiple selections allowed, None is exclusive)
      List<String> healthConditions = [];
      if (_selectedHealthConditions.contains('None')) {
        // If "None" is selected, clear all other selections
        healthConditions = [];
      } else {
        // Add all selected conditions
        for (final condition in _selectedHealthConditions) {
          if (condition == 'Others' && _otherHealthController.text.isNotEmpty) {
            healthConditions.add(_otherHealthController.text.trim());
          } else if (condition != 'None') {
            healthConditions.add(condition);
          }
        }
      }

      // Log high-risk housing if selected
      if (_selectedHousingType == 'Tin/Metal Sheet') {
        print('⚠️ High-risk housing detected for user: Tin/Metal Sheet');
      }

      // Flag vulnerable profile for risk engine
      if (_isVulnerableProfile()) {
        print('🛡️ Vulnerable Dependent profile detected for risk engine');
      }

      // Build profile data map - matches Supabase schema
      final profileData = <String, dynamic>{
        'full_name': _fullNameController.text.trim(),
        'age': int.tryParse(_ageController.text.trim()),
        'gender': _selectedGender,
        'home_city': _selectedCity,
        'occupation': _selectedOccupation,
        'housing_type': _selectedHousingType,
        'health_conditions': healthConditions,
      };

      // Update profile via AuthProvider
      final result = await authProvider.updateProfile(profileData);

      if (!mounted) return;
      hideLoadingOverlay(context);
      setState(() => _isLoading = false);

      result.when(
        success: (_) {
          if (widget.isEditMode) {
            showSuccessSnackBar(context, AppLocalizations.of(context).text('profile.profile_updated'));
            // Trigger risk recalculation by notifying WeatherProvider
            final weatherProvider = context.read<WeatherProvider>();
            final updatedProfile = authProvider.profile;
            if (updatedProfile != null && weatherProvider.current != null) {
              weatherProvider.calculateRisk(updatedProfile);
            }
            // Navigate back to settings screen
            Navigator.pop(context);
          } else {
            showSuccessSnackBar(context, AppLocalizations.of(context).text('profile.profile_saved'));
            // Navigate to Location Access screen with horizontal slide transition
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const LocationAccessScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1.0, 0.0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOutCubic,
                    )),
                    child: child,
                  );
                },
                transitionDuration: const Duration(milliseconds: 400),
              ),
            );
          }
        },
        failure: (error) {
          showErrorSnackBar(context, error.message);
        },
      );
    } catch (e) {
      if (mounted) {
        hideLoadingOverlay(context);
        setState(() => _isLoading = false);
        showErrorSnackBar(context, '${AppLocalizations.of(context).text('profile.error_saving')}: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: Constants.primaryBackground, // Cream theme
      appBar: AppBar(
        backgroundColor: Constants.primaryBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Constants.primaryText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).text('profile.title'),
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Constants.primaryText,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Profile Form Card
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Subtitle
                          Text(
                            AppLocalizations.of(context).text('profile.subtitle'),
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              color: Constants.secondaryText,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Full Name Field (required)
                          TextFormField(
                            controller: _fullNameController,
                            enabled: !_isLoading,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context).text('profile.full_name'),
                              hintText: AppLocalizations.of(context).text('profile.full_name_hint'),
                              prefixIcon: const Icon(Icons.person_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            style: GoogleFonts.manrope(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppLocalizations.of(context).text('profile.full_name_required');
                              }
                              if (value.trim().length < 2) {
                                return AppLocalizations.of(context).text('profile.full_name_min_length');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Row 1: Age and Gender
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).text('profile.age'),
                                      style: GoogleFonts.manrope(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Constants.primaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _ageController,
                                      keyboardType: TextInputType.number,
                                      enabled: !_isLoading,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(3), // Max 3 digits (100)
                                        _AgeInputFormatter(), // Custom formatter to limit to 100
                                      ],
                                      onChanged: (value) {
                                        // Prevent entering values > 100
                                        final age = int.tryParse(value);
                                        if (age != null && age > 100) {
                                          _ageController.value = TextEditingValue(
                                            text: '100',
                                            selection: TextSelection.collapsed(offset: 3),
                                          );
                                        }
                                        
                                        // Trigger occupation filtering when age changes
                                        setState(() {
                                          final newOccupation = _updateOccupationFilter();
                                          // Always update to ensure valid selection
                                          _selectedOccupation = newOccupation;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        hintText: AppLocalizations.of(context).text('profile.age_hint'),
                                        hintStyle: GoogleFonts.manrope(
                                          color: Colors.grey[400],
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey[100],
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFFF5F26),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      style: GoogleFonts.manrope(
                                        color: Constants.primaryText,
                                      ),
                                      validator: (value) => validateAge(value),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppLocalizations.of(context).text('profile.age_helper'),
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).text('profile.gender'),
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF2C2C2C),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      // Using initialValue for newer Flutter
                                      value: _selectedGender,
                                      isExpanded: true,
                                      dropdownColor: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      elevation: 4,
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF1A2342),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: AppLocalizations.of(context).text('profile.gender_select'),
                                        hintStyle: GoogleFonts.inter(
                                          color: Colors.grey[400],
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey[100],
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFFF5F26),
                                            width: 2,
                                          ),
                                        ),
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                      ),
                                      items: _genders.map((gender) {
                                        String displayGender = gender;
                                        if (gender == 'Male') {
                                          displayGender = AppLocalizations.of(context).text('profile.gender_male');
                                        } else if (gender == 'Female') {
                                          displayGender = AppLocalizations.of(context).text('profile.gender_female');
                                        } else if (gender == 'Others') {
                                          displayGender = AppLocalizations.of(context).text('profile.gender_others');
                                        }
                                        return DropdownMenuItem<String>(
                                          value: gender,
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              displayGender,
                                              style: GoogleFonts.inter(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                color: const Color(0xFF1A2342),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: _isLoading
                                          ? null
                                          : (value) {
                                              setState(() {
                                                _selectedGender = value;
                                                // Update occupation filter when gender changes
                                                final newOccupation = _updateOccupationFilter();
                                                // Always update to ensure valid selection
                                                _selectedOccupation = newOccupation;
                                              });
                                            },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return AppLocalizations.of(context).text('profile.gender_required');
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppLocalizations.of(context).text('profile.gender_helper'),
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // City
                          _buildDropdownField(
                            icon: Icons.location_on_outlined,
                            label: AppLocalizations.of(context).text('profile.city'),
                            hint: AppLocalizations.of(context).text('profile.city_select'),
                            helper: AppLocalizations.of(context).text('profile.city_helper'),
                            value: _selectedCity,
                            items: _cities,
                            onChanged: (value) =>
                                setState(() => _selectedCity = value),
                          ),
                          const SizedBox(height: 20),

                          // Occupation / Status (with smart filtering)
                          _buildDropdownField(
                            icon: Icons.work_outline,
                            label: AppLocalizations.of(context).text('profile.occupation'),
                            hint: AppLocalizations.of(context).text('profile.occupation_select'),
                            helper: AppLocalizations.of(context).text('profile.occupation_helper'),
                            value: _selectedOccupation,
                            items: _getFilteredOccupations(),
                            onChanged: (value) =>
                                setState(() => _selectedOccupation = value),
                          ),
                          const SizedBox(height: 20),

                          // Housing / Roof Type (mandatory)
                          _buildDropdownField(
                            icon: Icons.home_outlined,
                            label: AppLocalizations.of(context).text('profile.housing_type'),
                            hint: AppLocalizations.of(context).text('profile.housing_type_select'),
                            helper: AppLocalizations.of(context).text('profile.housing_type_helper'),
                            value: _selectedHousingType,
                            items: _housingTypes,
                            onChanged: (value) {
                              setState(() => _selectedHousingType = value);
                              // Log high-risk housing detection
                              if (value == 'Tin/Metal Sheet') {
                                print('⚠️ High-risk housing detected for user: Tin/Metal Sheet');
                              }
                            },
                            isRequired: true,
                          ),
                          const SizedBox(height: 24),

                          // Health Conditions Section
                          Row(
                            children: [
                              const Icon(
                                Icons.favorite,
                                color: Color(0xFFE63946),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(context).text('profile.health_conditions'),
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2C2C2C),
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: _healthConditions.map((condition) {
                              final isSelected = _selectedHealthConditions.contains(condition);
                              final isNone = condition == 'None';
                              return GestureDetector(
                                onTap: _isLoading
                                    ? null
                                    : () {
                                        setState(() {
                                          if (isNone) {
                                            // If "None" is clicked, clear all other selections
                                            if (isSelected) {
                                              // Deselect "None"
                                              _selectedHealthConditions.remove('None');
                                            } else {
                                              // Select "None" and clear all others
                                              _selectedHealthConditions = ['None'];
                                              _otherHealthController.clear();
                                            }
                                          } else {
                                            // For other conditions, toggle selection
                                            if (isSelected) {
                                              _selectedHealthConditions.remove(condition);
                                            } else {
                                              // Remove "None" if it's selected (mutually exclusive)
                                              _selectedHealthConditions.remove('None');
                                              _selectedHealthConditions.add(condition);
                                            }
                                            if (condition != 'Others') {
                                              _otherHealthController.clear();
                                            }
                                          }
                                        });
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected && isNone
                                        ? Colors.red.shade50
                                        : isSelected
                                            ? Colors.orange.shade50
                                            : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected && isNone
                                          ? const Color(0xFFE63946)
                                          : isSelected
                                              ? const Color(0xFFFF5F26)
                                              : Colors.grey[300]!,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    _getHealthConditionDisplayName(context, condition),
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected && isNone
                                          ? const Color(0xFFE63946)
                                          : isSelected
                                              ? const Color(0xFFFF5F26)
                                              : const Color(0xFF2C2C2C),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (_selectedHealthConditions.contains('Others')) ...[
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _otherHealthController,
                              enabled: !_isLoading,
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(context).text('profile.health_conditions_other_hint'),
                                hintStyle: GoogleFonts.inter(
                                  color: Colors.grey[400],
                                ),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFFF5F26),
                                    width: 2,
                                  ),
                                ),
                              ),
                              style: GoogleFonts.inter(
                                color: const Color(0xFF2C2C2C),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),

                          // Terms Checkbox (only show in onboarding mode)
                          if (!widget.isEditMode) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: _agreeToTerms,
                                  onChanged: _isLoading
                                      ? null
                                      : (value) {
                                          setState(() {
                                            _agreeToTerms = value ?? false;
                                          });
                                        },
                                  activeColor: const Color(0xFFFF5F26),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: const Color(0xFF2C2C2C),
                                        height: 1.5,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: AppLocalizations.of(context).text('profile.terms_agree'),
                                        ),
                                        TextSpan(
                                          text: AppLocalizations.of(context).text('profile.terms_link'),
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFFF5F26),
                                            decoration: TextDecoration.underline,
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    const TermsAndConditionsDialog(),
                                              );
                                            },
                                        ),
                                        TextSpan(
                                          text: AppLocalizations.of(context).text('profile.terms_and'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Continue Button
                          Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF5F26), Color(0xFFE63946)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF5F26)
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleContinue,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          widget.isEditMode 
                                              ? AppLocalizations.of(context).text('profile.update_profile')
                                              : AppLocalizations.of(context).text('profile.save_profile'),
                                          style: GoogleFonts.manrope(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
          // Loading overlay handled by showLoadingOverlay
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required IconData icon,
    required String label,
    required String hint,
    required String helper,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    bool isRequired = false,
  }) {
    // Ensure the value is in the items list, otherwise set to null to avoid assertion error
    final validValue = (value != null && items.contains(value)) ? value : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF2C2C2C),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF2C2C2C),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: validValue,
          isExpanded: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
          elevation: 4,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A2342),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              color: Colors.grey[400],
            ),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFFF5F26),
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: items.map((item) {
            String displayItem = item;
            // Translate housing types
            if (label == AppLocalizations.of(context).text('profile.housing_type')) {
              displayItem = _getHousingTypeDisplayName(context, item);
            }
            // Translate occupations
            else if (label == AppLocalizations.of(context).text('profile.occupation')) {
              displayItem = _getOccupationDisplayName(context, item);
            }
            return DropdownMenuItem<String>(
              value: item,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  displayItem,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1A2342),
                  ),
                ),
              ),
            );
          }).toList(),
          onChanged: _isLoading ? null : onChanged,
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return AppLocalizations.of(context).text('profile.field_required');
            }
            return null;
          },
        ),
        const SizedBox(height: 4),
        Text(
          helper,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey[500],
            height: 1.4,
          ),
        ),
      ],
    );
  }

  String _getHealthConditionDisplayName(BuildContext context, String condition) {
    final t = AppLocalizations.of(context);
    switch (condition) {
      case 'Heart Disease':
        return t.text('profile.health_conditions_heart');
      case 'Diabetes':
        return t.text('profile.health_conditions_diabetes');
      case 'Respiratory Issues':
        return t.text('profile.health_conditions_respiratory');
      case 'High Blood Pressure':
        return t.text('profile.health_conditions_blood_pressure');
      case 'Others':
        return t.text('profile.health_conditions_others');
      case 'None':
        return t.text('profile.health_conditions_none');
      default:
        return condition;
    }
  }

  String _getHousingTypeDisplayName(BuildContext context, String housingType) {
    final t = AppLocalizations.of(context);
    switch (housingType) {
      case 'Concrete / Pucca House':
        return t.text('profile.housing_concrete');
      case 'Tin/Metal Sheet':
        return t.text('profile.housing_tin');
      case 'Asbestos Sheet':
        return t.text('profile.housing_asbestos');
      case 'Hut/Katcha House':
        return t.text('profile.housing_hut');
      case 'Tiled':
        return t.text('profile.housing_tiled');
      case 'Other':
        return t.text('profile.housing_other');
      default:
        return housingType;
    }
  }

  String _getOccupationDisplayName(BuildContext context, String occupation) {
    final t = AppLocalizations.of(context);
    switch (occupation) {
      case 'Senior Citizen':
        return t.text('profile.occupation_senior_citizen');
      case 'Pregnant Woman':
        return t.text('profile.occupation_pregnant_woman');
      case 'Delivery':
        return t.text('profile.occupation_delivery');
      case 'Construction Worker':
        return t.text('profile.occupation_construction');
      case 'Outdoor Worker':
        return t.text('profile.occupation_outdoor');
      case 'Indoor/Office':
        return t.text('profile.occupation_indoor');
      case 'Student':
        return t.text('profile.occupation_student');
      case 'Child (<18)':
        return t.text('profile.occupation_child');
      case 'Other':
        return t.text('profile.occupation_other');
      default:
        return occupation;
    }
  }
}

/// Custom input formatter to limit age input to maximum 100
class _AgeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Allow empty input
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Only allow digits
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Parse the number
    final age = int.tryParse(digitsOnly);
    if (age == null) {
      return oldValue; // Reject invalid input
    }

    // Limit to maximum 100
    if (age > 100) {
      return TextEditingValue(
        text: '100',
        selection: TextSelection.collapsed(offset: 3),
      );
    }

    // Allow valid input
    return TextEditingValue(
      text: digitsOnly,
      selection: TextSelection.collapsed(offset: digitsOnly.length),
    );
  }
}
