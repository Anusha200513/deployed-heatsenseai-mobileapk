import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constants.dart';
import '../localization/app_localizations.dart';
import '../utils/utils.dart';

/// Quick Tips Slider - research-backed image tips
///
/// Uses all images from assets/images/ (except logo.png) with captions.
class QuickTipsSlider extends StatefulWidget {
  const QuickTipsSlider({super.key});

  @override
  State<QuickTipsSlider> createState() => _QuickTipsSliderState();
}

class _QuickTipsSliderState extends State<QuickTipsSlider> {
  int _currentIndex = 0;
  final CarouselSliderController _controller = CarouselSliderController();

  // Static mapping of assets (images already contain text)
  static final List<_ImageTip> _slides = [
    const _ImageTip(
      assetPath: 'assets/images/7.jpg',
    ),
    const _ImageTip(
      assetPath: 'assets/images/8.jpg',
    ),
    const _ImageTip(
      assetPath: 'assets/images/9.jpg',
    ),
    const _ImageTip(
      assetPath: 'assets/images/10.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.surfaceColor
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: context.isDarkMode ? 0.3 : 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.tips_and_updates_rounded,
                      color: Color(0xFFFF5F26),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)
                            .text('tips.slider_title'),
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context)
                            .text('tips.slider_subtitle'),
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: context.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Dot indicators
              Row(
                children: List.generate(_slides.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _currentIndex == index ? 18 : 8,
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
          carouselController: _controller,
          itemCount: _slides.length,
          options: CarouselOptions(
            // Taller height so images feel more immersive
            height: 300,
            viewportFraction: 0.92,
            enlargeCenterPage: true,
            enlargeFactor: 0.1,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration: const Duration(milliseconds: 700),
            autoPlayCurve: Curves.easeInOut,
            onPageChanged: (index, reason) {
              setState(() => _currentIndex = index);
            },
          ),
          itemBuilder: (context, index, realIndex) {
            final slide = _slides[index];
            return _buildSlideCard(slide);
          },
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.05, end: 0, duration: 500.ms),
      ],
    );
  }

  Widget _buildSlideCard(_ImageTip slide) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: context.isDarkMode ? context.cardBackground : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(alpha: context.isDarkMode ? 0.35 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Transform.scale(
          // Slight zoom-in so the image fills the card more snugly
          scale: 1.05,
          child: Image.asset(
            slide.assetPath,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOut);
  }
}

class _ImageTip {
  final String assetPath;

  const _ImageTip({
    required this.assetPath,
  });
}


