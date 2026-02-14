import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/vertical_stepper_4steps.dart';
import '../widgets/app_drawer.dart';
import '../widgets/scroll_triggered_animate.dart';
import '../config/constants.dart';
import 'display_screen_1.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: Constants.primaryBackground,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Constants.primaryBackground,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 32,
              height: 32,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Constants.accentOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wb_sunny,
                    color: Colors.white,
                    size: 20,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            Text(
              'HeatSense AI',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Constants.primaryText,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Constants.primaryText),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [

            // Hero Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFFF5F26).withValues(alpha: 0.9),
                      const Color(0xFFFF5F26).withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF5F26).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Chennai's Shield",
                      style: GoogleFonts.manrope(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Protecting families in temporary housing from extreme heat with AI-driven insights.",
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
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
                              builder: (context) => const DisplayScreen1(initialIndex: 1), // Sign Up form
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Join the Safety Network',
                          style: GoogleFonts.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Constants.accentOrange,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Core Protection Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Core Protection',
                    style: GoogleFonts.manrope(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Constants.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tailored for Chennai's climate challenges.",
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      color: Constants.secondaryText,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ScrollTriggeredAnimate(
                    delay: const Duration(milliseconds: 0),
                    duration: const Duration(milliseconds: 700),
                    child: _buildProtectionCard(
                      icon: Icons.home,
                      title: 'Housing-Aware Risk Score',
                      description:
                          "Real-time safety metrics tailored specifically for your material living conditions and roof types.",
                    ),
                  ),
                  const SizedBox(height: 16),
                  ScrollTriggeredAnimate(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 700),
                    child: _buildProtectionCard(
                      icon: Icons.family_restroom,
                      title: 'Protecting the Vulnerable',
                      description:
                          "Specific safety protocols and dehydration alerts for children, elders, and infants in your home.",
                    ),
                  ),
                  const SizedBox(height: 16),
                  ScrollTriggeredAnimate(
                    delay: const Duration(milliseconds: 400),
                    duration: const Duration(milliseconds: 700),
                    child: _buildProtectionCard(
                      icon: Icons.water_drop,
                      title: 'Hyper-Local Canal Monitoring',
                      description:
                          "Precision tracking for heat pockets in dense settlements like Triplicane and Kotturpuram.",
                    ),
                  ),
                ],
              ),
            ),

            // How It Works Section
            ScrollTriggeredAnimate(
              delay: const Duration(milliseconds: 0),
              duration: const Duration(milliseconds: 500),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How It Works',
                      style: GoogleFonts.manrope(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Constants.primaryText,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const VerticalStepper4Steps(
                      steps: [
                        StepData4(
                          number: 1,
                          title: 'Profile Setup',
                          description:
                              "Tell us about your Housing type and Health Conditions.",
                        ),
                        StepData4(
                          number: 2,
                          title: '24/7 Monitoring',
                          description:
                              "We track local temperatures and humidity levels near your location.",
                        ),
                        StepData4(
                          number: 3,
                          title: 'AI Assessment',
                          description:
                              "HeatSense AI calculates the specific risk inside your dwelling.",
                        ),
                        StepData4(
                          number: 4,
                          title: 'Smart Guidance',
                          description:
                              "Receive actionable SMS or app alerts to stay safe and cool.",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 32),
              child: Text(
                "© 2026 HeatSense AI. Developed for Chennai's climate resilience.",
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: Constants.secondaryText,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildProtectionCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              color: const Color(0xFFF5E6D3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: const Color(0xFFFF5F26),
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
                    fontWeight: FontWeight.bold,
                    color: Constants.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: Constants.secondaryText,
                    height: 1.5,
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
