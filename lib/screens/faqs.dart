import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constants.dart';
import '../utils/utils.dart';
import '../localization/app_localizations.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  State<FAQsScreen> createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  int _selectedIndex = 3;

  static const _bg = Color(0xFFFFF9F5);
  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);

  List<({String q, String a})> _getFAQs(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      (q: t.text('faqs.q1'), a: t.text('faqs.a1')),
      (q: t.text('faqs.q2'), a: t.text('faqs.a2')),
      (q: t.text('faqs.q3'), a: t.text('faqs.a3')),
      (q: t.text('faqs.q4'), a: t.text('faqs.a4')),
      (q: t.text('faqs.q5'), a: t.text('faqs.a5')),
      (q: t.text('faqs.q6'), a: t.text('faqs.a6')),
      (q: t.text('faqs.q7'), a: t.text('faqs.a7')),
      (q: t.text('faqs.q8'), a: t.text('faqs.a8')),
      (q: t.text('faqs.q9'), a: t.text('faqs.a9')),
      (q: t.text('faqs.q10'), a: t.text('faqs.a10')),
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
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).text('faqs.title'),
                        style: GoogleFonts.manrope(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.primaryText,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).text('faqs.subtitle'),
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: context.secondaryText,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 24),

                // FAQ list
                ..._getFAQs(context).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _FaqCard(
                      question: item.q,
                      answer: item.a,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  static const _primary = Color(0xFF1A2342);
  static const _secondary = Color(0xFF757575);
  static const _accent = Color(0xFFFF5F26);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          iconColor: _accent,
          collapsedIconColor: _accent,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: Colors.transparent),
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          collapsedShape: const RoundedRectangleBorder(
            side: BorderSide(color: Colors.transparent),
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          title: Text(
            question,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.primaryText,
            ),
          ),
          children: [
            Text(
              answer,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: context.secondaryText,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

