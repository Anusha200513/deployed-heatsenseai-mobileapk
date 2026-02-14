import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constants.dart';
import '../utils/utils.dart';
import '../localization/app_localizations.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  static const _bg = Color(0xFFFFF9F5);
  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);
  static const _green = Color(0xFF00C853);
  static const _card = Colors.white;

  List<({String title, String desc})> _getSteps(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      (title: t.text('tutorial.step_1_title'), desc: t.text('tutorial.step_1_desc')),
      (title: t.text('tutorial.step_2_title'), desc: t.text('tutorial.step_2_desc')),
      (title: t.text('tutorial.step_3_title'), desc: t.text('tutorial.step_3_desc')),
      (title: t.text('tutorial.step_4_title'), desc: t.text('tutorial.step_4_desc')),
      (title: t.text('tutorial.step_5_title'), desc: t.text('tutorial.step_5_desc')),
      (title: t.text('tutorial.step_6_title'), desc: t.text('tutorial.step_6_desc')),
    ];
  }

  List<String> _getTips(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      t.text('tutorial.tip_1'),
      t.text('tutorial.tip_2'),
      t.text('tutorial.tip_3'),
      t.text('tutorial.tip_4'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Header with back button
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: context.primaryText,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(context).text('tutorial.title'),
                      style: GoogleFonts.manrope(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: context.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).text('tutorial.subtitle'),
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: _secondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),

                // Steps
                ...List.generate(
                  _getSteps(context).length,
                  (i) {
                    final step = _getSteps(context)[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _TutorialStepCard(
                        number: i + 1,
                        title: step.title,
                        description: step.desc,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                // Tips card (white card with green accents)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _green.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lightbulb, color: _green, size: 22),
                          const SizedBox(width: 10),
                          Text(
                            AppLocalizations.of(context).text('tutorial.tips_title'),
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ..._getTips(context).map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: _green,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    color: _secondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TutorialStepCard extends StatelessWidget {
  const _TutorialStepCard({
    required this.number,
    required this.title,
    required this.description,
  });

  final int number;
  final String title;
  final String description;

  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: context.isDarkMode ? context.surfaceColor : const Color(0xFFFFEBEE),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: context.accentOrange,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: context.secondaryText,
                    height: 1.35,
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

