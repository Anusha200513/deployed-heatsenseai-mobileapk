import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/cooling_center_service.dart';
import '../utils/utils.dart';
import '../widgets/app_drawer.dart';
import '../localization/app_localizations.dart';
import 'main_dashboard_screen.dart';
import 'advisory_screen.dart';
import 'setting.dart';

class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});

  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> with WidgetsBindingObserver {
  int _selectedIndex = 2;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Video player
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _isVideoInitialized = false;
  
  // Map
  final MapController _mapController = MapController();
  List<CoolingCenter> _coolingCenters = [];
  bool _isLoadingCenters = false;
  CoolingCenter? _selectedCenter;
  LatLng? _userLocation;
  final TextEditingController _citySearchController = TextEditingController();
  bool _isSearchingByCity = false;
  String? _locationError;
  
  // Request throttling to prevent rapid API calls
  Timer? _searchDebounceTimer;
  DateTime? _lastRequestTime;
  static const Duration _minRequestInterval = Duration(seconds: 2);
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
    _loadUserLocationAndCenters();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _videoController.pause();
    }
  }
  
  void _initializeVideo() {
    _videoController = VideoPlayerController.asset(
      // Keep in sync with pubspec.yaml assets list
      'assets/videos/heatstroke_safety_guide.mp4',
    );
    
    _videoController.initialize().then((_) {
      _chewieController = ChewieController(
        videoPlayerController: _videoController,
        aspectRatio: 16 / 9,
        autoPlay: false,
        looping: false,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: Constants.accentOrange,
          handleColor: Constants.accentOrange,
          backgroundColor: Colors.grey[300]!,
          bufferedColor: Colors.grey[200]!,
        ),
        placeholder: Container(
          color: Colors.black,
          child: Center(
            child: CircularProgressIndicator(
              color: Constants.accentOrange,
            ),
          ),
        ),
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context).text('safety.video_error'),
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        },
      );
      
      setState(() {
        _isVideoInitialized = true;
      });
    }).catchError((error) {
      print('Error initializing video: $error');
    });
  }
  
  Future<void> _loadUserLocationAndCenters() async {
    final weatherProvider = context.read<WeatherProvider>();
    final lat = weatherProvider.lat;
    final lon = weatherProvider.lon;
    
    if (lat == null || lon == null) {
      // No location available – likely permission not granted
      setState(() {
        _userLocation = null;
        _coolingCenters = [];
        _isLoadingCenters = false;
        _locationError =
            AppLocalizations.of(context).text('safety.location_permission');
      });
      return;
    }

    setState(() {
      _userLocation = LatLng(lat, lon);
      _isLoadingCenters = true;
      _selectedCenter = null;
    });
    
    final result = await CoolingCenterService.findNearbyCoolingCenters(
      lat,
      lon,
      radiusMeters: 5000,
    );
    
    result.when(
      success: (centers) {
        setState(() {
          _coolingCenters = centers;
          _isLoadingCenters = false;
          _locationError = centers.isEmpty
              ? 'No cooling centers detected near your current location.'
              : null;
        });
        
        // Center map on user location
        if (_userLocation != null) {
          _mapController.move(_userLocation!, 13.0);
        }
      },
      failure: (error) {
        setState(() {
          _isLoadingCenters = false;
          _coolingCenters = [];
          _locationError = error.message;
        });
      },
    );
  }
  
  Future<void> _openDirections(CoolingCenter center) async {
    final userLat = _userLocation?.latitude;
    final userLon = _userLocation?.longitude;
    final result = await CoolingCenterService.openGoogleMapsDirections(
      center.lat,
      center.lon,
      userLat: userLat,
      userLon: userLon,
      destinationName: center.name,
    );

    result.when(
      success: (_) {},
      failure: (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Constants.accentOrange,
          ),
        );
      },
    );
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoController.pause();
    _videoController.dispose();
    _chewieController?.dispose();
    _mapController.dispose();
    _citySearchController.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: context.primaryBackground,
      drawer: const AppDrawer(),
      body: SafeArea(
            child: Column(
              children: [
            // Header with Logo and Hamburger Menu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  // Left: Logo
                    Row(
                      children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 40,
                        height: 40,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: context.accentOrange,
                              shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.wb_sunny,
                            color: Colors.white,
                              size: 24,
                          ),
                          );
                        },
                        ),
                      const SizedBox(width: 12),
                        Text(
                          'HeatSense AI',
                        style: GoogleFonts.manrope(
                            fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: context.primaryText,
                          ),
                        ),
                      ],
                    ),
                  // Right: Hamburger Menu
                  IconButton(
                    icon: Icon(
                      Icons.menu,
                      color: context.primaryText,
                      size: 24,
                    ),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  ],
                ),
            ),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      
                      // Page Title
                Text(
                        AppLocalizations.of(context)
                            .text('safety.safety_guide_title'),
                        style: GoogleFonts.manrope(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                          color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                        AppLocalizations.of(context)
                            .text('safety.safety_guide_subtitle'),
                        style: GoogleFonts.manrope(
                    fontSize: 16,
                          color: context.secondaryText,
                  ),
                ),
                const SizedBox(height: 24),

                      // Video Player Section
                      SizedBox(
                  width: double.infinity,
                        height: 220,
                        child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                        child: Container(
                              color: Colors.black,
                              child: _isVideoInitialized && _chewieController != null
                                  ? Chewie(controller: _chewieController!)
                                  : Center(
                                      child: CircularProgressIndicator(
                                        color: context.accentOrange,
                            ),
                          ),
                        ),
                      ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)
                                  .text('safety.medical_emergency_header'),
                              style: GoogleFonts.manrope(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: context.primaryText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context)
                                  .text('safety.video_description'),
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                color: context.secondaryText,
                                height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                      // Heat-Related Illnesses Section
                Text(
                        AppLocalizations.of(context)
                            .text('safety.heat_illnesses'),
                        style: GoogleFonts.manrope(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 16),
                      Column(
                    children: [
                          _buildIllnessTile(
                            title: AppLocalizations.of(context)
                                .text('safety.illness_exhaustion_title'),
                            symptoms: AppLocalizations.of(context).text(
                                'safety.illness_exhaustion_symptoms'),
                            whatToDo: AppLocalizations.of(context)
                                .text('safety.illness_exhaustion_what_to_do'),
                          ),
                          _buildIllnessTile(
                            title: AppLocalizations.of(context)
                                .text('safety.illness_cramps_title'),
                            symptoms: AppLocalizations.of(context)
                                .text('safety.illness_cramps_symptoms'),
                            whatToDo: AppLocalizations.of(context)
                                .text('safety.illness_cramps_what_to_do'),
                          ),
                          _buildIllnessTile(
                            title: AppLocalizations.of(context)
                                .text('safety.illness_sunburn_title'),
                            symptoms: AppLocalizations.of(context)
                                .text('safety.illness_sunburn_symptoms'),
                            whatToDo: AppLocalizations.of(context)
                                .text('safety.illness_sunburn_what_to_do'),
                          ),
                          _buildIllnessTile(
                            title: AppLocalizations.of(context)
                                .text('safety.illness_rash_title'),
                            symptoms: AppLocalizations.of(context)
                                .text('safety.illness_rash_symptoms'),
                            whatToDo: AppLocalizations.of(context)
                                .text('safety.illness_rash_what_to_do'),
                      ),
                    ],
                  ),
                      const SizedBox(height: 32),
                      
                      // Community & Emergency Aid Section
                      Text(
                        '🤝 ${AppLocalizations.of(context).text('safety.community_aid_title')}',
                        style: GoogleFonts.manrope(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: context.primaryText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)
                            .text('safety.community_aid_description'),
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          color: context.secondaryText,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Column(
                    children: [
                          _buildCommunityCard(
                            name: 'SEEDS India',
                            tag: AppLocalizations.of(context)
                                .text('safety.tag_ngo'),
                            description: AppLocalizations.of(context)
                                .text('safety.community_seeds_description'),
                            borderColor: const Color(0xFF22C55E),
                            iconColor: const Color(0xFF16A34A),
                            phoneLabel: '+91-11-20904048',
                            phoneNumber: '+911120904048',
                            websiteLabel: AppLocalizations.of(context)
                                .text('safety.website_label'),
                            websiteUrl: 'https://www.seedsindia.org',
                          ),
                          _buildCommunityCard(
                            name: 'Mahila Housing Trust (MHT)',
                            tag: AppLocalizations.of(context)
                                .text('safety.tag_ngo'),
                            description: AppLocalizations.of(context)
                                .text('safety.community_mht_description'),
                            borderColor: const Color(0xFFF97316),
                            iconColor: const Color(0xFFEA580C),
                            phoneLabel: '+91-79-2658-1111',
                            phoneNumber: '+917926581111',
                            websiteLabel: AppLocalizations.of(context)
                                .text('safety.website_label'),
                            websiteUrl: 'https://www.mahilahousingtrust.org',
                          ),
                          _buildCommunityCard(
                            name: 'Eyes on the Canal',
                            tag: AppLocalizations.of(context)
                                .text('safety.tag_community'),
                            description: AppLocalizations.of(context)
                                .text('safety.community_eyes_description'),
                            borderColor: const Color(0xFF3B82F6),
                            iconColor: const Color(0xFF2563EB),
                            websiteLabel: AppLocalizations.of(context)
                                .text('safety.website_label'),
                            websiteUrl: 'https://eyesonthecanal.wordpress.com/',
                          ),
                          _buildCommunityCard(
                            name: 'TNDMA (Govt of TN)',
                            tag: AppLocalizations.of(context)
                                .text('safety.tag_government'),
                            description: AppLocalizations.of(context)
                                .text('safety.community_tndma_description'),
                            borderColor: const Color(0xFFEF4444),
                            iconColor: const Color(0xFFDC2626),
                            // Use action buttons row for helplines
                            extraActions: [
                              _buildHelplineButton(
                                label: AppLocalizations.of(context)
                                    .text('safety.helpline_disaster_1077'),
                                icon: Icons.warning_amber_rounded,
                                background: const Color(0xFFEF4444),
                                onTap: () => _launchPhone('1077'),
                              ),
                              const SizedBox(width: 12),
                              _buildHelplineButton(
                                label: AppLocalizations.of(context)
                                    .text('safety.helpline_ambulance_108'),
                                icon: Icons.local_hospital_rounded,
                                background: const Color(0xFFDC2626),
                                onTap: () => _launchPhone('108'),
                              ),
                              const SizedBox(width: 12),
                              _buildHelplineButton(
                                label: AppLocalizations.of(context)
                                    .text('safety.helpline_health_104'),
                                icon: Icons.health_and_safety_rounded,
                                background: const Color(0xFFB91C1C),
                                onTap: () => _launchPhone('104'),
                              ),
                            ],
                      ),
                    ],
                  ),
                      
                const SizedBox(height: 32),

                      // Cooling Centers Map Section
                Text(
                        AppLocalizations.of(context)
                            .text('safety.cooling_centers_title'),
                        style: GoogleFonts.manrope(
                    fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                        AppLocalizations.of(context)
                            .text('safety.cooling_centers_subtitle'),
                        style: GoogleFonts.manrope(
                    fontSize: 14,
                          color: context.secondaryText,
                        ),
                      ),
                const SizedBox(height: 16),
                Container(
                        height: 300,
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
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: _userLocation != null
                              ? Stack(
                    children: [
                                    FlutterMap(
                                      mapController: _mapController,
                                      options: MapOptions(
                                        initialCenter: _userLocation!,
                                        initialZoom: 13.0,
                                        minZoom: 10,
                                        maxZoom: 18,
                                      ),
                        children: [
                                        // OpenStreetMap tiles
                                        TileLayer(
                                          urlTemplate:
                                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                          userAgentPackageName:
                                              'com.heatsense.ai',
                                          maxZoom: 19,
                                        ),
                                        // User location marker
                                        MarkerLayer(
                                          markers: [
                                            Marker(
                                              point: _userLocation!,
                                              width: 40,
                                              height: 40,
                                              child: Container(
                                                decoration:
                                                    const BoxDecoration(
                                    color: Colors.red,
                                                  shape: BoxShape.circle,
                                                  border: Border.fromBorderSide(
                                                    BorderSide(
                                                        color: Colors.white,
                                                        width: 3),
                                                  ),
                                                ),
                                  child: const Icon(
                                                  Icons.my_location,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Cooling center markers
                                        MarkerLayer(
                                          markers:
                                              _coolingCenters.map((center) {
                                            return Marker(
                                              point: LatLng(
                                                  center.lat, center.lon),
                                              width: 30,
                                              height: 30,
                                              child: GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    _selectedCenter = center;
                                                  });
                                                },
                                  child: Container(
                                    decoration: BoxDecoration(
                                                    color: Colors.blue,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                                      color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                                  child: const Icon(
                                                    Icons.location_on,
                                                    color: Colors.white,
                                                    size: 20,
                                      ),
                                    ),
                                  ),
                                            );
                                          }).toList(),
                                ),
                              ],
                            ),
                                    if (_isLoadingCenters)
                                      Container(
                                        color: Colors.black
                                            .withValues(alpha: 0.04),
                                        child: Center(
                            child: Column(
                                            mainAxisSize: MainAxisSize.min,
                              children: [
                                              const SizedBox(
                                                width: 28,
                                                height: 28,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.8,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                              Color>(
                                                        Constants
                                                            .accentOrange,
                                                      ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                    Text(
                                                AppLocalizations.of(context).text('safety.loading_centers'),
                                                style: GoogleFonts.manrope(
                                        fontSize: 12,
                                                  color:
                                                      Constants.primaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                              : Center(
                                  child: _locationError != null
                                      ? Padding(
                                          padding:
                                              const EdgeInsets.all(16.0),
                                          child: Text(
                                            _locationError!,
                                            style: GoogleFonts.manrope(
                                              fontSize: 13,
                                              color: Constants.secondaryText,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        )
                                      : CircularProgressIndicator(
                                          color: context.accentOrange,
                                        ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Cooling centers search + list
                      _buildCoolingCentersSearchBar(),
                      if (_locationError != null) ...[
                        const SizedBox(height: 8),
                                    Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE4E6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _locationError!,
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              color: const Color(0xFFB91C1C),
                            ),
                                      ),
                                    ),
                                  ],
                                const SizedBox(height: 12),
                      if (_isLoadingCenters && _coolingCenters.isEmpty)
                                Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.04),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context)
                                .text('safety.cooling_explainer'),
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: Constants.secondaryText,
                              height: 1.5,
                            ),
                          ),
                        )
                      else if (_coolingCenters.isNotEmpty)
                        _buildCoolingCentersList()
                      else if (!_isLoadingCenters && _locationError == null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.06),
                            ),
                                  ),
                                  child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)
                                      .text('safety.no_centers_try_reload'),
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    color: Constants.secondaryText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              TextButton(
                                onPressed: () {
                                  final query =
                                      _citySearchController.text.trim();
                                  if (query.isEmpty) {
                                    _loadUserLocationAndCenters();
                                  } else {
                                    _handleCitySearch();
                                  }
                                },
                                child: Text(
                                  AppLocalizations.of(context)
                                      .text('safety.cooling_reload_button'),
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: context.accentOrange,
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.cardBackground,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            if (index == 0) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const MainDashboardScreen()),
              );
            } else if (index == 1) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AdvisoryScreen()),
              );
            } else if (index == 2) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SafetyScreen()),
              );
            } else if (index == 3) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SettingScreen()),
              );
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: context.cardBackground,
          elevation: 0,
          selectedItemColor: context.accentOrange,
          unselectedItemColor: context.secondaryText,
          selectedLabelStyle: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.manrope(
            fontSize: 12,
          ),
            items: [
            BottomNavigationBarItem(
                icon: const Icon(Icons.home),
                label: AppLocalizations.of(context).text('nav.home'),
            ),
            BottomNavigationBarItem(
                icon: const Icon(Icons.lightbulb_outline),
                label: AppLocalizations.of(context).text('nav.advisory'),
            ),
            BottomNavigationBarItem(
                icon: const Icon(Icons.shield_outlined),
                label: AppLocalizations.of(context).text('nav.safety'),
            ),
            BottomNavigationBarItem(
                icon: const Icon(Icons.settings),
                label: AppLocalizations.of(context).text('nav.settings'),
            ),
          ],
        ),
      ),
    );
  }

  /// Reusable builder for heat-related illness expansion tiles
  Widget _buildIllnessTile({
    required String title,
    required String symptoms,
    required String whatToDo,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.isDarkMode
              ? Colors.grey.shade700
              : Colors.black.withValues(alpha: 0.05),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha: context.isDarkMode ? 0.25 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        // Remove default divider line inside ExpansionTile
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          trailing: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: context.primaryText,
          ),
          children: [
            Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                  AppLocalizations.of(context)
                      .text('safety.symptoms_label'),
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                  symptoms,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: context.secondaryText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                AppLocalizations.of(context)
                    .text('safety.what_to_do_label'),
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  whatToDo,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: context.secondaryText,
                    height: 1.5,
                  ),
              ),
            ],
          ),
          ],
        ),
      ),
    );
  }

  // =========================
  // Community & Emergency Aid
  // =========================

  /// Search + list UI below the cooling centers map
  Widget _buildCoolingCentersSearchBar() {
    return Row(
      children: [
        // City search field
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: context.isDarkMode ? context.surfaceColor : Colors.white,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                      alpha: context.isDarkMode ? 0.25 : 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _citySearchController,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: context.primaryText,
              ),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                hintText: AppLocalizations.of(context)
                    .text('safety.city_search_hint'),
                hintStyle: GoogleFonts.manrope(
                  fontSize: 14,
                  color: context.secondaryText,
                ),
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: context.secondaryText,
                ),
              ),
              onSubmitted: (_) => _handleCitySearch(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Find Centers button
        SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: _isSearchingByCity ? null : _handleCitySearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constants.accentOrange,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isSearchingByCity
                ? Row(
                    mainAxisSize: MainAxisSize.min,
        children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context)
                            .text('safety.searching_label'),
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Text(
                    AppLocalizations.of(context)
                        .text('safety.find_centers_button'),
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoolingCentersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
                children: [
        Text(
          AppLocalizations.of(context).text(
            'safety.cooling_found',
            params: {'count': _coolingCenters.length.toString()},
          ),
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: context.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _coolingCenters.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final center = _coolingCenters[index];
            final isSelected = _selectedCenter?.id == center.id;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedCenter = center;
                });
                _mapController.move(
                  LatLng(center.lat, center.lon),
                  15.0,
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                  color: isSelected
                      ? (context.isDarkMode 
                          ? const Color(0xFF1E3A5F) 
                          : const Color(0xFFF0F9FF))
                      : context.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? (context.isDarkMode 
                            ? const Color(0xFF3B82F6) 
                            : const Color(0xFF0EA5E9))
                        : (context.isDarkMode 
                            ? Colors.grey.shade700 
                            : Colors.black.withValues(alpha: 0.06)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                                center.name,
                                style: GoogleFonts.manrope(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: context.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.isDarkMode 
                                      ? const Color(0xFF1E3A5F) 
                                      : const Color(0xFFE0F2FF),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  center.type,
                                  style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                                    color: context.isDarkMode 
                                        ? const Color(0xFF93C5FD) 
                                        : const Color(0xFF0369A1),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => _openDirections(center),
                          icon: const Icon(
                            Icons.directions_rounded,
                            size: 18,
                          ),
                          label: Text(
                            AppLocalizations.of(context)
                                .text('safety.directions_label'),
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: context.accentOrange,
                          ),
                        ),
                      ],
                    ),
                    if (center.address != null) ...[
                      const SizedBox(height: 8),
                      Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: context.secondaryText,
                          ),
                          const SizedBox(width: 4),
        Expanded(
          child: Text(
                              center.address!,
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: Constants.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.near_me_rounded,
                              size: 14,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDistance(center.distance),
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: Constants.secondaryText,
                              ),
                            ),
                          ],
                        ),
                        if (center.phone != null &&
                            center.phone!.toString().isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.phone_in_talk_rounded,
                                size: 14,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                center.phone!,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: Constants.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        if (center.openingHours != null &&
                            center.openingHours!.toString().isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: context.secondaryText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                center.openingHours!,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: Constants.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        if (center.website != null &&
                            center.website!.toString().isNotEmpty)
                          IconButton(
                            icon: const Icon(
                              Icons.public_rounded,
                              size: 16,
                              color: Color(0xFF2563EB),
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              CoolingCenterService.openWebsite(center.website!);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _formatDistance(int meters) {
    if (meters < 1000) {
      return AppLocalizations.of(context).text(
        'safety.distance_meters',
        params: {'meters': meters.toString()},
      );
    }
    final km = meters / 1000;
    return AppLocalizations.of(context).text(
      'safety.distance_kilometers',
      params: {'km': km.toStringAsFixed(1)},
    );
  }

  Future<void> _handleCitySearch() async {
    final query = _citySearchController.text.trim();
    if (query.isEmpty) return;

    // Cancel any pending debounce timer
    _searchDebounceTimer?.cancel();

    // Throttle: prevent requests if last request was too recent
    final now = DateTime.now();
    if (_lastRequestTime != null &&
        now.difference(_lastRequestTime!) < _minRequestInterval) {
      // Schedule the request after the minimum interval
      _searchDebounceTimer = Timer(
        _minRequestInterval - now.difference(_lastRequestTime!),
        () => _handleCitySearch(),
      );
      return;
    }

    _lastRequestTime = now;

    setState(() {
      _isSearchingByCity = true;
      _locationError = null;
    });

    // Add a small delay to show loading state (better UX)
    await Future.delayed(const Duration(milliseconds: 300));

    final result =
        await CoolingCenterService.searchCoolingCentersByCity(query);

    if (!mounted) return;

    result.when(
      success: (centers) {
        setState(() {
          _coolingCenters = centers;
          _isSearchingByCity = false;
          _selectedCenter = centers.isNotEmpty ? centers.first : null;
          if (centers.isNotEmpty) {
            final first = centers.first;
            _userLocation = LatLng(first.lat, first.lon);
            _mapController.move(_userLocation!, 13.0);
            _locationError = null;
          } else {
            _locationError = AppLocalizations.of(context).text(
              'safety.no_centers_for_city',
              params: {'city': query},
            );
          }
        });
      },
      failure: (error) {
        setState(() {
          _isSearchingByCity = false;
          _locationError = error.message;
        });
      },
    );
  }

  Future<void> _launchPhone(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchWebsite(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email,
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Widget _buildCommunityCard({
    required String name,
    required String tag,
    required String description,
    required Color borderColor,
    required Color iconColor,
    String? phoneLabel,
    String? phoneNumber,
    String? websiteLabel,
    String? websiteUrl,
    String? emailLabel,
    String? emailAddress,
    List<Widget>? extraActions,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDarkMode ? 0.3 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  tag == 'GOVERNMENT'
                      ? Icons.campaign_rounded
                      : tag == 'COMMUNITY'
                          ? Icons.show_chart_rounded
                          : Icons.home_work_rounded,
                  color: iconColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tag,
                      style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: iconColor,
                      ),
                    ),
                    const SizedBox(height: 8),
          Text(
            description,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        color: context.secondaryText,
              height: 1.5,
            ),
          ),
                  ],
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
          if (extraActions != null && extraActions.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: extraActions),
            )
          else
                  Row(
                    children: [
                if (phoneLabel != null && phoneNumber != null)
                  TextButton.icon(
                    onPressed: () => _launchPhone(phoneNumber),
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                    label: Text(
                      phoneLabel,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                                  fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: iconColor,
                    ),
                  ),
                if (websiteLabel != null && websiteUrl != null)
                  TextButton.icon(
                    onPressed: () => _launchWebsite(websiteUrl),
                    icon: const Icon(Icons.public_rounded, size: 18),
                    label: Text(
                      websiteLabel,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: iconColor,
                    ),
                  ),
                if (emailLabel != null && emailAddress != null)
                  TextButton.icon(
                    onPressed: () => _launchEmail(emailAddress),
                    icon: const Icon(Icons.email_rounded, size: 18),
                    label: Text(
                      emailLabel,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    style: TextButton.styleFrom(
                      foregroundColor: iconColor,
                        ),
                      ),
                    ],
                  ),
        ],
      ),
    );
  }

  Widget _buildHelplineButton({
    required String label,
    required IconData icon,
    required Color background,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
