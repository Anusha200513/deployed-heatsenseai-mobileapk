import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/models.dart';
import '../services/advisory_service.dart';

/// Premium Quick Tips Carousel using carousel_slider
/// 
/// Displays rotating health tips, hydration guides, and advisories
/// with smooth animations and glassmorphic design.
class QuickTipsCarousel extends StatefulWidget {
  final RiskLevel? riskLevel;
  final String? housingType;

  const QuickTipsCarousel({
    super.key,
    this.riskLevel,
    this.housingType,
  });

  @override
  State<QuickTipsCarousel> createState() => _QuickTipsCarouselState();
}

class _QuickTipsCarouselState extends State<QuickTipsCarousel> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController = CarouselSliderController();

  List<_TipItem> get _tips {
    final List<_TipItem> tips = [];
    
    // Get hydration guide based on risk level
    final hydrationGuide = AdvisoryService.getHydrationGuide(
      widget.riskLevel ?? RiskLevel.medium,
      null, // occupation
    );
    
    tips.add(_TipItem(
      icon: Icons.water_drop_rounded,
      title: 'Stay Hydrated',
      message: hydrationGuide.message,
      detail: '${hydrationGuide.amount} ${hydrationGuide.frequency}',
      gradientColors: const [Color(0xFF3B82F6), Color(0xFF60A5FA)],
      iconBg: const Color(0xFFDBEAFE),
    ));
    
    // Get health tips (these return List<String>)
    final healthTips = AdvisoryService.getHealthTips(null, []);
    
    final tipTitles = ['Stay Cool', 'Rest Often', 'Monitor Health'];
    for (int i = 0; i < healthTips.take(3).length; i++) {
      final tip = healthTips[i];
      tips.add(_TipItem(
        icon: _getIconForTip(i == 0 ? 'cooling' : i == 1 ? 'rest' : 'activity'),
        title: tipTitles[i],
        message: tip,
        detail: 'Health Tip',
        gradientColors: _getColorsForCategory(i == 0 ? 'cooling' : i == 1 ? 'rest' : 'activity'),
        iconBg: _getColorsForCategory(i == 0 ? 'cooling' : i == 1 ? 'rest' : 'activity')[0].withValues(alpha: 0.15),
      ));
    }
    
    // Get housing-specific tips (these return List<String>)
    if (widget.housingType != null) {
      final housingTips = AdvisoryService.getHousingTips(widget.housingType!);
      for (int i = 0; i < housingTips.take(2).length; i++) {
        final tip = housingTips[i];
        tips.add(_TipItem(
          icon: Icons.home_rounded,
          title: 'Home Cooling ${i + 1}',
          message: tip,
          detail: 'For ${widget.housingType}',
          gradientColors: const [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
          iconBg: const Color(0xFFEDE9FE),
        ));
      }
    }
    
    // Fallback tips if no data
    if (tips.length <= 1) {
      tips.addAll([
        _TipItem(
          icon: Icons.wb_shade_rounded,
          title: 'Seek Shade',
          message: 'Avoid direct sunlight between 11 AM and 4 PM.',
          detail: 'Peak hours',
          gradientColors: const [Color(0xFFF59E0B), Color(0xFFFBBF24)],
          iconBg: const Color(0xFFFEF3C7),
        ),
        _TipItem(
          icon: Icons.checkroom_rounded,
          title: 'Light Clothing',
          message: 'Wear loose, light-colored cotton clothes.',
          detail: 'Cotton preferred',
          gradientColors: const [Color(0xFF10B981), Color(0xFF34D399)],
          iconBg: const Color(0xFFD1FAE5),
        ),
        _TipItem(
          icon: Icons.ac_unit_rounded,
          title: 'Cool Spaces',
          message: 'Spend time in air-conditioned areas when possible.',
          detail: 'Beat the heat',
          gradientColors: const [Color(0xFF06B6D4), Color(0xFF22D3EE)],
          iconBg: const Color(0xFFCFFAFE),
        ),
      ]);
    }
    
    return tips;
  }

  IconData _getIconForTip(String category) {
    switch (category.toLowerCase()) {
      case 'hydration':
        return Icons.water_drop_rounded;
      case 'clothing':
        return Icons.checkroom_rounded;
      case 'activity':
        return Icons.directions_run_rounded;
      case 'cooling':
        return Icons.ac_unit_rounded;
      case 'rest':
        return Icons.bed_rounded;
      case 'food':
        return Icons.restaurant_rounded;
      default:
        return Icons.tips_and_updates_rounded;
    }
  }

  List<Color> _getColorsForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'hydration':
        return const [Color(0xFF3B82F6), Color(0xFF60A5FA)];
      case 'clothing':
        return const [Color(0xFF10B981), Color(0xFF34D399)];
      case 'activity':
        return const [Color(0xFFEF4444), Color(0xFFF87171)];
      case 'cooling':
        return const [Color(0xFF06B6D4), Color(0xFF22D3EE)];
      case 'rest':
        return const [Color(0xFF8B5CF6), Color(0xFFA78BFA)];
      case 'food':
        return const [Color(0xFFF59E0B), Color(0xFFFBBF24)];
      default:
        return const [Color(0xFFFF5F26), Color(0xFFFF8C5A)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tips = _tips;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF5F26).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.tips_and_updates_rounded,
                      color: Color(0xFFFF5F26),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Quick Tips',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A2342),
                    ),
                  ),
                ],
              ),
              // Dots indicator
              Row(
                children: List.generate(tips.length.clamp(0, 5), (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _currentIndex == index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? const Color(0xFFFF5F26)
                          : const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Carousel
        CarouselSlider.builder(
          carouselController: _carouselController,
          itemCount: tips.length.clamp(1, 6),
          options: CarouselOptions(
            height: 180,
            viewportFraction: 0.92,
            enlargeCenterPage: true,
            enlargeFactor: 0.15,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.easeInOut,
            onPageChanged: (index, reason) {
              setState(() => _currentIndex = index);
            },
          ),
          itemBuilder: (context, index, realIndex) {
            final tip = tips[index];
            return _buildTipCard(tip);
          },
        )
            .animate()
            .fadeIn(duration: 600.ms)
            .slideX(begin: 0.1, end: 0, duration: 600.ms),
      ],
    );
  }

  Widget _buildTipCard(_TipItem tip) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            tip.gradientColors[0],
            tip.gradientColors[1],
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: tip.gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  tip.icon,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tip.title,
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tip.detail,
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            tip.message,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.95),
              height: 1.4,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TipItem {
  final IconData icon;
  final String title;
  final String message;
  final String detail;
  final List<Color> gradientColors;
  final Color iconBg;

  const _TipItem({
    required this.icon,
    required this.title,
    required this.message,
    required this.detail,
    required this.gradientColors,
    required this.iconBg,
  });
}

