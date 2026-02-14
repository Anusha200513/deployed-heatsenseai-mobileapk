import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';
import '../utils/utils.dart';
import 'main_dashboard_screen.dart';
import 'advisory_screen.dart';
import 'safety_screen.dart';
import 'setting.dart';
import 'display_screen_1.dart';
import '../widgets/common_widgets.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  int _selectedIndex = 3;
  bool _isCelsius = true;
  String _selectedLanguage = 'GB English';
  bool _isDarkMode = false;
  bool _isLoading = false;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  void _loadCurrentSettings() {
    final authProvider = context.read<AuthProvider>();
    final settings = authProvider.settings;

    if (settings != null) {
      setState(() {
        _isCelsius = settings.tempUnit == 'celsius';
        _selectedLanguage = _mapLanguageCode(settings.language);
        _isDarkMode = settings.darkMode;
      });
    }
  }

  String _mapLanguageCode(String code) {
    switch (code) {
      case 'hi':
        return 'IN हिंदी';
      case 'mr':
        return 'IN मराठी';
      case 'ta':
        return 'IN தமிழ்';
      default:
        return 'GB English';
    }
  }

  String _getLanguageCode(String display) {
    switch (display) {
      case 'IN हिंदी':
        return 'hi';
      case 'IN मराठी':
        return 'mr';
      case 'IN தமிழ்':
        return 'ta';
      default:
        return 'en';
    }
  }

  Future<void> _saveSettings() async {
    if (!_hasUnsavedChanges) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();

      final result = await authProvider.updateSettings({
        // temp_unit removed from schema - not saving to database
        // 'temp_unit': _isCelsius ? 'celsius' : 'fahrenheit',
        'language': _getLanguageCode(_selectedLanguage),
        'dark_mode': _isDarkMode,
      });

      if (!mounted) return;
      setState(() => _isLoading = false);

      result.when(
        success: (_) {
          setState(() => _hasUnsavedChanges = false);
          showSuccessSnackBar(context, 'Preferences saved!');
        },
        failure: (error) {
          showErrorSnackBar(context, error.message);
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        showErrorSnackBar(context, 'Failed to save preferences: $e');
      }
    }
  }

  void _onSettingChanged() {
    setState(() => _hasUnsavedChanges = true);
    // Auto-save after a delay
    Future.delayed(const Duration(seconds: 2), () {
      if (_hasUnsavedChanges && mounted) {
        _saveSettings();
      }
    });
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Sign Out',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5F26),
            ),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    showLoadingOverlay(context, message: 'Signing out...');

    try {
      await context.read<AuthProvider>().signOut();
      context.read<WeatherProvider>().reset();

      if (!mounted) return;
      hideLoadingOverlay(context);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const DisplayScreen1(initialIndex: 0), // Sign In form
        ),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        hideLoadingOverlay(context);
        showErrorSnackBar(context, 'Failed to sign out');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F5),
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            final profile = authProvider.profile;
            final currentCity = profile?.homeCity ?? 'Unknown';

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Custom App Bar Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back Button + Logo
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Icon(
                                Icons.arrow_back_ios,
                                color: Color(0xFF1A2342),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF5F26),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.wb_sunny,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'HeatSense AI',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFFF5F26),
                              ),
                            ),
                          ],
                        ),
                        // Save indicator
                        if (_hasUnsavedChanges)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF5F26).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_isLoading)
                                  const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFFFF5F26),
                                      ),
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.sync,
                                    color: Color(0xFFFF5F26),
                                    size: 14,
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  _isLoading ? 'Saving...' : 'Unsaved',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFFFF5F26),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // Header Section
                    Text(
                      'Preferences',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1A2342),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Customize your app experience',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: const Color(0xFF757575),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Main Settings Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Row 1: Temperature Unit
                          _buildTemperatureToggle(),
                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFFE0E0E0), height: 1),
                          const SizedBox(height: 20),

                          // Row 2: Dark Mode
                          _buildDarkModeToggle(),
                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFFE0E0E0), height: 1),
                          const SizedBox(height: 20),

                          // Row 3: Language
                          _buildLanguageSelector(),
                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFFE0E0E0), height: 1),
                          const SizedBox(height: 20),

                          // Row 4: Location
                          _buildLocationRow(currentCity),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Save Button
                    if (_hasUnsavedChanges)
                      Container(
                        width: double.infinity,
                        height: 56,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveSettings,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5F26),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  'Save Preferences',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),

                    // Logout Button
                    LogoutButton(onTap: _handleLogout),

                    // Delete Account
                    DeleteAccountButton(
                      onTap: () {
                        showWarningSnackBar(
                          context,
                          'Please go to Settings > Account to delete your account',
                        );
                      },
                    ),
                    const SizedBox(height: 32),

                    // Version Footer
                    Center(
                      child: Text(
                        'VERSION 2.4.0 • MADE WITH CARE',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF757575),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildTemperatureToggle() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.thermostat,
            color: Color(0xFF757575),
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            'Temperature Unit',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A2342),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _isCelsius = !_isCelsius;
            });
            _onSettingChanged();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _isCelsius
                        ? const Color(0xFFFF5F26)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '°C',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _isCelsius ? Colors.white : const Color(0xFF757575),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: !_isCelsius
                        ? const Color(0xFFFF5F26)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '°F',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color:
                          !_isCelsius ? Colors.white : const Color(0xFF757575),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDarkModeToggle() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.dark_mode_outlined,
            color: Color(0xFF757575),
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dark Mode',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A2342),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Enable dark theme',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF757575),
                ),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: _isDarkMode,
          onChanged: (val) {
            setState(() {
              _isDarkMode = val;
            });
            _onSettingChanged();
          },
          activeColor: const Color(0xFFFF5F26),
        ),
      ],
    );
  }

  Widget _buildLanguageSelector() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.language,
            color: Color(0xFF757575),
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Language',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A2342),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'English (Default)',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF757575),
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            setState(() {
              _selectedLanguage = value;
            });
            _onSettingChanged();
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _selectedLanguage,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1A2342),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF757575),
                size: 20,
              ),
            ],
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'GB English',
              child: Text('GB English'),
            ),
            const PopupMenuItem(
              value: 'IN हिंदी',
              child: Text('IN हिंदी'),
            ),
            const PopupMenuItem(
              value: 'IN मराठी',
              child: Text('IN मराठी'),
            ),
            const PopupMenuItem(
              value: 'IN தமிழ்',
              child: Text('IN தமிழ்'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationRow(String currentCity) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.location_on_outlined,
            color: Color(0xFF757575),
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A2342),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                currentCity,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF757575),
                ),
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: () {
            showWarningSnackBar(
              context,
              'Location change will be available in the next update',
            );
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFE0E0E0)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
          ),
          child: Text(
            'Change',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1A2342),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainDashboardScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdvisoryScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SafetyScreen()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SettingScreen()),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: const Color(0xFFFF5F26),
        unselectedItemColor: const Color(0xFF757575),
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 12,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Advisory',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shield_outlined),
            label: 'Safety',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
