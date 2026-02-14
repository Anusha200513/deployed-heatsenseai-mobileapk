import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../models/models.dart';
import '../services/ai_service.dart';
import '../localization/app_localizations.dart';
import '../providers/locale_provider.dart';

/// "Today's Advisories" card
///
/// Shows 3 Do's and 3 Don'ts, personalized using Groq AI (via AIService).
class TodaysAdvisoriesCard extends StatefulWidget {
  final UserProfile? profile;
  final CurrentWeather? weather;
  final RiskResult? riskResult;
  final String? cityName;

  const TodaysAdvisoriesCard({
    super.key,
    required this.profile,
    required this.weather,
    required this.riskResult,
    this.cityName,
  });

  @override
  State<TodaysAdvisoriesCard> createState() => _TodaysAdvisoriesCardState();
}

class _TodaysAdvisoriesCardState extends State<TodaysAdvisoriesCard> {
  bool _isLoading = true;
  List<String> _dos = const [];
  List<String> _donts = const [];
  String? _lastLanguageCode;

  @override
  void initState() {
    super.initState();
    // Initialize language code from provider if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
          _lastLanguageCode = localeProvider.locale.languageCode;
        } catch (e) {
          _lastLanguageCode = 'en';
        }
      }
    });
    _loadAdvisories();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if language changed and reload if needed
    if (!mounted) return;
    
    try {
      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final currentLanguageCode = localeProvider.locale.languageCode;
      
      // Initialize on first call
      if (_lastLanguageCode == null) {
        _lastLanguageCode = currentLanguageCode;
        return;
      }
      
      if (_lastLanguageCode != currentLanguageCode) {
        // Language changed, reload advisories with force refresh
        debugPrint('🔄 TodaysAdvisoriesCard: Language changed from $_lastLanguageCode to $currentLanguageCode, reloading...');
        _loadAdvisories();
      }
      _lastLanguageCode = currentLanguageCode;
    } catch (e) {
      // Provider not available yet, will be set on next call
      debugPrint('⚠️ TodaysAdvisoriesCard: LocaleProvider not available: $e');
    }
  }

  @override
  void didUpdateWidget(TodaysAdvisoriesCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.profile?.id != widget.profile?.id ||
        oldWidget.weather?.temp != widget.weather?.temp ||
        oldWidget.riskResult?.score != widget.riskResult?.score) {
      _loadAdvisories();
    }
  }

  Future<void> _loadAdvisories() async {
    final profile = widget.profile;
    final weather = widget.weather;
    final risk = widget.riskResult;

    if (profile == null || weather == null || risk == null) {
      setState(() {
        _isLoading = false;
        _dos = const [];
        _donts = const [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Get current language from LocaleProvider
      String languageCode = 'en';
      if (mounted) {
        try {
          final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
          languageCode = localeProvider.locale.languageCode;
        } catch (e) {
          debugPrint('⚠️ TodaysAdvisoriesCard: Could not get locale, using en: $e');
        }
      }

      // Use existing AI advisory pipeline (Groq + fallback)
      // Force refresh if language changed to bypass cache and get correct language
      final languageChanged = _lastLanguageCode != null && _lastLanguageCode != languageCode;
      if (languageChanged) {
        debugPrint('🔄 TodaysAdvisoriesCard: Language changed, forcing refresh. Old: $_lastLanguageCode, New: $languageCode');
      }
      
      final result = await AIService.getHeatAdvisory(
        profile: profile,
        weather: weather,
        riskScore: risk,
        language: languageCode,
        forceRefresh: languageChanged,
      );

      result.when(
        success: (advisory) {
          if (!mounted) return;
          final enriched = _buildPersonalizedLists(
            advisory: advisory,
            profile: profile,
            risk: risk,
            city: widget.cityName,
            languageCode: languageCode,
          );

          if (!mounted) return;
          setState(() {
            _dos = enriched.$1;
            _donts = enriched.$2;
            _isLoading = false;
            _lastLanguageCode = languageCode; // Update after successful load
          });
        },
        failure: (_) {
          setState(() {
            _isLoading = false;
            _dos = const [];
            _donts = const [];
          });
        },
      );
    } catch (e) {
      debugPrint('❌ TodaysAdvisoriesCard: Error loading advisories: $e');
      setState(() {
        _isLoading = false;
        _dos = const [];
        _donts = const [];
      });
    }
  }

  /// Build personalized Do / Don't lists using AI output + deterministic rules
  ///
  /// Returns a Dart record: (dos, donts)
  (List<String>, List<String>) _buildPersonalizedLists({
    required HeatAdvisory advisory,
    required UserProfile profile,
    required RiskResult risk,
    String? city,
    required String languageCode,
  }) {
    // Get localization - use context if available, otherwise create from language code
    AppLocalizations t;
    if (mounted) {
      try {
        t = AppLocalizations.of(context);
      } catch (e) {
        t = AppLocalizations(Locale(languageCode));
      }
    } else {
      t = AppLocalizations(Locale(languageCode));
    }
    
    final List<String> dos = List<String>.from(advisory.dos);
    final List<String> donts = List<String>.from(advisory.donts);

    String norm(String? v) => (v ?? '').trim().toLowerCase();

    final occ = norm(profile.occupation);
    final housing = norm(profile.housingType);
    final age = profile.age ?? 0;
    final riskLevel = risk.level;

    // Outdoor worker specific tips
    if (occ.contains('outdoor') || occ.contains('delivery') || occ.contains('construction')) {
      _prependIfMissing(
        dos,
        t.text('advisories.outdoor_worker_do'),
      );
      _prependIfMissing(
        donts,
        t.text('advisories.outdoor_worker_dont'),
      );
    }

    // Tin / metal sheet housing
    if (housing == 'tin_sheet') {
      _prependIfMissing(
        dos,
        t.text('advisories.tin_roof_do'),
      );
    }

    // Seniors
    if (age > 60) {
      _prependIfMissing(
        dos,
        t.text('advisories.senior_do'),
      );
    }

    // Critical risk – prioritize immediate safety
    if (riskLevel == RiskLevel.critical) {
      _prependIfMissing(
        dos,
        t.text('advisories.critical_do'),
      );
      _prependIfMissing(
        donts,
        t.text('advisories.critical_dont'),
      );
    }

    // Optional city context (light touch)
    if (city != null && city.trim().isNotEmpty) {
      _appendIfMissing(
        dos,
        t.text('advisories.city_context', params: {'city': city}),
      );
    }

    // Ensure we only show top 3 of each, preserving priority
    final topDos = dos.where((e) => e.trim().isNotEmpty).take(3).toList();

    // Clean up phrasing for Don'ts: column already implies negation,
    // so we strip leading "Avoid", "Do not", "Don't" etc.
    final cleanedDonts = donts
        .where((e) => e.trim().isNotEmpty)
        .map(_normalizeDontText)
        .toList();
    final topDonts = cleanedDonts.take(3).toList();

    return (topDos, topDonts);
  }

  void _prependIfMissing(List<String> list, String value) {
    if (!list.any((e) => e.toLowerCase() == value.toLowerCase())) {
      list.insert(0, value);
    }
  }

  void _appendIfMissing(List<String> list, String value) {
    if (!list.any((e) => e.toLowerCase() == value.toLowerCase())) {
      list.add(value);
    }
  }

  /// Normalize Don'ts text so it doesn't redundantly say "Avoid" / "Do not" / "Don't"
  /// because the column itself is labeled "Don'ts".
  String _normalizeDontText(String text) {
    var t = text.trim();

    // Remove leading bullet characters
    t = t.replaceFirst(RegExp(r'^[-•]\s*'), '');

    final lower = t.toLowerCase();
    const prefixes = ['do not ', "don't ", 'avoid '];
    for (final prefix in prefixes) {
      if (lower.startsWith(prefix)) {
        t = t.substring(prefix.length).trimLeft();
        break;
      }
    }

    // Capitalize first letter for readability
    if (t.isNotEmpty) {
      t = t[0].toUpperCase() + t.substring(1);
    }

    return t;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: _isLoading
              ? _buildLoading()
              : _dos.isEmpty && _donts.isEmpty
                  ? _buildEmptyState()
                  : _buildContent(),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: 350.ms, curve: Curves.easeOut)
        .slideY(begin: 0.1, end: 0, duration: 600.ms, delay: 350.ms, curve: Curves.easeOut);
  }

  Widget _buildLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).text('advisories.title'),
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Constants.primaryText,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
        )
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1200.ms, color: Colors.white.withValues(alpha: 0.6)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).text('advisories.title'),
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Constants.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).text('advisories.empty'),
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Constants.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final dos = _dos;
    final donts = _donts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).text('advisories.title'),
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Constants.primaryText,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Do's column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF16A34A),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context).text('advisories.dos'),
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...dos.mapIndexed((index, item) {
                    return _buildBulletItem(
                      text: item,
                      color: const Color(0xFF16A34A),
                      index: index,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(width: 20),
            // Don'ts column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFDC2626),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context).text('advisories.donts'),
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB91C1C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...donts.mapIndexed((index, item) {
                    return _buildBulletItem(
                      text: item,
                      color: const Color(0xFFDC2626),
                      index: index,
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBulletItem({
    required String text,
    required Color color,
    required int index,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Constants.primaryText,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms, delay: (120 * index).ms)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: 300.ms,
          curve: Curves.easeOut,
        );
  }
}

extension _IndexedMap<E> on Iterable<E> {
  Iterable<T> mapIndexed<T>(T Function(int index, E value) transform) sync* {
    var index = 0;
    for (final value in this) {
      yield transform(index, value);
      index++;
    }
  }
}


