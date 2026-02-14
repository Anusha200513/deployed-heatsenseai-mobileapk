import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../config/constants.dart';
import '../widgets/app_drawer.dart';
import '../localization/app_localizations.dart';
import 'advisory_screen.dart';
import 'safety_screen.dart';
import 'setting.dart';

class MainDashboardScreen extends StatefulWidget {
  final bool scrollToEmergencyContacts;

  const MainDashboardScreen({
    super.key,
    this.scrollToEmergencyContacts = false,
  });

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isRefreshing = false;
  
  // Animation controller for temperature counter
  late AnimationController _tempCounterController;
  
  // For animated temperature counter
  int _displayedTemp = 0;
  int _targetTemp = 0;
  
  // Track last profile to detect changes
  String? _lastProfileHash;
  
  // Scroll controller for scrolling to emergency contacts
  final ScrollController _scrollController = ScrollController();
  
  // Global key for emergency contacts section
  final GlobalKey _emergencyContactsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    
    // Initialize temperature counter animation
    _tempCounterController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _tempCounterController.addListener(() {
      setState(() {
        _displayedTemp = (_targetTemp * _tempCounterController.value).round();
      });
    });
    
    // Fetch weather data if not already loaded
    // Use a small delay to ensure the widget tree is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Small delay to ensure UI is ready
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        await _loadInitialData();
      }
      
      // Scroll to emergency contacts if requested
      if (widget.scrollToEmergencyContacts && mounted) {
        _scrollToEmergencyContacts();
      }
    });
  }
  
  void _scrollToEmergencyContacts() {
    // Wait for the widget tree to be built, then scroll
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _emergencyContactsKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }
  
  @override
  void dispose() {
    _tempCounterController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  void _animateTemperature(int newTemp) {
    if (newTemp != _targetTemp && newTemp > 0) {
      _targetTemp = newTemp;
      _tempCounterController.forward(from: 0);
    }
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    
    final weatherProvider = context.read<WeatherProvider>();
    final authProvider = context.read<AuthProvider>();

    // Always fetch on first load (when city is empty) or if data needs refresh
    final isFirstTime = weatherProvider.currentCity.isEmpty;
    final shouldFetch = isFirstTime || !weatherProvider.hasData || weatherProvider.needsRefresh;
    
    if (shouldFetch) {
      try {
        // fetchWeatherAndCalculateRisk will automatically determine city using priority:
        // 1. GPS location (if permission granted) - forceGPS=true on first login
        // 2. Profile homeCity
        // 3. Default city (only if GPS and profile both unavailable)
        await weatherProvider.fetchWeatherAndCalculateRisk(
          profile: authProvider.profile,
          forceGPS: isFirstTime, // Force GPS fetch on first login
        );
        
        // Ensure UI updates after fetch completes
        if (mounted) {
          setState(() {}); // Trigger rebuild to show updated city
        }
      } catch (e) {
        debugPrint('❌ MainDashboardScreen: Error loading initial data: $e');
        // Don't show error to user - let them refresh manually if needed
      }
    }
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    showLoadingOverlay(context, message: 'Refreshing weather...');

    try {
      final weatherProvider = context.read<WeatherProvider>();
      final authProvider = context.read<AuthProvider>();

      await weatherProvider.refresh(profile: authProvider.profile);

      if (!mounted) return;
      hideLoadingOverlay(context);

      if (weatherProvider.hasError) {
        showErrorSnackBar(context, weatherProvider.errorMessage ?? 'Failed to refresh');
      } else {
        showSuccessSnackBar(context, 'Weather data updated!');
      }
    } catch (e) {
      if (mounted) {
        hideLoadingOverlay(context);
        showErrorSnackBar(context, 'Failed to refresh: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.primaryBackground,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Consumer2<AuthProvider, WeatherProvider>(
          builder: (context, authProvider, weatherProvider, child) {
            final profile = authProvider.profile;
            final current = weatherProvider.current;
            final riskResult = weatherProvider.riskResult;
            
            // Recalculate risk when profile changes (e.g., after editing)
            if (profile != null && current != null) {
              final profileHash = '${profile.housingType}_${profile.age}_${profile.healthConditions.join(',')}';
              if (_lastProfileHash != profileHash) {
                _lastProfileHash = profileHash;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  weatherProvider.calculateRisk(profile);
                });
              }
            }

            // Get user's full name for greeting
            final userName = profile?.fullName ?? 'User';

            // Get current date formatted
            final now = DateTime.now();
            final dayOfWeek = DateFormat('EEEE').format(now).toUpperCase();
            final dateFormatted = DateFormat('d MMM yyyy').format(now).toUpperCase();

            // Get weather data with fallbacks
            final temp = current?.temp ?? 0;
            final feelsLike = current?.feelsLike ?? temp;
            final humidity = current?.humidity ?? 0;
            final windSpeed = current?.windSpeed ?? 0;
            final condition = current?.condition ?? 'Loading...';

            // City display logic:
            // Show "Detecting..." only if city is empty (GPS fetch in progress)
            // Once city is determined, show it even if weather is still loading
            final cityName = weatherProvider.currentCity.isEmpty
                ? AppLocalizations.of(context)
                    .text('dashboard.detecting_location')
                    .toUpperCase()
                : weatherProvider.currentCity.toUpperCase();
            
            // Trigger temperature animation when data loads
            if (temp > 0 && _targetTemp != temp) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _animateTemperature(temp);
              });
            }

            // Get time-based theme for weather card
            final timeTheme = getTimeBasedTheme();
            final gradientColors = timeTheme.gradientColors;
            final textColor = timeTheme.textColor;

            return Column(
          children: [
                // Premium App Bar with logo and hamburger menu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                      )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .scale(
                            begin: const Offset(0.8, 0.8),
                            end: const Offset(1, 1),
                            duration: 400.ms,
                            curve: Curves.easeOut,
                          ),
                      const SizedBox(width: 12),
                      Text(
                        'HeatSense AI',
                        style: GoogleFonts.manrope(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: context.primaryText,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 100.ms)
                          .slideX(begin: -0.1, end: 0, duration: 400.ms, delay: 100.ms),
                    ],
                  ),
                  // Right: Hamburger Menu
                  IconButton(
                    icon: Icon(
                      Icons.menu,
                      color: context.primaryText,
                      size: 24,
                    ),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 200.ms)
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1, 1),
                        duration: 400.ms,
                        delay: 200.ms,
                        curve: Curves.easeOut,
                      ),
                ],
              ),
            ),

                // Premium Greeting Section with staggered animation
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Greeting with animated wave emoji
                      Row(
                        children: [
                          Text(
                            AppLocalizations.of(context).text(
                              'dashboard.greeting',
                              params: {'name': userName},
                            ),
                            style: GoogleFonts.manrope(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: context.primaryText,
                              height: 1.2,
                            ),
                          ),
                          const Text('👋', style: TextStyle(fontSize: 26))
                              .animate(onPlay: (c) => c.repeat())
                              .rotate(
                                begin: -0.05,
                                end: 0.05,
                                duration: 300.ms,
                                curve: Curves.easeInOut,
                              )
                              .then()
                              .rotate(
                                begin: 0.05,
                                end: -0.05,
                                duration: 300.ms,
                                curve: Curves.easeInOut,
                              )
                              .then(delay: 2000.ms),
                        ],
                      )
                          .animate()
                          .fadeIn(duration: 500.ms)
                          .slideX(begin: -0.05, end: 0, duration: 500.ms),
                  const SizedBox(height: 8),
                      // Location and date row
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: context.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                    children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: context.accentOrange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: context.accentOrange,
                              ),
                      ),
                            const SizedBox(width: 8),
                      Text(
                              cityName,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                                color: context.primaryText,
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: context.secondaryText.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Text(
                              '$dayOfWeek, $dateFormatted',
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                          color: context.secondaryText,
                                letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 100.ms)
                          .slideX(begin: -0.05, end: 0, duration: 500.ms),
                ],
              ),
            ),

            // Scrollable Body Content
            Expanded(
                  child: weatherProvider.isLoading && !weatherProvider.hasData
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFFF5F26),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(AppLocalizations.of(context).text('dashboard.loading_weather')),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                controller: _scrollController,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                                // Modern Weather Card with Time-Based Theming
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(28),
                                    boxShadow: [
                                      // Subtle outer shadow
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 20,
                                        spreadRadius: 0,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(28),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                      child: Container(
                                        padding: const EdgeInsets.all(24),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: gradientColors,
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(28),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.3),
                                            width: 1.5,
                                          ),
                                          // Inner glow effect
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.white.withValues(alpha: 0.1),
                                              blurRadius: 20,
                                              spreadRadius: -10,
                                              offset: const Offset(0, -5),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          children: [
                                            // Main Content Row
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                // Left Column - Temperature and Feels Like
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      // Weather condition chip
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 6,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: textColor.withValues(alpha: 0.15),
                                                          borderRadius: BorderRadius.circular(20),
                                                        ),
                                                        child: Text(
                                                          condition,
                                                          style: GoogleFonts.manrope(
                                                            fontSize: 13,
                                                            color: textColor,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(height: 16),
                                                      // Animated Temperature Display with count-up
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            '$_displayedTemp',
                                                            style: GoogleFonts.manrope(
                                                              fontSize: 80,
                                                              fontWeight: FontWeight.w800,
                                                              color: textColor,
                                                              height: 0.9,
                                                              letterSpacing: -2,
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding: const EdgeInsets.only(top: 12),
                                                            child: Text(
                                                              '°C',
                                                              style: GoogleFonts.manrope(
                                                                fontSize: 28,
                                                                fontWeight: FontWeight.w700,
                                                                color: textColor.withValues(alpha: 0.9),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      // Feels Like
                                                      Text(
                                                        '${AppLocalizations.of(context).text('dashboard.feels_like')} $feelsLike°C',
                                                        style: GoogleFonts.manrope(
                                                          fontSize: 16,
                                                          color: textColor.withValues(alpha: 0.85),
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                // Right Side - Weather Icon with breathing animation
                                                Container(
                                                  width: 100,
                                                  height: 100,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        textColor.withValues(alpha: 0.2),
                                                        textColor.withValues(alpha: 0.1),
                                                      ],
                                                      begin: Alignment.topLeft,
                                                      end: Alignment.bottomRight,
                                                    ),
                                                    borderRadius: BorderRadius.circular(24),
                                                    border: Border.all(
                                                      color: textColor.withValues(alpha: 0.3),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    _getWeatherIcon(current?.icon),
                                                    color: textColor,
                                                    size: 56,
                                                  ),
                                                )
                                                    .animate(
                                                      onPlay: (controller) => controller.repeat(reverse: true),
                                                    )
                                                    .scale(
                                                      begin: const Offset(1.0, 1.0),
                                                      end: const Offset(1.05, 1.05),
                                                      duration: 2000.ms,
                                                      curve: Curves.easeInOut,
                                                    )
                                                    .moveY(
                                                      begin: 0,
                                                      end: -4,
                                                      duration: 2000.ms,
                                                      curve: Curves.easeInOut,
                                                    ),
                                              ],
                                            ),
                                            const SizedBox(height: 24),
                                            // Bottom Details Row - Humidity and Wind Speed
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: _buildWeatherDetailChip(
                                                    icon: Icons.water_drop_outlined,
                                                    label: AppLocalizations.of(
                                                            context)
                                                        .text(
                                                            'dashboard.humidity'),
                                                    value: '$humidity%',
                                                    textColor: textColor,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: _buildWeatherDetailChip(
                                                    icon: Icons.air,
                                                    label: AppLocalizations.of(
                                                            context)
                                                        .text('dashboard.wind'),
                                                    value: '${windSpeed.toStringAsFixed(1)} m/s',
                                                    textColor: textColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                    .animate()
                                    .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                                    .slideX(begin: -0.2, end: 0, duration: 600.ms, curve: Curves.easeOut),
                                const SizedBox(height: 24),

                                // Personalized Risk Score Card
                                RiskScoreCard(
                                  riskResult: riskResult,
                                )
                                    .animate()
                                    .fadeIn(duration: 500.ms, delay: 200.ms, curve: Curves.easeOut)
                                    .slideY(begin: 0.1, end: 0, duration: 500.ms, delay: 200.ms, curve: Curves.easeOut),
                                const SizedBox(height: 24),

                                // AI Hydration Advisory Card
                                HydrationCard(
                                  profile: profile,
                                  weather: current,
                                  riskResult: riskResult,
                                )
                                    .animate()
                                    .fadeIn(duration: 500.ms, delay: 400.ms, curve: Curves.easeOut)
                                    .slideX(begin: 0.2, end: 0, duration: 600.ms, delay: 400.ms, curve: Curves.easeOut),
                                const SizedBox(height: 24),

                                // Today's Advisories (Do's & Don'ts)
                                TodaysAdvisoriesCard(
                                  profile: profile,
                                  weather: current,
                                  riskResult: riskResult,
                                  cityName: cityName,
                                ),
                                const SizedBox(height: 24),

                                // Quick Tips Slider (image-based)
                                const QuickTipsSlider(),
                                const SizedBox(height: 24),

                                // 12-Hour Trend Graph with FL Chart
                                HourTrendGraph(
                                  forecastData: weatherProvider.graphData.take(8).toList(),
                                )
                                    .animate()
                                    .fadeIn(duration: 500.ms, delay: 100.ms)
                                    .slideX(begin: -0.05, end: 0, duration: 500.ms, curve: Curves.easeOut),
                                const SizedBox(height: 24),

                                // View Recommendations Button - React-style navigation with state
                                GestureDetector(
                                  onTap: () {
                                    // Navigate to AdvisoryScreen with state (like React navigation)
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) => AdvisoryScreen(
                                          advisoryData: AdvisoryData(
                                            riskResult: riskResult,
                                            housingType: profile?.housingType,
                                            healthConditions: profile?.healthConditions,
                                          ),
                                        ),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(1, 0),
                                              end: Offset.zero,
                                            ).animate(CurvedAnimation(
                                              parent: animation,
                                              curve: Curves.easeOutCubic,
                                            )),
                                            child: child,
                                          );
                                        },
                                        transitionDuration: const Duration(milliseconds: 300),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          const Color(0xFFF97316),
                                          const Color(0xFFFB923C),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFF97316).withValues(alpha: 0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.tips_and_updates_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          AppLocalizations.of(context).text(
                                              'dashboard.view_recommendations'),
                                          style: GoogleFonts.inter(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                                color: Colors.white,
                                          size: 18,
                                            ),
                                          ],
                                        ),
                                  ),
                                )
                                    .animate()
                                    .fadeIn(duration: 400.ms, delay: 300.ms)
                                    .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1), duration: 400.ms),
                                const SizedBox(height: 24),

                                // 5-Day Forecast Section with staggered animation
                                _build5DayForecast(context, weatherProvider)
                                    .animate()
                                    .fadeIn(duration: 500.ms, delay: 300.ms)
                                    .slideX(begin: 0.05, end: 0, duration: 500.ms, curve: Curves.easeOut),
                                const SizedBox(height: 24),

                                // Interactive Heat Map with flutter_map
                                InteractiveHeatMap(
                                  initialLat: weatherProvider.lat,
                                  initialLon: weatherProvider.lon,
                                )
                                    .animate()
                                    .fadeIn(duration: 500.ms, delay: 400.ms)
                                    .scale(begin: const Offset(0.98, 0.98), end: const Offset(1, 1), duration: 500.ms),
                                const SizedBox(height: 24),

                                // Emergency Contacts Section with staggered animation
                                Container(
                                  key: _emergencyContactsKey,
                                  child: const EmergencyContactsCard()
                                      .animate()
                                      .fadeIn(duration: 500.ms, delay: 500.ms)
                                      .slideY(begin: 0.05, end: 0, duration: 500.ms, curve: Curves.easeOut),
                                ),
                                const SizedBox(height: 40),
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

  IconData _getWeatherIcon(String? iconCode) {
    if (iconCode == null) return Icons.wb_sunny;
    if (iconCode.contains('01')) return Icons.wb_sunny;
    if (iconCode.contains('02')) return Icons.cloud_queue;
    if (iconCode.contains('03') || iconCode.contains('04')) return Icons.cloud;
    if (iconCode.contains('09') || iconCode.contains('10')) return Icons.grain;
    if (iconCode.contains('11')) return Icons.thunderstorm;
    if (iconCode.contains('13')) return Icons.ac_unit;
    if (iconCode.contains('50')) return Icons.blur_on;
    return Icons.wb_sunny;
  }
  
  /// Glassmorphic chip for weather details
  Widget _buildWeatherDetailChip({
    required IconData icon,
    required String label,
    required String value,
    required Color textColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                textColor.withValues(alpha: 0.15),
                textColor.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: textColor.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: textColor.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                  child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.25),
                Colors.white.withValues(alpha: 0.15),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                    label,
                                              style: GoogleFonts.poppins(
                                                fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.8),
                                                fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                                              ),
                                            ),
                                            Text(
                    value,
                                              style: GoogleFonts.poppins(
                      fontSize: 17,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
    );
  }

  Widget _build12HourTrend(BuildContext context, WeatherProvider weatherProvider) {
    final graphData = weatherProvider.graphData;

    return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '12-Hour Trend',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: context.primaryText,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: graphData.isEmpty
                  ? [
                                  _buildTrendBarColumn(context, '10 AM', 36, false),
                                  _buildTrendBarColumn(context, '12 PM', 38, false),
                                  _buildTrendBarColumn(context, '2 PM', 42, true),
                                  _buildTrendBarColumn(context, '4 PM', 40, false),
                                  _buildTrendBarColumn(context, '6 PM', 37, false),
                                  _buildTrendBarColumn(context, '8 PM', 34, false),
                    ]
                  : List.generate(
                      graphData.length > 6 ? 6 : graphData.length,
                      (index) {
                        final data = graphData[index];
                        final isActive = index == 0; // Current hour
                        return _buildTrendBarColumn(context, data.time, data.temp, isActive);
                      },
                    ),
                              ),
                            ),
                          ],
                        ),
    );
  }

  Widget _buildAdvisoryCard(dynamic riskResult) {
    String title = 'Throw Some Shade!';
    String message =
        'Using an umbrella in the sun creates instant personal shade and prevents heat exhaustion.';
    IconData icon = Icons.beach_access;
    Color bgColor = const Color(0xFFE6F0FF);
    Color textColor = const Color(0xFF1E3A8A);

    if (riskResult != null) {
      final level = riskResult.level;
      title = level.displayName;
      message = riskResult.description;
      bgColor = level.backgroundColor;
      textColor = level.primaryColor;
      icon = level.icon;
    }

    return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
        color: bgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Text(
            title,
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
              color: textColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
            child: Icon(
              icon,
                                size: 60,
              color: textColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
            message,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: const Color(0xFF475569),
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                                ),
                              ],
                            ),
    );
  }

  Widget _build5DayForecast(BuildContext context, WeatherProvider weatherProvider) {
    final forecast = weatherProvider.dailyForecast;
    final isLoading = weatherProvider.status == WeatherStatus.loading;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)
                  .text('dashboard.forecast_title'),
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.primaryText,
              ),
            ),
          ],
        ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 120,
                        child: isLoading && forecast.isEmpty
                            ? ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: 5,
                                itemBuilder: (context, index) {
                                  return Container(
                                    width: 80,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      color: context.cardBackground,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.04),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Shimmer.fromColors(
                                      baseColor: Colors.grey.shade200,
                                      highlightColor: Colors.grey.shade100,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(top: 10),
                                            width: 40,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          Container(
                                            margin: const EdgeInsets.only(bottom: 10),
                                            width: 30,
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: forecast.isEmpty ? 5 : (forecast.length > 5 ? 5 : forecast.length),
                                itemBuilder: (context, index) {
                                  if (forecast.isEmpty) {
                                    // Placeholder data
                                    final days = ['SUN', 'MON', 'TUE', 'WED', 'THU'];
                                    final highs = [43, 42, 38, 40, 39];
                                    final lows = [31, 30, 29, 30, 29];
                                    return _buildForecastCard(context, days[index], highs[index], lows[index], true);
                                  }

                                  final day = forecast[index];
                                  final dayName = day.day.toUpperCase();
                                  final tempMax = day.tempMax ?? day.temp;
                                  final tempMin = day.tempMin ?? day.temp;
                                  final isSunny = day.icon.contains('01');

                                  return _buildForecastCard(context, dayName, tempMax, tempMin, isSunny);
                                },
                              ),
        ),
      ],
    );
  }

  Widget _buildForecastCard(BuildContext context, String day, int tempMax, int tempMin, bool isSunny) {
                            return Container(
                              width: 80,
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.cardBackground,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
            day,
                                    style: GoogleFonts.manrope(
                                      fontSize: 12,
                                      color: context.secondaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Icon(
                                    isSunny ? Icons.wb_sunny : Icons.cloud,
            color: isSunny ? const Color(0xFFFF5F26) : Colors.orange,
                                    size: 32,
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        '$tempMax°',
                                        style: GoogleFonts.manrope(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: context.primaryText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'L $tempMin°',
                                        style: GoogleFonts.manrope(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: context.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
  }

  Widget _buildMapCard(BuildContext context) {
    return Container(
                        width: double.infinity,
                        height: 250,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Map Background
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                color: Colors.grey[200],
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.map,
                                        size: 48,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                      'Heat Map Preview',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Hotspots Chip
                            Positioned(
                              top: 16,
                              left: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Hotspots',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: context.primaryText,
                                  ),
                                ),
                              ),
                            ),
                            // Pulsing Red Indicator
                            Positioned(
                              left: MediaQuery.of(context).size.width * 0.4,
                              top: 100,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF5F26),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFF5F26).withValues(alpha: 0.5),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Bottom Gradient Overlay
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.7),
                                    ],
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(20),
                                    bottomRight: Radius.circular(20),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Affected Regions',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          '8 areas under extreme alert',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: Colors.white.withValues(alpha: 0.9),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFF5F26),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Fullscreen Icon
                            Positioned(
                              top: 16,
                              right: 16,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.fullscreen,
                                  size: 18,
                                  color: context.secondaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
    );
  }


  Widget _buildTrendBarColumn(BuildContext context, String time, int temperature, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isActive)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: context.accentOrange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$temperature°',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          )
        else
          Text(
            '$temperature°',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: context.primaryText,
            ),
          ),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 16,
              height: isActive ? 100 : 60,
              decoration: BoxDecoration(
                gradient: isActive
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFF9966), Color(0xFFFF5E62)],
                      )
                    : null,
                color: isActive ? null : const Color(0xFFFFDDC1),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          time,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: isActive ? context.accentOrange : context.secondaryText,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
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
            // Already on Home
            setState(() => _selectedIndex = 0);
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
    );
  }

}

