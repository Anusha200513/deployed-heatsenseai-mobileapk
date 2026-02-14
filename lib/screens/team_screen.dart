import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/constants.dart';
import '../utils/utils.dart';

class TeamMember {
  final String name;
  final String role;
  final String? imagePath;

  const TeamMember({
    required this.name,
    required this.role,
    this.imagePath,
  });
}

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  final List<TeamMember> _teamMembers = const [
    TeamMember(
      name: 'Anusha Gupta',
      role: 'Team Member',
      imagePath: 'assets/images/1_anusha.jpg',
    ),
    TeamMember(
      name: 'Hemal Bhirud',
      role: 'Team Member',
      imagePath: 'assets/images/2_hemal.jpeg',
    ),
    TeamMember(
      name: 'Om Mahale',
      role: 'Team Member',
      imagePath: 'assets/images/3_om.jpg',
    ),
    TeamMember(
      name: 'Gagandeep Singh',
      role: 'Team Member',
      imagePath: 'assets/images/4_gagan.jpg',
    ),
    TeamMember(
      name: 'Farhan Prawiranata',
      role: 'Team Member',
      imagePath: 'assets/images/5_Farhan.jpg',
    ),
    TeamMember(
      name: 'Ahmad Fauzan Proyogi',
      role: 'Team Member',
      imagePath: 'assets/images/6_Ahmad.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
          'Meet our Team',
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Constants.accentOrange,
                      const Color(0xFFE63946),
                      Constants.accentOrange,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ).createShader(bounds),
                  child: Text(
                    'Passionate. Proactive. Expert.',
                    style: GoogleFonts.manrope(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 200.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 200.ms)
                    .then()
                    .shimmer(duration: 2000.ms, delay: 500.ms),
                const SizedBox(height: 16),
                Text(
                  'We lead with care — our core value — and a shared passion for connecting the world.',
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: context.secondaryText,
                    height: 1.6,
                    letterSpacing: 0.2,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 300.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 300.ms),

                const SizedBox(height: 40),

                // Team Members List - Grid Layout
                LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 20) / 2;
                    return Wrap(
                      spacing: 20,
                      runSpacing: 32,
                      alignment: WrapAlignment.center,
                      children: _teamMembers.asMap().entries.map((entry) {
                        final index = entry.key;
                        final member = entry.value;

                        return SizedBox(
                          width: itemWidth,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Giant Circular Avatar
                              CircleAvatar(
                                radius: 70,
                                backgroundColor: Constants.accentOrange.withOpacity(0.12),
                                child: member.imagePath != null
                                    ? ClipOval(
                                        child: Image.asset(
                                          member.imagePath!,
                                          width: 120,
                                          height: 120,
                                          fit: BoxFit.cover, // keep focus on face
                                          errorBuilder: (context, error, stackTrace) {
                                            return Icon(
                                              Icons.person,
                                              color: Constants.accentOrange,
                                              size: 70,
                                            );
                                          },
                                        ),
                                      )
                                    : Icon(
                                        Icons.person,
                                        color: Constants.accentOrange,
                                        size: 70,
                                      ),
                              ),
                              const SizedBox(height: 20),
                              // Name
                              Text(
                                member.name,
                                style: GoogleFonts.manrope(
                                fontSize: 17,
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
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              // Role
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Constants.accentOrange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  member.role,
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Constants.accentOrange,
                                    letterSpacing: 0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          )
                              .animate()
                              .fadeIn(duration: 600.ms, delay: (index * 150).ms)
                              .scale(
                                begin: const Offset(0.8, 0.8),
                                end: const Offset(1.0, 1.0),
                                duration: 600.ms,
                                delay: (index * 150).ms,
                                curve: Curves.easeOut,
                              ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

