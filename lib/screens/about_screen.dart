import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/constants.dart';
import '../utils/utils.dart';
import 'display_screen_1.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
          'About HeatSense AI',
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
          child: Column(
            children: [
              // Hero Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 32),
              child: Column(
                children: [
                  // Logo
                  Image.asset(
                    'assets/images/logo.png',
                    width: 120,
                    height: 120,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Constants.accentOrange.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.wb_sunny,
                          color: Constants.accentOrange,
                          size: 60,
                        ),
                      );
                    },
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.0, 1.0),
                        duration: 600.ms,
                        curve: Curves.easeOut,
                      ),
                  const SizedBox(height: 24),
                  // Subtext
                  Text(
                    'Empowering communities with AI-driven heatwave predictions and personalized health advisories.',
                    style: GoogleFonts.manrope(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: context.primaryText,
                      height: 1.7,
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 100.ms)
                      .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 100.ms),
                ],
              ),
            ),

            // Mission Card
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [
                          Constants.accentOrange,
                          const Color(0xFFE63946),
                        ],
                      ).createShader(bounds),
                      child: Text(
                        'Our Mission: Climate Justice for Chennai',
                        style: GoogleFonts.manrope(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms, delay: 400.ms)
                        .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 400.ms),
                    const SizedBox(height: 16),
                    Text(
                      'HeatSense AI is built for the families living along the Buckingham Canal, Kotturpuram, Triplicane and Saidapet. Our mission is to provide dignity and safety to residents in temporary housing who face the dual crisis of extreme heat and seasonal risks. We aim to protect the most vulnerable — children, the elderly, and pregnant women — from the \'invisible killer\' of heat stress inside metal-sheet homes.',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: context.primaryText,
                        height: 1.75,
                        letterSpacing: 0.25,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms, delay: 500.ms)
                        .slideY(begin: 0.1, end: 0, duration: 600.ms, delay: 500.ms),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 400.ms)
                  .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 400.ms),
            ),

            // Key Features Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        Constants.accentOrange,
                        const Color(0xFFE63946),
                      ],
                    ).createShader(bounds),
                    child: Text(
                      'Key Features',
                      style: GoogleFonts.manrope(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 600.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 600.ms),
                  const SizedBox(height: 24),
                  // Feature 1: Housing-Aware Risk Engine
                _buildFeatureCard(
                  context,
                    icon: Icons.settings,
                    iconColor: const Color(0xFFE63946),
                    backgroundColor: Colors.pink.shade50,
                    title: 'Housing-Aware Risk Engine',
                    description:
                        'Unlike generic apps, we calculate heat risk based on your specific roof type (Metal Sheets vs. Concrete) to predict indoor temperatures accurately.',
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 700.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 700.ms),
                  const SizedBox(height: 16),
                  // Feature 2: Protecting the Vulnerable
                _buildFeatureCard(
                  context,
                    icon: Icons.shield,
                    iconColor: const Color(0xFFFF5F26),
                    backgroundColor: Colors.orange.shade50,
                    title: 'Protecting the Vulnerable',
                    description:
                        'Specialized alerts for high-risk groups like pregnant women and seniors, ensuring no one is left behind during peak summer months.',
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 850.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 850.ms),
                  const SizedBox(height: 16),
                  // Feature 3: Community-Led Data
                _buildFeatureCard(
                  context,
                    icon: Icons.people,
                    iconColor: const Color(0xFFFF5F26),
                    backgroundColor: Colors.orange.shade100,
                    title: 'Community-Led Data',
                    description:
                        'Empowering local leaders in canal settlements with hyperlocal data to coordinate safety during critical heat events.',
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 1000.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 1000.ms),
                  const SizedBox(height: 16),
                  // Feature 4: Hyperlocal Language Support
                _buildFeatureCard(
                  context,
                    icon: Icons.translate,
                    iconColor: const Color(0xFFE63946),
                    backgroundColor: Colors.pink.shade50,
                    title: 'Hyperlocal Language Support',
                    description:
                        'Accessible alerts designed for Tamil, Hindi, and Marathi speakers to bridge the digital divide.',
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 1150.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 1150.ms),
                ],
              ),
            ),

            // CTA Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Container(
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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DisplayScreen1(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Join the Community Network',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
  BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required String title,
    required String description,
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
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
                const SizedBox(height: 8),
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
    );
  }
}
