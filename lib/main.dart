import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/env.dart';
import 'config/supabase_config.dart';
import 'config/constants.dart';
import 'services/cache_service.dart';
import 'providers/providers.dart';
import 'localization/app_localizations.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file FIRST
  try {
    await dotenv.load(fileName: ".env");
    Env.markAsLoaded(); // Mark env as loaded BEFORE accessing values
    debugPrint('✅ Environment variables loaded');
    Env.printStatus();
  } catch (e) {
    debugPrint('⚠️ Could not load .env file: $e');
    debugPrint('   App will run with limited functionality');
    debugPrint('   Make sure .env file exists and has valid content');
  }

  // Initialize Cache Service (SharedPreferences)
  await CacheService.initialize();

  // Initialize Supabase
  await SupabaseConfig.initialize();

  // Run the app
  runApp(const HeatSenseApp());
}

class HeatSenseApp extends StatelessWidget {
  const HeatSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth Provider - handles authentication state
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..initialize(),
        ),
        // Weather Provider - handles weather data and risk calculation
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
        ),
        // Locale Provider - handles app language
        ChangeNotifierProvider(
          create: (_) => LocaleProvider(),
        ),
      ],
      child: Consumer2<AuthProvider, LocaleProvider>(
        builder: (context, authProvider, localeProvider, _) {
          final isDarkMode = authProvider.settings?.darkMode ?? false;

          // One-time hydrate locale from persisted user settings on app start.
          // After the first call, hydrateFromSettings() is a no-op so the
          // Settings screen can control the locale without being overwritten.
          final settingsLang = authProvider.settings?.language;
          if (settingsLang != null && settingsLang.isNotEmpty) {
            localeProvider.hydrateFromSettings(settingsLang);
          }

          final ThemeData lightTheme = ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: Constants.primaryBackground, // Cream
            cardColor: Colors.white,
            primaryColor: Constants.primaryText, // Dark Text
            canvasColor: Constants.secondaryText, // Grey Text
            colorScheme:
                ColorScheme.fromSeed(seedColor: Constants.accentOrange),
            // Premium typography: Manrope as global font
            fontFamily: GoogleFonts.manrope().fontFamily,
            textTheme: TextTheme(
              // Headers use Inter (modern, premium feel)
              displayLarge: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 57),
              displayMedium: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 45),
              displaySmall: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 36),
              headlineLarge: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 32),
              headlineMedium: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 28),
              headlineSmall: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 24),
              titleLarge: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 22),
              titleMedium: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 16),
              titleSmall: GoogleFonts.inter(
                  fontWeight: FontWeight.w500, fontSize: 14),
              // Body text uses Manrope (readable, clean)
              bodyLarge: GoogleFonts.manrope(
                  fontWeight: FontWeight.w400, fontSize: 16),
              bodyMedium: GoogleFonts.manrope(
                  fontWeight: FontWeight.w400, fontSize: 14),
              bodySmall: GoogleFonts.manrope(
                  fontWeight: FontWeight.w400, fontSize: 12),
              labelLarge: GoogleFonts.manrope(
                  fontWeight: FontWeight.w600, fontSize: 14),
              labelMedium: GoogleFonts.manrope(
                  fontWeight: FontWeight.w500, fontSize: 12),
              labelSmall: GoogleFonts.manrope(
                  fontWeight: FontWeight.w500, fontSize: 11),
            ),
            useMaterial3: true,
          );

          final ThemeData darkTheme = ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F172A), // Dark slate
            cardColor: const Color(0xFF1E293B), // Darker slate for cards
            primaryColor: Colors.white,
            canvasColor: const Color(0xFFB0B0B0), // Light grey for secondary text
            colorScheme: ColorScheme.fromSeed(
              seedColor: Constants.accentOrange,
              brightness: Brightness.dark,
            ),
            // Premium typography: Manrope as global font (same as light)
            fontFamily: GoogleFonts.manrope().fontFamily,
            textTheme: TextTheme(
              // Headers use Inter (modern, premium feel) - same as light
              displayLarge: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 57, color: Colors.white),
              displayMedium: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 45, color: Colors.white),
              displaySmall: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 36, color: Colors.white),
              headlineLarge: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 32, color: Colors.white),
              headlineMedium: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 28, color: Colors.white),
              headlineSmall: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 24, color: Colors.white),
              titleLarge: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 22, color: Colors.white),
              titleMedium: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
              titleSmall: GoogleFonts.inter(
                  fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white),
              // Body text uses Manrope (readable, clean)
              bodyLarge: GoogleFonts.manrope(
                  fontWeight: FontWeight.w400, fontSize: 16, color: Colors.white),
              bodyMedium: GoogleFonts.manrope(
                  fontWeight: FontWeight.w400, fontSize: 14, color: const Color(0xFFB0B0B0)),
              bodySmall: GoogleFonts.manrope(
                  fontWeight: FontWeight.w400, fontSize: 12, color: const Color(0xFFB0B0B0)),
              labelLarge: GoogleFonts.manrope(
                  fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
              labelMedium: GoogleFonts.manrope(
                  fontWeight: FontWeight.w500, fontSize: 12, color: const Color(0xFFB0B0B0)),
              labelSmall: GoogleFonts.manrope(
                  fontWeight: FontWeight.w500, fontSize: 11, color: const Color(0xFFB0B0B0)),
            ),
            useMaterial3: true,
            // AppBar Theme
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F172A),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            // Card Theme
            cardTheme: CardThemeData(
              color: const Color(0xFF1E293B),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            // Elevated Button Theme
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Constants.accentOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            // Text Button Theme
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Constants.accentOrange,
              ),
            ),
            // Input Decoration Theme
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1E293B),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade700),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Constants.accentOrange, width: 2),
              ),
            ),
            // Bottom Navigation Bar Theme
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Color(0xFF1E293B),
              selectedItemColor: Constants.accentOrange,
              unselectedItemColor: Color(0xFFB0B0B0),
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
            ),
            // Divider Theme
            dividerTheme: DividerThemeData(
              color: Colors.grey.shade800,
              thickness: 1,
            ),
            // Icon Theme
            iconTheme: const IconThemeData(
              color: Colors.white,
            ),
            // Snackbar Theme
            snackBarTheme: SnackBarThemeData(
              backgroundColor: const Color(0xFF1E293B),
              contentTextStyle: GoogleFonts.manrope(color: Colors.white),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );

          return MaterialApp(
            title: 'HeatSense AI',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            locale: localeProvider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('hi'),
              Locale('ta'),
              Locale('mr'),
            ],
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalWidgetsLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
