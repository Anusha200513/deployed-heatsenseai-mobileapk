import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constants.dart';
import '../utils/utils.dart';
import '../localization/app_localizations.dart';

class PrivatePolicyScreen extends StatefulWidget {
  const PrivatePolicyScreen({super.key});

  @override
  State<PrivatePolicyScreen> createState() => _PrivatePolicyScreenState();
}

class _PrivatePolicyScreenState extends State<PrivatePolicyScreen> {
  int _selectedIndex = 3;

  static const _bg = Color(0xFFFFF9F5);
  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);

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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).text('privacy.title'),
                          style: GoogleFonts.manrope(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: context.primaryText,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(context).text('privacy.last_updated'),
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: context.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Intro card
                _PolicyCard(
                  child: Text(
                    AppLocalizations.of(context).text('privacy.intro'),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      // Use theme-aware secondary text so it stays readable on dark cards
                      color: context.secondaryText,
                      height: 1.5,
                    ),
                  ),
                ),

                _SectionCard(
                  title: AppLocalizations.of(context).text('privacy.section_1_title'),
                  bullets: [
                    (
                      label: AppLocalizations.of(context).text('privacy.section_1_personal'),
                      text: AppLocalizations.of(context).text('privacy.section_1_personal_text'),
                    ),
                    (
                      label: AppLocalizations.of(context).text('privacy.section_1_location'),
                      text: AppLocalizations.of(context).text('privacy.section_1_location_text'),
                    ),
                    (
                      label: AppLocalizations.of(context).text('privacy.section_1_usage'),
                      text: AppLocalizations.of(context).text('privacy.section_1_usage_text'),
                    ),
                    (
                      label: AppLocalizations.of(context).text('privacy.section_1_device'),
                      text: AppLocalizations.of(context).text('privacy.section_1_device_text'),
                    ),
                  ],
                ),

                _SectionCard(
                  title: AppLocalizations.of(context).text('privacy.section_2_title'),
                  bullets: [
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_2_1'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_2_2'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_2_3'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_2_4'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_2_5'),
                    ),
                  ],
                ),

                _SectionCard(
                  title: AppLocalizations.of(context).text('privacy.section_3_title'),
                  bullets: [
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_3_1'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_3_2'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_3_3'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_3_4'),
                    ),
                  ],
                ),

                _SectionCard(
                  title: AppLocalizations.of(context).text('privacy.section_4_title'),
                  bullets: [
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_4_1'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_4_2'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_4_3'),
                    ),
                  ],
                ),

                _SectionCard(
                  title: AppLocalizations.of(context).text('privacy.section_5_title'),
                  bullets: [
                    (
                      label: AppLocalizations.of(context).text('privacy.section_5_access'),
                      text: AppLocalizations.of(context).text('privacy.section_5_access_text'),
                    ),
                    (
                      label: AppLocalizations.of(context).text('privacy.section_5_deletion'),
                      text: AppLocalizations.of(context).text('privacy.section_5_deletion_text'),
                    ),
                    (
                      label: AppLocalizations.of(context).text('privacy.section_5_location'),
                      text: AppLocalizations.of(context).text('privacy.section_5_location_text'),
                    ),
                    (
                      label: AppLocalizations.of(context).text('privacy.section_5_notifications'),
                      text: AppLocalizations.of(context).text('privacy.section_5_notifications_text'),
                    ),
                  ],
                ),

                _SectionCard(
                  title: AppLocalizations.of(context).text('privacy.section_6_title'),
                  bullets: [
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_6_1'),
                    ),
                    (
                      label: null,
                      text: AppLocalizations.of(context).text('privacy.section_6_2'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

typedef _Bullet = ({String? label, String text});

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.bullets,
  });

  final String title;
  final List<_Bullet> bullets;

  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);

  @override
  Widget build(BuildContext context) {
    return _PolicyCard(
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
          const SizedBox(height: 14),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: const BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: b.label == null
                        ? Text(
                            b.text,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              color: context.secondaryText,
                              height: 1.5,
                            ),
                          )
                        : RichText(
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: context.secondaryText,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                  text: b.label,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: context.primaryText,
                                    height: 1.5,
                                  ),
                                ),
                                TextSpan(text: b.text),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

