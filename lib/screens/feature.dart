import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/constants.dart';
import '../utils/utils.dart';

class FeatureScreen extends StatelessWidget {
  const FeatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth * 0.06;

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
          'Features',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.primaryText,
            height: 1.15,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 28),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  "Built specifically for Chennai's neighborhoods, our community-first approach ensures every family gets the protection they need.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: context.primaryText,
                    height: 1.7,
                    letterSpacing: 0.3,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 100.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 100.ms),
                const SizedBox(height: 32),

                _FeatureTile(
                  icons: const [
                    _IconSpec(icon: Icons.home, color: Color(0xFFE63946)),
                    _IconSpec(
                      icon: Icons.thermostat,
                      color: Color(0xFFE63946),
                    ),
                  ],
                  title: 'Housing-Aware Risk Score',
                  description:
                      'Our AI calculates heat risk based on\nyour specific roof type (Metal Sheets\nvs. Concrete), not just the weather\noutside.',
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 300.ms)
                    .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 300.ms),
                const SizedBox(height: 22),

                _FeatureTile(
                  icons: const [
                    _IconSpec(icon: Icons.groups, color: Color(0xFFFF5F26)),
                    _IconSpec(icon: Icons.favorite, color: Color(0xFFFF5F26)),
                  ],
                  title: 'Protecting the Vulnerable',
                  description:
                      'Specialized advisories for children,\npregnant women, and the elderly to\nprevent heatstroke and dehydration.',
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 450.ms)
                    .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 450.ms),
                const SizedBox(height: 22),

                _FeatureTile(
                  icons: const [
                    _IconSpec(
                      icon: Icons.location_on,
                      color: Color(0xFFE63946),
                    ),
                  ],
                  title: 'Hyper-Local Canal\nMonitoring',
                  description:
                      'Precision tracking for heat pockets in\ndense settlements like Triplicane and\nKotturpuram.',
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 600.ms)
                    .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 600.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icons,
    required this.title,
    required this.description,
  });

  final List<_IconSpec> icons;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < icons.length; i++) ...[
                Icon(icons[i].icon, color: icons[i].color, size: 34),
                if (i != icons.length - 1) const SizedBox(width: 16),
              ],
            ],
          ),
          const SizedBox(height: 18),
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                Constants.accentOrange,
                const Color(0xFFE63946),
              ],
            ).createShader(bounds),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.2,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
            Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: context.primaryText,
              height: 1.7,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconSpec {
  const _IconSpec({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

