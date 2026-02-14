import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constants.dart';
import '../models/models.dart';
import '../localization/app_localizations.dart';
import '../utils/utils.dart';

/// Premium 12-Hour Temperature Trend Graph using FL Chart
/// 
/// EXACT MATCH with React web app:
/// - Uses first 4 data points (3-hour intervals)
/// - Orange (#f97316) gradient fill
/// - Dots on data points
/// - Custom tooltip on tap
class HourTrendGraph extends StatefulWidget {
  final List<GraphDataPoint> forecastData;

  const HourTrendGraph({
    super.key,
    required this.forecastData,
  });

  @override
  State<HourTrendGraph> createState() => _HourTrendGraphState();
}

class _HourTrendGraphState extends State<HourTrendGraph> {
  int? _touchedIndex;

  // React app color
  static const Color _orangeColor = Color(0xFFF97316);
  static const Color _orangeLight = Color(0xFFFB923C);

  List<FlSpot> get _spots {
    // Use first 4 data points (3-hour intervals) to match React
    if (widget.forecastData.isEmpty) {
      return const [
        FlSpot(0, 38),
        FlSpot(1, 42),
        FlSpot(2, 40),
        FlSpot(3, 36),
      ];
    }

    final data = widget.forecastData.take(4).toList();
    return List.generate(data.length, (index) {
      return FlSpot(index.toDouble(), data[index].temp.toDouble());
    });
  }

  List<String> get _timeLabels {
    if (widget.forecastData.isEmpty) {
      return ['Now', '+3h', '+6h', '+9h'];
    }
    return widget.forecastData.take(4).map((f) => f.time).toList();
  }

  double get _minY {
    final temps = _spots.map((s) => s.y).toList();
    return (temps.reduce((a, b) => a < b ? a : b) - 3).floorToDouble();
  }

  double get _maxY {
    final temps = _spots.map((s) => s.y).toList();
    return (temps.reduce((a, b) => a > b ? a : b) + 3).ceilToDouble();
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
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header - matches React styling
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_orangeColor, _orangeLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.trending_up_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).text('weather_graph.title'),
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context).text('weather_graph.subtitle'),
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: context.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Live indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppLocalizations.of(context).text('weather_graph.live'),
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF10B981),
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // FL Chart - Area chart with orange gradient
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: context.isDarkMode 
                          ? Colors.white.withValues(alpha: 0.1)
                          : const Color(0xFFF3F4F6),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 5,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            '${value.toInt()}°',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: context.secondaryText,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= _timeLabels.length) {
                          return const SizedBox.shrink();
                        }
                        final isActive = index == _touchedIndex || (_touchedIndex == null && index == 0);
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _timeLabels[index],
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: isActive ? _orangeColor : context.secondaryText,
                              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (_spots.length - 1).toDouble(),
                minY: _minY,
                maxY: _maxY,
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (spot) => context.isDarkMode 
                        ? const Color(0xFF1A2342)
                        : const Color(0xFF1A2342),
                    tooltipRoundedRadius: 16,
                    tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    tooltipMargin: 16,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final time = index < _timeLabels.length ? _timeLabels[index] : '';
                        final t = AppLocalizations.of(context);
                        return LineTooltipItem(
                          '${t.text('weather_graph.feels_like')} ${spot.y.toInt()}°C',
                          GoogleFonts.manrope(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                          children: [
                            TextSpan(
                              text: '\n$time',
                              style: GoogleFonts.manrope(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                  handleBuiltInTouches: true,
                  touchCallback: (event, response) {
                    setState(() {
                      if (response?.lineBarSpots != null &&
                          response!.lineBarSpots!.isNotEmpty) {
                        _touchedIndex = response.lineBarSpots!.first.x.toInt();
                      } else {
                        _touchedIndex = null;
                      }
                    });
                  },
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: _spots,
                    isCurved: true,
                    curveSmoothness: 0.4,
                    preventCurveOverShooting: true,
                    // Orange gradient matching React (#f97316)
                    gradient: const LinearGradient(
                      colors: [_orangeColor, _orangeLight],
                    ),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    // Dots on data points
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final isActive = index == _touchedIndex || (_touchedIndex == null && index == 0);
                        return FlDotCirclePainter(
                          radius: isActive ? 8 : 5,
                          color: Colors.white,
                          strokeWidth: isActive ? 4 : 3,
                          strokeColor: _orangeColor,
                        );
                      },
                    ),
                    // Orange gradient fill below the line
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          _orangeColor.withValues(alpha: 0.35),
                          _orangeColor.withValues(alpha: 0.1),
                          _orangeColor.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms, delay: 200.ms)
              .scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1, 1),
                duration: 500.ms,
                curve: Curves.easeOut,
              ),
        ],
      ),
    );
  }
}
