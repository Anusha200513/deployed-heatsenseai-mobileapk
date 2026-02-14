import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constants.dart';
import '../utils/utils.dart';
import '../localization/app_localizations.dart';

class TermsOfServiceScreen extends StatefulWidget {
  const TermsOfServiceScreen({super.key});

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
  int _selectedIndex = 3;

  static const _bg = Color(0xFFFFF9F5);
  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);

  static const _warnBg = Color(0xFFFFFDE7);
  static const _warnBorder = Color(0xFFFFF3E0);
  static const _warnText = Color(0xFFF57C00);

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
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                          AppLocalizations.of(context).text('terms.title'),
                          style: GoogleFonts.manrope(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: context.primaryText,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(context).text('terms.last_updated'),
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: context.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Important Medical Disclaimer (yellow card)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _warnBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _warnBorder, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: _warnText,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            AppLocalizations.of(context).text('terms.disclaimer'),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _warnText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppLocalizations.of(context).text('terms.disclaimer_text'),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _warnText,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_1_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_1_1'),
                    AppLocalizations.of(context).text('terms.section_1_2'),
                    AppLocalizations.of(context).text('terms.section_1_3'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_2_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_2_1'),
                    AppLocalizations.of(context).text('terms.section_2_2'),
                    AppLocalizations.of(context).text('terms.section_2_3'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_3_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_3_1'),
                    AppLocalizations.of(context).text('terms.section_3_2'),
                    AppLocalizations.of(context).text('terms.section_3_3'),
                    AppLocalizations.of(context).text('terms.section_3_4'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_4_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_4_1'),
                    AppLocalizations.of(context).text('terms.section_4_2'),
                    AppLocalizations.of(context).text('terms.section_4_3'),
                    AppLocalizations.of(context).text('terms.section_4_4'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_5_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_5_1'),
                    AppLocalizations.of(context).text('terms.section_5_2'),
                    AppLocalizations.of(context).text('terms.section_5_3'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_6_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_6_1'),
                    AppLocalizations.of(context).text('terms.section_6_2'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_7_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_7_1'),
                    AppLocalizations.of(context).text('terms.section_7_2'),
                    AppLocalizations.of(context).text('terms.section_7_3'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_8_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_8_1'),
                    AppLocalizations.of(context).text('terms.section_8_2'),
                  ],
                ),
                _buildSectionCard(
                  AppLocalizations.of(context).text('terms.section_9_title'),
                  [
                    AppLocalizations.of(context).text('terms.section_9_1'),
                    AppLocalizations.of(context).text('terms.section_9_2'),
                    AppLocalizations.of(context).text('terms.section_9_3'),
                  ],
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<String> points) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(24),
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
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          ...points.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: const BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      p,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: context.secondaryText,
                        height: 1.5,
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

