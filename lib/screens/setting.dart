import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../providers/providers.dart';
import '../utils/utils.dart';
import '../widgets/app_drawer.dart';
import '../widgets/common_widgets.dart';
import '../localization/app_localizations.dart';
import 'advisory_screen.dart';
import 'complete_profile_screen.dart';
import 'display_screen_1.dart';
import 'help.dart';
import 'main_dashboard_screen.dart';
import 'safety_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  int _selectedIndex = 3;
  bool _isLoading = false;
  bool _darkModeEnabled = false;
  String _selectedLanguageCode = 'en';
  bool _initializedFromSettings = false;

  /// Get language display name with country prefix in native script
  /// Matches web app format: "GB English", "IN हिंदी", "IN தமிழ்", "IN मराठी"
  String _getLanguageDisplayName(String code) {
    switch (code) {
      case 'en':
        return 'GB English';
      case 'hi':
        return 'IN हिंदी';
      case 'ta':
        return 'IN தமிழ்';
      case 'mr':
        return 'IN मराठी';
      default:
        return 'GB English';
    }
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => AlertDialog(
        backgroundColor: context.cardBackground,
        surfaceTintColor: context.cardBackground,
        title: Text(
          'Sign Out',
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.bold,
            color: context.primaryText,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.manrope(
            color: context.secondaryText,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.manrope(
                color: context.secondaryText,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.accentOrange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Sign Out',
              style: GoogleFonts.manrope(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    setState(() => _isLoading = true);
    showLoadingOverlay(context, message: 'Signing out...');

    try {
      final authProvider = context.read<AuthProvider>();
      await authProvider.signOut();

      // Also reset weather provider
      if (mounted) {
        context.read<WeatherProvider>().reset();
      }

      if (!mounted) return;
      hideLoadingOverlay(context);

      // Navigate to unified auth screen (Sign In form) and clear navigation stack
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
        setState(() => _isLoading = false);
        showErrorSnackBar(context, 'Failed to sign out: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.primaryBackground,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Consumer2<AuthProvider, LocaleProvider>(
          builder: (context, authProvider, localeProvider, child) {
            final profile = authProvider.profile;
            final settings = authProvider.settings;

            // One-time hydrate local state from user settings
            if (!_initializedFromSettings && settings != null) {
              _darkModeEnabled = settings.darkMode;
              _selectedLanguageCode = settings.language;
              _initializedFromSettings = true;
            }

            final userName = getFirstName(profile?.fullName);

            return Column(
              children: [
                // Premium App Bar with logo and hamburger menu
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left: Logo and Title
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            width: 40,
                            height: 40,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Constants.accentOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.wb_sunny,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'HeatSense AI',
                            style: GoogleFonts.manrope(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: context.primaryText,
                            ),
                          ),
                        ],
                      ),
                      // Right: Hamburger Menu
                      Builder(
                        builder: (context) => IconButton(
                          icon: Icon(
                            Icons.menu,
                            color: context.primaryText,
                            size: 24,
                          ),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),

                          // Header Section
                          Text(
                            AppLocalizations.of(context)
                                .text('settings.title'),
                            style: GoogleFonts.manrope(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: context.primaryText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppLocalizations.of(context).text(
                              'settings.subtitle',
                              params: {'name': userName},
                            ),
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              color: context.secondaryText,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Account Card
                          _buildSettingsCard(
                            context: context,
                            title: AppLocalizations.of(context)
                                .text('settings.account_header'),
                            description: AppLocalizations.of(context)
                                .text('settings.account_description'),
                            delayMs: 0,
                            child: Column(
                              children: [
                                _buildSettingsRow(
                                  context: context,
                                  icon: Icons.person_outline_rounded,
                                  title: AppLocalizations.of(context)
                                      .text('settings.profile_title'),
                                  subtitle: AppLocalizations.of(context)
                                      .text('settings.profile_subtitle'),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const CompleteProfileScreen(
                                          isEditMode: true,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Preferences Card
                          _buildSettingsCard(
                            context: context,
                            title: AppLocalizations.of(context)
                                .text('settings.preferences_header'),
                            description: AppLocalizations.of(context)
                                .text('settings.preferences_description'),
                            delayMs: 200,
                            child: Column(
                              children: [
                                _buildSettingsRow(
                                  context: context,
                                  icon: Icons.language_rounded,
                                  title: AppLocalizations.of(context)
                                      .text('settings.language_title'),
                                  subtitle: AppLocalizations.of(context)
                                      .text('settings.language_subtitle'),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.cardBackground,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: context.isDarkMode 
                                            ? Colors.grey.shade700 
                                            : const Color(0xFFCBD5F5),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: context.isDarkMode ? 0.2 : 0.03,
                                          ),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _selectedLanguageCode,
                                        isDense: true,
                                        dropdownColor: context.cardBackground,
                                        icon: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 18,
                                          color: context.primaryText,
                                        ),
                                        style: GoogleFonts.manrope(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: context.primaryText,
                                        ),
                                        selectedItemBuilder: (BuildContext context) {
                                          return ['en', 'hi', 'ta', 'mr'].map((code) {
                                            return Text(
                                              _getLanguageDisplayName(code),
                                              style: GoogleFonts.manrope(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: context.primaryText,
                                              ),
                                            );
                                          }).toList();
                                        },
                                        items: [
                                          DropdownMenuItem(
                                            value: 'en',
                                            child: Text(_getLanguageDisplayName('en')),
                                          ),
                                          DropdownMenuItem(
                                            value: 'hi',
                                            child: Text(_getLanguageDisplayName('hi')),
                                          ),
                                          DropdownMenuItem(
                                            value: 'ta',
                                            child: Text(_getLanguageDisplayName('ta')),
                                          ),
                                          DropdownMenuItem(
                                            value: 'mr',
                                            child: Text(_getLanguageDisplayName('mr')),
                                          ),
                                        ],
                                        onChanged: (value) async {
                                          if (value == null) return;

                                          final previousCode =
                                              _selectedLanguageCode;

                                          // Optimistically update dropdown
                                          setState(() {
                                            _selectedLanguageCode = value;
                                          });

                                          // Persist to Supabase FIRST
                                          final result =
                                              await authProvider.updateSettings(
                                            {'language': value},
                                          );

                                          if (!mounted) return;
                                          result.when(
                                            success: (_) {
                                              // DB succeeded → now switch UI locale
                                              context
                                                  .read<LocaleProvider>()
                                                  .setLanguageCode(value);
                                              final langKey = value == 'en' ? 'english' : value == 'hi' ? 'hindi' : value == 'ta' ? 'tamil' : 'marathi';
                                              showSuccessSnackBar(
                                                context,
                                                AppLocalizations.of(context).text(
                                                  'settings.language_set',
                                                  params: {'lang': AppLocalizations.of(context).text('language.$langKey')},
                                                ),
                                              );
                                            },
                                            failure: (error) {
                                              // DB failed → revert dropdown
                                              setState(() {
                                                _selectedLanguageCode =
                                                    previousCode;
                                              });
                                              showErrorSnackBar(
                                                context,
                                                error.message,
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  onTap: () {},
                                ),
                                Divider(height: 1, color: context.isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200),
                                _buildSwitchRow(
                                  context: context,
                                  icon: Icons.dark_mode_outlined,
                                  title: AppLocalizations.of(context)
                                      .text('settings.dark_mode_title'),
                                  subtitle: AppLocalizations.of(context)
                                      .text('settings.dark_mode_subtitle'),
                                  value: _darkModeEnabled,
                                onChanged: (value) async {
                                  setState(() => _darkModeEnabled = value);

                                  final result =
                                      await authProvider.updateSettings(
                                    {'dark_mode': value},
                                  );

                                  if (!mounted) return;
                                  result.when(
                                    success: (_) {},
                                    failure: (error) {
                                      showErrorSnackBar(
                                        context,
                                        error.message,
                                      );
                                    },
                                  );
                                },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Support Card
                          _buildSettingsCard(
                            context: context,
                            title: AppLocalizations.of(context)
                                .text('settings.support_header'),
                            description: AppLocalizations.of(context)
                                .text('settings.support_description'),
                            delayMs: 300,
                            child: Column(
                              children: [
                                _buildSettingsRow(
                                  context: context,
                                  icon: Icons.shield_outlined,
                                  title: AppLocalizations.of(context)
                                      .text('settings.safety_guide_title'),
                                  subtitle: AppLocalizations.of(context)
                                      .text('settings.safety_guide_subtitle'),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const SafetyScreen(),
                                      ),
                                    );
                                  },
                                ),
                                Divider(height: 1, color: context.isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200),
                                _buildSettingsRow(
                                  context: context,
                                  icon: Icons.local_phone_rounded,
                                  title: AppLocalizations.of(context)
                                      .text('settings.emergency_contacts_title'),
                                  subtitle: AppLocalizations.of(context)
                                      .text('settings.emergency_contacts_subtitle'),
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const MainDashboardScreen(
                                          scrollToEmergencyContacts: true,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Divider(height: 1, color: context.isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200),
                                _buildSettingsRow(
                                  context: context,
                                  icon: Icons.help_outline_rounded,
                                  title: AppLocalizations.of(context)
                                      .text('settings.help_center'),
                                  subtitle: AppLocalizations.of(context)
                                      .text('settings.help_center_subtitle'),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const HelpScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Logout
                          LogoutButton(
                            onTap: _isLoading ? () {} : _handleLogout,
                          ),
                          const SizedBox(height: 24),

                          // Version Footer
                          Center(
                            child: Text(
                              AppLocalizations.of(context)
                                  .text('settings.version_footer'),
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: context.secondaryText,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // =====================
  // Settings Cards & Rows
  // =====================

  Widget _buildSettingsCard({
    required BuildContext context,
    required String title,
    required String description,
    required Widget child,
    required int delayMs,
  }) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );

    return card
        .animate()
        .fadeIn(
          duration: 350.ms,
          delay: delayMs.ms,
        )
        .slideY(
          begin: 0.15,
          end: 0,
          duration: 350.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildSettingsRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.isDarkMode 
                      ? context.surfaceColor 
                      : context.primaryBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: context.accentOrange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.primaryText,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: context.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: context.secondaryText,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.isDarkMode 
                      ? context.surfaceColor 
                      : context.primaryBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: context.accentOrange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.primaryText,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: context.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.white,
                activeTrackColor: context.accentOrange,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor:
                    context.secondaryText.withValues(alpha: 0.2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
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
            // Already on Settings
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: context.cardBackground,
        elevation: 0,
        selectedItemColor: context.accentOrange,
        unselectedItemColor: context.secondaryText,
        selectedLabelStyle: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.manrope(
          fontSize: 12,
        ),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: AppLocalizations.of(context).text('nav.home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.lightbulb_outline),
            label: AppLocalizations.of(context).text('nav.advisory'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shield_outlined),
            label: AppLocalizations.of(context).text('nav.safety'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: AppLocalizations.of(context).text('nav.settings'),
          ),
        ],
      ),
    );
  }
}
