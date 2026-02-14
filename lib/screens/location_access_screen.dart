import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';
import '../utils/utils.dart';
import '../config/constants.dart';
import 'main_dashboard_screen.dart';

class LocationAccessScreen extends StatefulWidget {
  const LocationAccessScreen({super.key});

  @override
  State<LocationAccessScreen> createState() => _LocationAccessScreenState();
}

class _LocationAccessScreenState extends State<LocationAccessScreen> {
  bool _isLoading = false;
  String? _statusMessage;

  Future<void> _handleAllowLocation() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Checking permissions...';
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        showWarningSnackBar(
          context,
          'Location services are disabled. Please enable them in settings.',
        );
        return;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          showWarningSnackBar(
            context,
            'Location permission denied. Using default city.',
          );
          await _navigateToDashboard();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        showWarningSnackBar(
          context,
          'Location permission permanently denied. Please enable in app settings.',
        );
        await _navigateToDashboard();
        return;
      }

      // Get current position
      setState(() => _statusMessage = 'Getting your location...');

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('Location request timed out'),
      );

      if (!mounted) return;

      // Fetch weather for current location
      setState(() => _statusMessage = 'Loading weather data...');

      final weatherProvider = context.read<WeatherProvider>();
      final authProvider = context.read<AuthProvider>();

      // Force GPS fetch with explicit coordinates
      await weatherProvider.fetchWeatherAndCalculateRisk(
        profile: authProvider.profile,
        lat: position.latitude,
        lon: position.longitude,
        forceGPS: true, // Ensure GPS is used
      );

      await _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Location error: $e');
      showWarningSnackBar(
        context,
        'Could not get location. Using default city.',
      );
      await _navigateToDashboard();
    }
  }

  Future<void> _handleSkip() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Loading weather data...';
    });

    try {
      // Fetch weather - will try GPS first, then profile city, then default
      final weatherProvider = context.read<WeatherProvider>();
      final authProvider = context.read<AuthProvider>();

      // Try GPS first even if user skipped (they might grant permission later)
      await weatherProvider.fetchWeatherAndCalculateRisk(
        profile: authProvider.profile,
        forceGPS: true, // Try GPS first even on skip
      );

      await _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;
      await _navigateToDashboard();
    }
  }

  Future<void> _navigateToDashboard() async {
    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const MainDashboardScreen(),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.primaryBackground, // Cream theme
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon Container
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFEEAE6),
                      shape: BoxShape.circle,
                    ),
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFF5F26),
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.location_on,
                            color: Color(0xFFFF5F26),
                            size: 60,
                          ),
                  ),
                  const SizedBox(height: 32),

                  // Title
                  Text(
                    _isLoading ? 'Setting Up...' : 'Enable Location Access',
                    style: GoogleFonts.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Constants.primaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Subtitle / Status
                  Text(
                    _isLoading
                        ? (_statusMessage ?? 'Please wait...')
                        : 'Hyper-Local Monitoring for Urban Heat Islands\n\nWe use GPS to detect micro-climates and provide personalized heat risk scores based on your exact location.',
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      color: Constants.secondaryText,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  if (!_isLoading) ...[
                    // Benefits List
                    _buildBenefitItem(
                      'Detect urban heat islands in your neighborhood',
                    ),
                    const SizedBox(height: 16),
                    _buildBenefitItem(
                      'Hyper-local weather data for accurate risk assessment',
                    ),
                    const SizedBox(height: 16),
                    _buildBenefitItem(
                      'Personalized heat shield based on your exact location',
                    ),
                    const SizedBox(height: 16),
                    _buildBenefitItem(
                      'Real-time alerts when heat risk changes in your area',
                    ),
                    const SizedBox(height: 40),
                  ],

                  // Primary Button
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
                          color: const Color(0xFFFF5F26).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleAllowLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _isLoading ? 'Please wait...' : 'Allow Location Access',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Secondary Button
                  TextButton(
                    onPressed: _isLoading ? null : _handleSkip,
                    child: Text(
                      'Skip for Now',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _isLoading ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle,
          color: Constants.accentOrange,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: Constants.primaryText,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
