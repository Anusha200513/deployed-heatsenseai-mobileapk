import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../config/constants.dart';
import '../localization/app_localizations.dart';

/// Personalized Risk Score Card with animated circular progress ring
/// 
/// Displays:
/// - Risk Level above the ring
/// - Circular progress ring (0-100%)
/// - Score inside ring (e.g., "30/100")
/// - Dynamic coloring based on score ranges
class RiskScoreCard extends StatefulWidget {
  final RiskResult? riskResult;

  const RiskScoreCard({
    super.key,
    required this.riskResult,
  });

  @override
  State<RiskScoreCard> createState() => _RiskScoreCardState();
}

class _RiskScoreCardState extends State<RiskScoreCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ringController;
  late Animation<double> _ringAnimation;

  @override
  void initState() {
    super.initState();
    
    // Animation controller for ring sweep
    _ringController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Ring animation from 0 to current score
    _ringAnimation = Tween<double>(
      begin: 0.0,
      end: widget.riskResult?.score.toDouble() ?? 0.0,
    ).animate(CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeOutCubic,
    ));

    // Start animation when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.riskResult != null) {
        _ringController.forward();
      }
    });
  }

  @override
  void didUpdateWidget(RiskScoreCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Restart animation if risk result changed
    if (oldWidget.riskResult?.score != widget.riskResult?.score) {
      _ringAnimation = Tween<double>(
        begin: 0.0,
        end: widget.riskResult?.score.toDouble() ?? 0.0,
      ).animate(CurvedAnimation(
        parent: _ringController,
        curve: Curves.easeOutCubic,
      ));
      _ringController.reset();
      _ringController.forward();
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  /// Get ring color based on score ranges (user's specification)
  /// 0-30: Green, 31-60: Yellow, 61-85: Orange, 86-100: Red
  Color _getRingColor(int score) {
    if (score <= 30) {
      return Constants.lowRiskColor; // Green
    } else if (score <= 60) {
      return Constants.mediumRiskColor; // Yellow/Amber
    } else if (score <= 85) {
      return Constants.highRiskColor; // Orange
    } else {
      return Constants.criticalRiskColor; // Red
    }
  }

  @override
  Widget build(BuildContext context) {
    final riskResult = widget.riskResult;
    
    if (riskResult == null) {
      return const SizedBox.shrink();
    }

    final score = riskResult.score;
    final level = riskResult.level;
    final ringColor = _getRingColor(score);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.9),
                Colors.white.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: ringColor.withValues(alpha: 0.1),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Risk Level Label (above ring)
              Builder(
                builder: (context) {
                  final t = AppLocalizations.of(context);
                  String levelKey;
                  switch (level) {
                    case RiskLevel.low:
                      levelKey = 'low_risk';
                      break;
                    case RiskLevel.medium:
                      levelKey = 'medium_risk';
                      break;
                    case RiskLevel.high:
                      levelKey = 'high_risk';
                      break;
                    case RiskLevel.critical:
                      levelKey = 'critical_risk';
                      break;
                  }
                  final label =
                      '${t.text('risk_level')}: ${t.text(levelKey)}';

                  return Text(
                    label,
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: ringColor,
                      letterSpacing: 0.5,
                    ),
                  );
                },
              )
                  .animate()
                  .fadeIn(
                    duration: 600.ms,
                    delay: 1200.ms, // Start after ring animation
                    curve: Curves.easeOut,
                  )
                  .slideY(
                    begin: -0.2,
                    end: 0,
                    duration: 600.ms,
                    delay: 1200.ms,
                    curve: Curves.easeOut,
                  ),
              const SizedBox(height: 24),
          
          // Circular Progress Ring
          AnimatedBuilder(
            animation: _ringAnimation,
            builder: (context, child) {
              final animatedProgress = _ringAnimation.value / 100.0;
              
              return SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background ring (unfilled portion) with glassmorphism
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.withValues(alpha: 0.05),
                      ),
                      child: SizedBox(
                        width: 180,
                        height: 180,
                        child: CircularProgressIndicator(
                          value: 1.0,
                          strokeWidth: 16,
                          backgroundColor: Colors.grey.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.grey.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                    ),
                    
                    // Animated progress ring with glow effect
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: ringColor.withValues(alpha: 0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: 180,
                        height: 180,
                        child: CircularProgressIndicator(
                          value: animatedProgress,
                          strokeWidth: 16,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                        ),
                      ),
                    ),
                    
                    // Score text inside ring
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$score',
                          style: GoogleFonts.manrope(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: Constants.primaryText,
                            height: 1.0,
                          ),
                        ),
                        Text(
                          '/100',
                          style: GoogleFonts.manrope(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Constants.secondaryText,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOut)
        .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }
}

