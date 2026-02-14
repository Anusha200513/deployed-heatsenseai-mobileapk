import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/constants.dart';
import '../utils/utils.dart';
import '../localization/app_localizations.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSendMessage() async {
    if (_formKey.currentState!.validate()) {
      final String recipientEmail = 'anushagupta758@gmail.com';
      final String name = _nameController.text.trim();
      final String userEmail = _emailController.text.trim();
      final String subject = _subjectController.text.trim();
      final String message = _messageController.text.trim();

      // Create email body with user details
      final String emailBody = 'From: $name\nEmail: $userEmail\n\n$message';

      // Create mailto URI with proper encoding
      final String subjectText = subject.isNotEmpty ? subject : 'Contact from HeatSense AI';
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: recipientEmail,
        query: 'subject=${Uri.encodeComponent(subjectText)}&body=${Uri.encodeComponent(emailBody)}',
      );

      try {
        // Try to launch email app
        final bool launched = await launchUrl(
          emailUri,
          mode: LaunchMode.externalApplication,
        );
        
        if (launched) {
          // Clear form after opening email
          if (mounted) {
            _nameController.clear();
            _emailController.clear();
            _subjectController.clear();
            _messageController.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Opening email app...'),
                backgroundColor: Color(0xFFFF5F26),
                duration: Duration(seconds: 2),
              ),
            );
          }
        } else {
          // Fallback: Copy email and message to clipboard
          final String fullMessage = 'To: $recipientEmail\nSubject: $subjectText\n\n$emailBody';
          await Clipboard.setData(ClipboardData(text: fullMessage));
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).text('contact.email_not_available', params: {'email': recipientEmail})),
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
        // Fallback: Copy email and message to clipboard
        final String fullMessage = 'To: $recipientEmail\nSubject: $subjectText\n\n$emailBody';
        await Clipboard.setData(ClipboardData(text: fullMessage));
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).text('contact.could_not_open', params: {'email': recipientEmail})),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Copy Email',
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
  }

  Future<void> _launchPhoneDialer(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open phone dialer.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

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
          AppLocalizations.of(context).text('contact.title'),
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
              // Title Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context).text('contact.subtitle'),
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: context.secondaryText,
                      height: 1.6,
                      letterSpacing: 0.2,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 100.ms)
                      .slideY(begin: -0.2, end: 0, duration: 600.ms, delay: 100.ms),
                ],
              ),
            ),

            // Get in Touch Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).text('contact.get_in_touch'),
                    style: GoogleFonts.manrope(
                      fontSize: 24,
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
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 300.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 300.ms),
                  const SizedBox(height: 24),
                  _buildContactItem(
                    icon: Icons.email_outlined,
                    iconColor: const Color(0xFFFF5F26),
                    backgroundColor: Colors.pink.shade50,
                    label: AppLocalizations.of(context).text('contact.email_label'),
                    value: 'support@heatsense.ai',
                    valueColor: const Color(0xFFE63946),
                    onTap: () async {
                      await Clipboard.setData(
                        const ClipboardData(text: 'support@heatsense.ai'),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppLocalizations.of(context).text('contact.email_copied')),
                            backgroundColor: const Color(0xFFFF5F26),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 400.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 400.ms),
                  const SizedBox(height: 20),
                  _buildContactItem(
                    icon: Icons.phone_outlined,
                    iconColor: const Color(0xFFFF5F26),
                    backgroundColor: Colors.orange.shade50,
                    label: AppLocalizations.of(context).text('contact.phone_label'),
                    value: '+91 8850177707',
                    valueColor: const Color(0xFF2C2C2C),
                    onTap: () async {
                      final Uri phoneUri = Uri(scheme: 'tel', path: '+918850177707');
                      if (await canLaunchUrl(phoneUri)) {
                        await launchUrl(phoneUri);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not open phone app'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 500.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 500.ms),
                  const SizedBox(height: 20),
                  _buildContactItem(
                    icon: Icons.location_on_outlined,
                    iconColor: const Color(0xFFE63946),
                    backgroundColor: Colors.pink.shade50,
                    label: AppLocalizations.of(context).text('contact.location_label'),
                    value: 'Mumbai, India',
                    valueColor: const Color(0xFF2C2C2C),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 600.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 600.ms),
                  const SizedBox(height: 20),
                  _buildContactItem(
                    icon: Icons.access_time_outlined,
                    iconColor: const Color(0xFFFF5F26),
                    backgroundColor: Colors.orange.shade100,
                    label: AppLocalizations.of(context).text('contact.support_hours_label'),
                    value: 'Mon-Fri: 9AM-6PM IST\nSat: 10AM-4PM IST',
                    valueColor: const Color(0xFF2C2C2C),
                    isMultiline: true,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 700.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 700.ms),
                ],
              ),
            ),

            // Send us a Message Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).text('contact.send_message_title'),
                    style: GoogleFonts.manrope(
                      fontSize: 24,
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
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 400.ms)
                      .slideX(begin: -0.2, end: 0, duration: 600.ms, delay: 400.ms),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: context.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name Field
                          Text(
                            AppLocalizations.of(context).text('contact.name'),
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: context.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context).text('contact.name_hint'),
                              hintStyle: GoogleFonts.manrope(
                                color: context.secondaryText,
                              ),
                              filled: true,
                              fillColor: context.isDarkMode ? context.surfaceColor : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFFF5F26),
                                  width: 2,
                                ),
                              ),
                            ),
                            style: GoogleFonts.manrope(
                              color: Constants.primaryText,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context).text('contact.name_required');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Email Field
                          Text(
                            AppLocalizations.of(context).text('contact.email'),
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: context.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context).text('contact.email_hint'),
                              hintStyle: GoogleFonts.manrope(
                                color: context.secondaryText,
                              ),
                              filled: true,
                              fillColor: context.isDarkMode ? context.surfaceColor : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFFF5F26),
                                  width: 2,
                                ),
                              ),
                            ),
                            style: GoogleFonts.manrope(
                              color: context.primaryText,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context).text('contact.email_required');
                              }
                              if (!value.contains('@')) {
                                return AppLocalizations.of(context).text('contact.email_invalid');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Subject Field
                          Text(
                            AppLocalizations.of(context).text('contact.subject'),
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: context.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _subjectController,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context).text('contact.subject_hint'),
                              hintStyle: GoogleFonts.manrope(
                                color: context.secondaryText,
                              ),
                              filled: true,
                              fillColor: context.isDarkMode ? context.surfaceColor : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFFF5F26),
                                  width: 2,
                                ),
                              ),
                            ),
                            style: GoogleFonts.manrope(
                              color: context.primaryText,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context).text('contact.subject_required');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Message Field
                          Text(
                            AppLocalizations.of(context).text('contact.message'),
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: context.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _messageController,
                            maxLines: 5,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context).text('contact.message_hint'),
                              hintStyle: GoogleFonts.manrope(
                                color: context.secondaryText,
                              ),
                              filled: true,
                              fillColor: context.isDarkMode ? context.surfaceColor : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFFF5F26),
                                  width: 2,
                                ),
                              ),
                            ),
                            style: GoogleFonts.manrope(
                              color: context.primaryText,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context).text('contact.message_required');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          // Send Message Button
                          Container(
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
                                  color: const Color(0xFFFF5F26)
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _handleSendMessage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.send,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    AppLocalizations.of(context).text('contact.send'),
                                    style: GoogleFonts.manrope(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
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
            ),

            // Emergency Alert Box
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? const Color(0xFF7F1D1D).withValues(alpha: 0.6)
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.isDarkMode ? const Color(0xFFFB7185) : Colors.red.shade200,
                    width: 2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_rounded,
                      color: Colors.red.shade700,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context).text('contact.medical_emergency'),
                            style: GoogleFonts.manrope(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: context.isDarkMode ? Colors.white : Colors.red.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                color: context.isDarkMode ? Colors.white : context.primaryText,
                                height: 1.5,
                              ),
                              children: [
                                const TextSpan(
                                  text:
                                      "If you or someone you know is experiencing severe heat-related symptoms (dizziness, confusion, rapid heartbeat), please call emergency services immediately at ",
                                ),
                                TextSpan(
                                  text: '108',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: context.isDarkMode ? Colors.white : Colors.red.shade700,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => _launchPhoneDialer('108'),
                                ),
                                const TextSpan(text: ' or '),
                                TextSpan(
                                  text: '112',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: context.isDarkMode ? Colors.white : Colors.red.shade700,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => _launchPhoneDialer('112'),
                                ),
                                const TextSpan(
                                  text:
                                      ". Do not wait for a response to your contact form.",
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required String label,
    required String value,
    required Color valueColor,
    bool isMultiline = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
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
                    label,
                    style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.secondaryText,
                    letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  isMultiline
                      ? Text(
                          value,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: valueColor,
                            height: 1.5,
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Text(
                                value,
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: valueColor,
                                ),
                              ),
                            ),
                            if (onTap != null)
                              Icon(
                                icon == Icons.email_outlined
                                    ? Icons.copy_outlined
                                    : Icons.phone,
                                size: 18,
                                color: Constants.accentOrange,
                              ),
                          ],
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
