import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/constants.dart';
import '../utils/utils.dart';

class WhyHeatSenseScreen extends StatefulWidget {
  const WhyHeatSenseScreen({super.key});

  @override
  State<WhyHeatSenseScreen> createState() => _WhyHeatSenseScreenState();
}

class _WhyHeatSenseScreenState extends State<WhyHeatSenseScreen> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: context.primaryBackground,
      appBar: AppBar(
        backgroundColor: context.primaryBackground,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: context.primaryText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Why HeatSense AI',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.primaryText,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Impact Section
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Constants.accentOrange,
                      const Color(0xFFE63946),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    'The Impact',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms),
                const SizedBox(height: 12),
                Text(
                  'The Staggering Impact of Extreme Heat',
                  style: GoogleFonts.manrope(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: context.primaryText,
                    letterSpacing: -0.5,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.1),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 100.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 100.ms),
                const SizedBox(height: 32),

                // Impact Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    _buildImpactCard(
                      number: '48,000+',
                      label: 'Suspected heatstroke cases in India (2024)',
                      delay: 200.ms,
                    ),
                    _buildImpactCard(
                      number: '417',
                      label: 'Indian districts under high/very high heat-risk',
                      delay: 300.ms,
                    ),
                    _buildImpactCard(
                      number: '85%',
                      label: 'Increase in heat-related deaths for seniors (>65)',
                      delay: 400.ms,
                    ),
                    _buildImpactCard(
                      number: '24,223',
                      label: 'Indian heat-related deaths (1992-2015)',
                      delay: 500.ms,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Warm Nights Text Block
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.nightlight_round,
                        color: Constants.accentOrange,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Warm Nights are increasing faster than hot days, making recovery from daytime heat exposure more difficult.',
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: context.primaryText,
                            height: 1.6,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 600.ms)
                    .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 600.ms),

                const SizedBox(height: 48),

                // Solution Section
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Constants.accentOrange,
                      const Color(0xFFE63946),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    'The Solution',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 700.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 700.ms),
                const SizedBox(height: 12),
                Text(
                  'Closing the Gaps in Heat Safety',
                  style: GoogleFonts.manrope(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: context.primaryText,
                    letterSpacing: -0.5,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.1),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 800.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 800.ms),
                const SizedBox(height: 32),

                // Solution Cards
                _buildSolutionCard(
                  icon: Icons.health_and_safety,
                  iconColor: const Color(0xFFE63946),
                  backgroundColor: Colors.pink.shade50,
                  title: 'Health-Centric AI',
                  description:
                      'Hyperlocal tracking that includes humidity and warm nights for comprehensive heat risk assessment.',
                  delay: 900.ms,
                ),
                const SizedBox(height: 16),
                _buildSolutionCard(
                  icon: Icons.lightbulb_outline,
                  iconColor: Constants.accentOrange,
                  backgroundColor: Colors.orange.shade50,
                  title: 'Actionable Intelligence',
                  description:
                      'Clear, direct instructions designed for immediate action when heat risks are detected.',
                  delay: 1050.ms,
                ),
                const SizedBox(height: 16),
                _buildSolutionCard(
                  icon: Icons.home,
                  iconColor: Constants.accentOrange,
                  backgroundColor: Colors.orange.shade100,
                  title: 'Housing-Aware Score',
                  description:
                      'Risk calculated for your specific living conditions, not generic weather forecasts.',
                  delay: 1200.ms,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImpactCard({
    required String number,
    required String label,
    required Duration delay,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AnimatedNumber(
            number: number,
            delay: delay,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.primaryText,
              height: 1.4,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: delay)
        .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: delay);
  }

  Widget _buildSolutionCard({
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required String title,
    required String description,
    required Duration delay,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 32,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: context.primaryText,
                    letterSpacing: 0.3,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.08),
                        offset: const Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: context.primaryText,
                    height: 1.65,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: delay)
        .slideY(begin: 0.3, end: 0, duration: 600.ms, delay: delay, curve: Curves.easeOut);
  }
}

class _AnimatedNumber extends StatefulWidget {
  final String number;
  final Duration delay;

  const _AnimatedNumber({
    required this.number,
    required this.delay,
  });

  @override
  State<_AnimatedNumber> createState() => _AnimatedNumberState();
}

class _AnimatedNumberState extends State<_AnimatedNumber> {
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    // Start animation after delay
    Future.delayed(Duration(milliseconds: widget.delay.inMilliseconds + 600), () {
      if (mounted) {
        setState(() {
          _hasStarted = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Extract numeric value and suffix
    final cleanNumber = widget.number.replaceAll(',', '');
    final hasPercent = cleanNumber.contains('%');
    final hasPlus = cleanNumber.contains('+');
    
    String numberStr = cleanNumber.replaceAll(RegExp(r'[^\d.]'), '');
    final targetValue = double.tryParse(numberStr) ?? 0;
    
    String suffix = '';
    if (hasPlus) suffix = '+';

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: _hasStarted ? targetValue : 0,
      ),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        String displayValue;
        final intValue = value.toInt();
        
        if (hasPercent) {
          displayValue = '${intValue}%';
        } else if (targetValue >= 1000) {
          displayValue = intValue.toString().replaceAllMapped(
                RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                (Match m) => '${m[1]},',
              );
        } else {
          displayValue = intValue.toString();
        }

        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Constants.accentOrange,
              const Color(0xFFE63946),
            ],
          ).createShader(bounds),
          child: Text(
            '$displayValue$suffix',
            style: GoogleFonts.manrope(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        );
      },
    );
  }
}
