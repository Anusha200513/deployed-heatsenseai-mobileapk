import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../config/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/ai_service.dart';
import '../services/result.dart';
import '../utils/utils.dart';
import '../widgets/app_drawer.dart';
import '../localization/app_localizations.dart';
import 'main_dashboard_screen.dart';
import 'safety_screen.dart';
import 'setting.dart';

/// Advisory data passed from dashboard - mirrors React navigation state
class AdvisoryData {
  final RiskResult? riskResult;
  final String? housingType;
  final List<String>? healthConditions;

  const AdvisoryData({
    this.riskResult,
    this.housingType,
    this.healthConditions,
  });
}

class AdvisoryScreen extends StatefulWidget {
  /// Optional advisory data passed from dashboard (React-style state passing)
  final AdvisoryData? advisoryData;

  const AdvisoryScreen({
    super.key,
    this.advisoryData,
  });

  @override
  State<AdvisoryScreen> createState() => _AdvisoryScreenState();
}

class _AdvisoryScreenState extends State<AdvisoryScreen> {
  int _selectedIndex = 1;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Get risk data from passed state or Provider (React-style state management)
  RiskResult? get _riskResult {
    // First try passed data (like React navigation state)
    if (widget.advisoryData?.riskResult != null) {
      return widget.advisoryData!.riskResult;
    }
    // Fallback to Provider
    return null;
  }

  String? get _housingType {
    if (widget.advisoryData?.housingType != null) {
      return widget.advisoryData!.housingType;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Get data from Provider if not passed directly
    final weatherProvider = context.watch<WeatherProvider>();
    final authProvider = context.watch<AuthProvider>();
    
    final riskResult = _riskResult ?? weatherProvider.riskResult;
    final riskLevel = riskResult?.level ?? RiskLevel.medium;
    final housingType = _housingType ?? authProvider.profile?.housingType;
    final healthConditions = widget.advisoryData?.healthConditions ?? 
        authProvider.profile?.healthConditions ?? [];
    final profile = authProvider.profile;
    final weather = weatherProvider.current;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: context.primaryBackground,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            // Header with Logo and Hamburger Menu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left: Logo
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
                            decoration: BoxDecoration(
                              color: context.accentOrange,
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
                  IconButton(
                    icon: Icon(
                      Icons.menu,
                      color: context.primaryText,
                      size: 24,
                    ),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Page Title Section
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).text('advisory.health_advisories'),
                              style: GoogleFonts.manrope(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: context.primaryText,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: riskLevel.backgroundColor,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              AppLocalizations.of(context).text('advisory.risk', params: {'level': riskLevel.displayName.toUpperCase()}),
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: riskLevel.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Dynamic Advisory Cards with FutureBuilder
                      if (profile != null && weather != null && riskResult != null)
                        FutureBuilder<Result<HeatAdvisory>>(
                          future: AIService.getFullAdvisoryReport(
                            profile: profile,
                            weather: weather,
                            riskScore: riskResult,
                            language:
                                context.read<AuthProvider>().settings?.language ??
                                    'en',
                            forceRefresh: false,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              // Shimmer loading state
                              return _buildShimmerLoading();
                            }

                            if (snapshot.hasError) {
                              return _buildErrorState();
                            }

                            final result = snapshot.data;
                            if (result == null) {
                              return _buildErrorState();
                            }

                            return result.when(
                              success: (advisory) => _buildAdvisoryCards(advisory),
                              failure: (_) => _buildErrorState(),
                            );
                          },
                        )
                      else
                        _buildErrorState(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SettingScreen()),
              );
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
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Column(
      children: List.generate(4, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index < 3 ? 16 : 0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: double.infinity,
              height: 180,
            decoration: BoxDecoration(
              color: context.cardBackground,
              borderRadius: BorderRadius.circular(24),
            ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: context.accentOrange,
          ),
          const SizedBox(height: 16),
          Text(
            'Unable to load advisories',
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please check your connection and try again',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: context.secondaryText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisoryCards(HeatAdvisory advisory) {
    return Column(
      children: [
        // Hydration Card
        _buildAdvisoryCard(
          iconColor: Colors.blue,
          icon: Icons.water_drop,
          title: AppLocalizations.of(context)
              .text('advisory.hydration_title'),
          items: [
            _buildListItem(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              text: advisory.hydration.message,
            ),
            _buildListItem(
              icon: Icons.schedule,
              iconColor: Colors.blue,
              text: 'Drink ${advisory.hydration.amount} ${advisory.hydration.frequency}',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Activity Management Card
        if (advisory.activityManagement.isNotEmpty)
          _buildAdvisoryCard(
            iconColor: Colors.orange,
            icon: Icons.show_chart,
            title: AppLocalizations.of(context)
                .text('advisory.activity_title'),
            items: advisory.activityManagement.take(4).map((tip) => _buildListItem(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              text: tip,
            )).toList(),
          ),
        if (advisory.activityManagement.isNotEmpty)
          const SizedBox(height: 16),

        // Clothing Card
        if (advisory.clothing.isNotEmpty)
          _buildAdvisoryCard(
            iconColor: Colors.green,
            icon: Icons.checkroom,
            title: AppLocalizations.of(context)
                .text('advisory.clothing_title'),
            items: advisory.clothing.map((tip) => _buildListItem(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              text: tip,
            )).toList(),
          ),
        if (advisory.clothing.isNotEmpty)
          const SizedBox(height: 16),

        // Home Cooling Card
        if (advisory.housingTips.isNotEmpty)
          _buildAdvisoryCard(
            iconColor: Colors.purple,
            icon: Icons.home,
            title: AppLocalizations.of(context)
                .text('advisory.cooling_title'),
            items: advisory.housingTips.take(4).map((tip) => _buildListItem(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              text: tip,
            )).toList(),
          ),
        if (advisory.housingTips.isNotEmpty)
          const SizedBox(height: 16),

        // Warning Signs Card
        if (advisory.warningSigns.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.isDarkMode 
                  ? const Color(0xFF4A1F1F) 
                  : const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE0E0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning,
                        color: Color(0xFFE63946),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Warning Signs',
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE63946),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // List Items with Red X icons
                ...advisory.warningSigns.take(4).map((sign) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.close,
                        color: Color(0xFFE63946),
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          sign,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            color: const Color(0xFFE63946),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 24),
                // Bottom Button
                Center(
                  child: GestureDetector(
                    onTap: () {
                      // Navigate to home screen and scroll to emergency contacts
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainDashboardScreen(
                            scrollToEmergencyContacts: true,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: context.isDarkMode 
                            ? const Color(0xFF2A1A1A) 
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE63946),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        'Seek medical help immediately',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFE63946),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.05, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }

  Widget _buildAdvisoryCard({
    required Color iconColor,
    required IconData icon,
    required String title,
    required List<Widget> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.primaryText,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // List Items
          ...items,
        ],
      ),
    );
  }

  Widget _buildListItem({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: context.secondaryText,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
