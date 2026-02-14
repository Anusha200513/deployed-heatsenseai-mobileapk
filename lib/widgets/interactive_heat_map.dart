import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../config/constants.dart';
import '../models/models.dart';
import '../services/heatmap_service.dart';
import '../localization/app_localizations.dart';

/// Interactive Heat Map using flutter_map
/// 
/// EXACT MATCH with React web app:
/// - Fetches bulk data from heatmap_service.dart
/// - Circle markers for each city
/// - Radius (8-20px) scales based on temperature
/// - Color (Blue to Dark Red) scales based on temperature thresholds
/// - Tap to show popup with City, Temp, and Risk Level
class InteractiveHeatMap extends StatefulWidget {
  final double? initialLat;
  final double? initialLon;

  const InteractiveHeatMap({
    super.key,
    this.initialLat,
    this.initialLon,
  });

  @override
  State<InteractiveHeatMap> createState() => _InteractiveHeatMapState();
}

class _InteractiveHeatMapState extends State<InteractiveHeatMap> {
  List<CityWeather> _cities = [];
  bool _isLoading = true;
  String? _error;
  CityWeather? _selectedCity;
  final MapController _mapController = MapController();
  bool _isInteractive = false;

  // India center coordinates
  static const LatLng _indiaCenter = LatLng(22.5, 78.5);
  static const double _initialZoom = 4.5;

  @override
  void initState() {
    super.initState();
    _loadHeatmapData();
  }

  Future<void> _loadHeatmapData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await HeatmapService.fetchBulkHeatMapData();
    
    result.when(
      success: (cities) {
        setState(() {
          _cities = cities;
          _isLoading = false;
        });
      },
      failure: (error) {
        setState(() {
          _error = error.message;
          _isLoading = false;
        });
      },
    );
  }

  /// Get circle radius based on temperature (8-20px)
  /// React app thresholds: <30°C = small, 30-35 = medium, 35-40 = large, >40 = extra large
  double _getRadius(int temp) {
    if (temp >= 45) return 20;
    if (temp >= 40) return 16;
    if (temp >= 35) return 12;
    if (temp >= 30) return 9;
    return 7;
  }

  /// Get color based on temperature thresholds
  /// Mobile spec:
  /// <25°C: Normal (Blue)
  /// 25–30°C: Warm (Yellow)
  /// 30–35°C: Moderate (Orange)
  /// 35–40°C: High (Dark Orange)
  /// >40°C: Very High (Red)
  /// ≥45°C: Extreme (Dark Red)
  Color _getColor(int temp) {
    if (temp >= 45) return const Color(0xFF8B0000); // Dark Red - Extreme
    if (temp > 40) return const Color(0xFFDC2626); // Red - Very High
    if (temp >= 35) return const Color(0xFFF97316); // Dark Orange - High
    if (temp >= 30) return const Color(0xFFFBBF24); // Orange - Moderate
    if (temp >= 25) return const Color(0xFFFFE066); // Yellow - Warm
    return const Color(0xFF3B82F6); // Blue - Normal
  }

  /// Get risk level string based on temperature
  String _getRiskLevel(int temp) {
    if (temp >= 45) return 'Extreme';
    if (temp > 40) return 'Very High';
    if (temp >= 35) return 'High';
    if (temp >= 30) return 'Moderate';
    if (temp >= 25) return 'Warm';
    return 'Normal';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Map
            if (_isLoading)
              _buildLoadingState()
            else if (_error != null)
              _buildErrorState()
            else
              IgnorePointer(
                ignoring: !_isInteractive,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: widget.initialLat != null && widget.initialLon != null
                        ? LatLng(widget.initialLat!, widget.initialLon!)
                        : _indiaCenter,
                    initialZoom: _initialZoom,
                    minZoom: 3,
                    maxZoom: 10,
                    onTap: (_, __) {
                      setState(() => _selectedCity = null);
                    },
                  ),
                  children: [
                    // OpenStreetMap tiles (free, no API key required)
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.heatsense.ai',
                      maxZoom: 19,
                    ),
                    // City markers
                    MarkerLayer(
                      markers: _cities.map((city) => _buildCityMarker(city)).toList(),
                    ),
                  ],
                ),
              ),

            // Header chip
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context).text('heatmap.title'),
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Constants.primaryText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context).text('heatmap.cities', params: {'count': _cities.length.toString()}),
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        color: Constants.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Legend
            Positioned(
              right: 12,
              bottom: 70,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).text('heatmap.legend'),
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Constants.primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildLegendItem(AppLocalizations.of(context).text('heatmap.extreme'), const Color(0xFF8B0000)),
                    const SizedBox(height: 4),
                    _buildLegendItem(AppLocalizations.of(context).text('heatmap.very_high'), const Color(0xFFDC2626)),
                    const SizedBox(height: 4),
                    _buildLegendItem(AppLocalizations.of(context).text('heatmap.high'), const Color(0xFFF97316)),
                    const SizedBox(height: 4),
                    _buildLegendItem(AppLocalizations.of(context).text('heatmap.moderate'), const Color(0xFFFBBF24)),
                    const SizedBox(height: 4),
                    _buildLegendItem(AppLocalizations.of(context).text('heatmap.warm'), const Color(0xFFFFE066)),
                    const SizedBox(height: 4),
                    _buildLegendItem(AppLocalizations.of(context).text('heatmap.normal'), const Color(0xFF3B82F6)),
                  ],
                ),
              ),
            ),

            // Selected city popup
            if (_selectedCity != null)
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: _buildCityPopup(_selectedCity!),
              ),

            // Tap-to-activate overlay to avoid scroll traps
            if (!_isInteractive)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isInteractive = true;
                    });
                  },
                  child: Container(
                    color: Colors.transparent,
                    alignment: Alignment.bottomCenter,
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        AppLocalizations.of(context).text('heatmap.tap_to_explore'),
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .scale(
          begin: const Offset(0.98, 0.98),
          end: const Offset(1, 1),
          duration: 400.ms,
        );
  }

  Marker _buildCityMarker(CityWeather city) {
    final radius = _getRadius(city.temp);
    final color = _getColor(city.temp);
    final isSelected = _selectedCity?.name == city.name;

    return Marker(
      point: LatLng(city.lat, city.lon),
      width: radius * 2 + 4,
      height: radius * 2 + 4,
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedCity = city);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isSelected ? radius * 2.5 : radius * 2,
          height: isSelected ? radius * 2.5 : radius * 2,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.7),
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? Colors.white : color,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: isSelected ? 12 : 6,
                spreadRadius: isSelected ? 2 : 0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityPopup(CityWeather city) {
    final color = _getColor(city.temp);
    final riskLevel = _getRiskLevel(city.temp);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${city.temp}°',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  city.name,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A2342),
                  ),
                ),
                if (city.state != null)
                  Text(
                    city.state!,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              AppLocalizations.of(context).text('heatmap.risk', params: {'level': riskLevel}),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _selectedCity = null),
            child: const Icon(
              Icons.close_rounded,
              size: 20,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 200.ms)
        .slideY(begin: 0.2, end: 0, duration: 200.ms);
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Container(
      color: const Color(0xFFF3F4F6),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF97316)),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).text('heatmap.loading'),
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      color: const Color(0xFFF3F4F6),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).text('heatmap.error'),
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A2342),
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _loadHeatmapData,
              child: Text(
                AppLocalizations.of(context).text('heatmap.retry'),
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  color: const Color(0xFFF97316),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


