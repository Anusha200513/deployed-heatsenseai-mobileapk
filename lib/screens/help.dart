import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../utils/utils.dart';
import '../localization/app_localizations.dart';
import 'tutorial.dart';
import 'privatepolicy.dart';
import 'termsofservice.dart';
import 'faqs.dart';
import 'display_screen_1.dart';
import '../widgets/common_widgets.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSendSupportEmail() async {
    final String recipientEmail = 'anushagupta758@gmail.com';
    final String name = _nameController.text.trim();
    final String userEmail = _emailController.text.trim();
    final String message = _messageController.text.trim();

    if (name.isEmpty || userEmail.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).text('help.fill_fields')),
          backgroundColor: Constants.accentOrange,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final String emailBody = 'From: $name\nEmail: $userEmail\n\n$message';
    final String subjectText = AppLocalizations.of(context).text('help.email_subject');

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: recipientEmail,
      query:
          'subject=${Uri.encodeComponent(subjectText)}&body=${Uri.encodeComponent(emailBody)}',
    );

    try {
      final bool launched = await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        if (mounted) {
          _nameController.clear();
          _emailController.clear();
          _messageController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).text('contact.opening_email')),
              backgroundColor: Constants.accentOrange,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        final String fullMessage =
            'To: $recipientEmail\nSubject: $subjectText\n\n$emailBody';
        await Clipboard.setData(ClipboardData(text: fullMessage));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).text('contact.email_not_available', params: {'email': recipientEmail}),
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: AppLocalizations.of(context).text('contact.copy_email'),
                textColor: Colors.white,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: recipientEmail));
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      final String fullMessage =
          'To: $recipientEmail\nSubject: $subjectText\n\n$emailBody';
      await Clipboard.setData(ClipboardData(text: fullMessage));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).text('contact.could_not_open', params: {'email': recipientEmail}),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: AppLocalizations.of(context).text('contact.copy_email'),
              textColor: Colors.white,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: recipientEmail));
              },
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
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
                      AppLocalizations.of(context).text('help.title'),
                      style: GoogleFonts.manrope(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: context.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Header Section
                Text(
                  AppLocalizations.of(context).text('help.subtitle'),
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: context.secondaryText,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Links Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: context.cardBackground,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(context.isDarkMode ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Item 1: FAQs
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FAQsScreen(),
                            ),
                          );
                        },
                        child: _buildQuickLinkItem(
                          icon: Icons.help,
                          title: AppLocalizations.of(context).text('help.faqs'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Item 2: Tutorial
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TutorialScreen(),
                            ),
                          );
                        },
                        child: _buildQuickLinkItem(
                          icon: Icons.menu_book,
                          title: AppLocalizations.of(context).text('help.tutorial'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Item 3: Privacy Policy
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PrivatePolicyScreen(),
                            ),
                          );
                        },
                        child: _buildQuickLinkItem(
                          icon: Icons.verified_user,
                          title: AppLocalizations.of(context).text('help.privacy_policy'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Item 4: Terms of Service
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TermsOfServiceScreen(),
                            ),
                          );
                        },
                        child: _buildQuickLinkItem(
                          icon: Icons.description,
                          title: AppLocalizations.of(context).text('help.terms_of_service'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Contact Us Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: context.cardBackground,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(context.isDarkMode ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).text('help.contact_us'),
                        style: GoogleFonts.manrope(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context).text('help.name_hint'),
                          hintStyle: GoogleFonts.manrope(
                            color: context.secondaryText,
                          ),
                          filled: true,
                          fillColor: context.isDarkMode ? context.surfaceColor : Constants.primaryBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        style: GoogleFonts.manrope(
                          color: context.primaryText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Email Field
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context).text('help.email_hint'),
                          hintStyle: GoogleFonts.manrope(
                            color: context.secondaryText,
                          ),
                          filled: true,
                          fillColor: context.isDarkMode ? context.surfaceColor : Constants.primaryBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        style: GoogleFonts.manrope(
                          color: context.primaryText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Message Field
                      TextFormField(
                        controller: _messageController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context).text('help.message_hint'),
                          hintStyle: GoogleFonts.manrope(
                            color: context.secondaryText,
                          ),
                          filled: true,
                          fillColor: context.isDarkMode ? context.surfaceColor : Constants.primaryBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        style: GoogleFonts.manrope(
                          color: context.primaryText,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Send Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleSendSupportEmail,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.accentOrange,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).text('help.send_message'),
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: context.cardBackground,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Logout Button
                LogoutButton(
                  onTap: () {
                    // Optional: add auth sign-out logic here
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DisplayScreen1(initialIndex: 0), // Sign In form
                      ),
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Version Footer
                Center(
                  child: Text(
                    AppLocalizations.of(context).text('settings.version_footer'),
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.secondaryText,
                      letterSpacing: 1.2,
                    ),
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

  Widget _buildQuickLinkItem({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: context.isDarkMode ? context.surfaceColor : Constants.primaryBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: context.accentOrange,
            size: 22,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
