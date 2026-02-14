import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../localization/app_localizations.dart';
import '../utils/utils.dart';

/// AI Hydration Advisory Card
/// 
/// Displays personalized hydration recommendations from Groq AI
/// with fallback to static recommendations based on risk level.
class HydrationCard extends StatefulWidget {
  final UserProfile? profile;
  final CurrentWeather? weather;
  final RiskResult? riskResult;

  const HydrationCard({
    super.key,
    required this.profile,
    required this.weather,
    required this.riskResult,
  });

  @override
  State<HydrationCard> createState() => _HydrationCardState();
}

class _HydrationCardState extends State<HydrationCard> {
  HydrationGuide? _hydrationGuide;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Initialize with fallback first to prevent flicker
    if (widget.profile != null && widget.weather != null && widget.riskResult != null) {
      _hydrationGuide = _getFallbackHydration();
    }
    _loadHydrationAdvisory();
  }

  @override
  void didUpdateWidget(HydrationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Reload if profile, weather, or risk changed
    if (oldWidget.profile?.id != widget.profile?.id ||
        oldWidget.weather?.temp != widget.weather?.temp ||
        oldWidget.riskResult?.score != widget.riskResult?.score) {
      _loadHydrationAdvisory();
    }
  }

  Future<void> _loadHydrationAdvisory() async {
    if (widget.profile == null || widget.weather == null || widget.riskResult == null) {
      setState(() {
        _hydrationGuide = _getFallbackHydration();
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Single AI call: use Heat Advisory (which already includes hydration)
      final result = await AIService.getHeatAdvisory(
        profile: widget.profile!,
        weather: widget.weather!,
        riskScore: widget.riskResult!,
      );

      result.when(
        success: (advisory) {
          setState(() {
            _hydrationGuide = advisory.hydration;
            _isLoading = false;
          });
        },
        failure: (_) {
          // Fallback to static recommendations
          setState(() {
            _hydrationGuide = _getFallbackHydration();
            _isLoading = false;
          });
        },
      );
    } catch (e) {
      print('❌ HydrationCard: Error loading advisory: $e');
      setState(() {
        _hydrationGuide = _getFallbackHydration();
        _isLoading = false;
      });
    }
  }

  /// Get fallback hydration guide based on risk level
  HydrationGuide _getFallbackHydration() {
    if (widget.riskResult == null) {
      return const HydrationGuide(
        amount: '250ml',
        frequency: 'every 1 hour',
        message: 'Drink water regularly to prevent dehydration, especially during physical activity.',
      );
    }

    final riskLevel = widget.riskResult!.level;
    final occupation = widget.profile?.occupation;

    // Use AdvisoryService for fallback
    return AdvisoryService.getHydrationGuide(riskLevel, occupation);
  }

  @override
  Widget build(BuildContext context) {
    final guide = _hydrationGuide ?? _getFallbackHydration();

    final isDark = context.isDarkMode;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: const [
                      Color(0xFF0F172A), // dark navy
                      Color(0xFF1E293B), // slightly lighter navy
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFE0F2FE), // Light Blue
                      Color(0xFFF0F9FF), // Lighter Blue/Cream
                    ],
                  ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.6)
                    : Colors.blue.withValues(alpha: 0.1),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.05),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _isLoading
              ? _buildLoadingState()
              : _buildContent(guide),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: 300.ms, curve: Curves.easeOut)
        .slideX(begin: 0.2, end: 0, duration: 600.ms, delay: 300.ms, curve: Curves.easeOut);
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.water_drop,
              color: context.isDarkMode ? context.accentOrange : Colors.blue.shade700,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context).text('hydration.title'),
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.primaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Shimmer effect while loading
        Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.white.withValues(alpha: context.isDarkMode ? 0.08 : 0.3),
                Colors.white.withValues(alpha: context.isDarkMode ? 0.02 : 0.1),
                Colors.white.withValues(alpha: context.isDarkMode ? 0.08 : 0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(
              duration: 1500.ms,
              color: Colors.white.withValues(alpha: context.isDarkMode ? 0.15 : 0.5),
            ),
      ],
    );
  }

  Widget _buildContent(HydrationGuide guide) {
    // Derive realistic, feasible amount & frequency from risk level
    final riskLevel = widget.riskResult?.level ?? RiskLevel.medium;
    final normalized = _getDisplayHydrationForLevel(riskLevel, widget.profile);

    // Clamp message length so it fits nicely inside the card on small screens
    final String clampedMessage;
    if (guide.message.length > 220) {
      clampedMessage = '${guide.message.substring(0, 217)}...';
    } else {
      clampedMessage = guide.message;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header with icon
        Row(
          children: [
            Icon(
              Icons.water_drop,
              color: context.isDarkMode ? context.accentOrange : Colors.blue.shade700,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context).text('hydration.title'),
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.primaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Primary Metrics
        Row(
          children: [
            Expanded(
              child: _buildMetric(
                label: AppLocalizations.of(context).text('hydration.amount'),
                value: normalized.amount,
                icon: Icons.water_drop_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMetric(
                label: AppLocalizations.of(context).text('hydration.frequency'),
                value: normalized.frequency,
                icon: Icons.schedule,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Footer advisory message
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.isDarkMode
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.blue.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.info_outline,
                  color: Colors.blue.shade700,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  clampedMessage,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: context.primaryText,
                    height: 1.5,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetric({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.isDarkMode
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.blue.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: context.isDarkMode ? context.accentOrange : Colors.blue.shade700,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.primaryText,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  /// Map risk level (and optionally occupation) to realistic hydration plan.
  HydrationGuide _getDisplayHydrationForLevel(RiskLevel level, UserProfile? profile) {
    final occ = (profile?.occupation ?? '').toLowerCase();
    final isOutdoor =
        occ.contains('outdoor') || occ.contains('delivery') || occ.contains('construction');

    switch (level) {
      case RiskLevel.low:
        return const HydrationGuide(
          amount: '200–250 ml',
          frequency: 'every 45–60 minutes',
          message: '',
        );
      case RiskLevel.medium:
        return const HydrationGuide(
          amount: '250 ml',
          frequency: 'every 30–45 minutes',
          message: '',
        );
      case RiskLevel.high:
        return HydrationGuide(
          amount: isOutdoor ? '300–350 ml' : '250–300 ml',
          frequency: isOutdoor ? 'every 20–30 minutes' : 'every 30 minutes',
          message: '',
        );
      case RiskLevel.critical:
        return HydrationGuide(
          amount: isOutdoor ? '350–400 ml' : '300–350 ml',
          frequency: isOutdoor ? 'every 15–20 minutes' : 'every 20–30 minutes',
          message: '',
        );
    }
  }
}

