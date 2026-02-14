import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../localization/app_localizations.dart';
import '../utils/utils.dart';

/// Emergency Contacts Card
/// 
/// Displays 4 emergency contact numbers in horizontal rows:
/// - Emergency: 112
/// - Ambulance: 108
/// - Disaster Helpline: 1077
/// - Health Helpline: 104
/// 
/// Each row is tappable and launches the phone dialer.
class EmergencyContactsCard extends StatelessWidget {
  const EmergencyContactsCard({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        throw 'Could not launch $phoneNumber';
      }
    } catch (e) {
      debugPrint('Error launching phone call: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.35 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            AppLocalizations.of(context).text('emergency.contacts_title'),
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 20),

          // Contact rows
          _buildContactRow(
            context: context,
            label: AppLocalizations.of(context).text('emergency.emergency'),
            number: '112',
            index: 0,
            onTap: () => _makePhoneCall('112'),
          ),
          const SizedBox(height: 12),
          _buildContactRow(
            context: context,
            label: AppLocalizations.of(context).text('emergency.ambulance'),
            number: '108',
            index: 1,
            onTap: () => _makePhoneCall('108'),
          ),
          const SizedBox(height: 12),
          _buildContactRow(
            context: context,
            label: AppLocalizations.of(context).text('emergency.disaster_helpline'),
            number: '1077',
            index: 2,
            onTap: () => _makePhoneCall('1077'),
          ),
          const SizedBox(height: 12),
          _buildContactRow(
            context: context,
            label: AppLocalizations.of(context).text('emergency.health_helpline'),
            number: '104',
            index: 3,
            onTap: () => _makePhoneCall('104'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required BuildContext context,
    required String label,
    required String number,
    required int index,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: context.isDarkMode ? context.surfaceColor : Constants.primaryBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.isDarkMode
                  ? Colors.grey.shade700
                  : Colors.grey.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Label and number
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      number,
                      style: GoogleFonts.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: context.accentOrange,
                      ),
                    ),
                  ],
                ),
              ),
              // Call icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.accentOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.phone,
                  color: context.accentOrange,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      )
          .animate()
          .fadeIn(
            duration: 300.ms,
            delay: (index * 50).ms,
          )
          .slideX(
            begin: 0.1,
            end: 0,
            duration: 300.ms,
            delay: (index * 50).ms,
            curve: Curves.easeOut,
          ),
    );
  }
}

