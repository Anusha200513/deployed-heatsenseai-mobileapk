import 'package:flutter/material.dart';

import '../config/constants.dart';

/// Locale provider to manage app language
///
/// Sources of truth (in order):
/// - Supabase user_settings.language (via AuthProvider)
/// - Fallback: 'en'
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  /// Whether the initial hydration from user_settings has been performed.
  /// Prevents the Consumer2 in main.dart from continuously overwriting
  /// the locale while the user is actively changing it in Settings.
  bool _hydratedFromSettings = false;

  Locale get locale => _locale;

  /// Called by the user (e.g. Settings dropdown) to change language instantly.
  void setLanguageCode(String code) {
    if (code == _locale.languageCode) return;
    if (!Constants.supportedLanguages.contains(code)) {
      code = 'en';
    }
    _locale = Locale(code);
    notifyListeners();
  }

  /// Called **once** from main.dart Consumer2 to hydrate the locale from
  /// the persisted user_settings.language on app startup.  After the first
  /// call this becomes a no-op so the settings screen can control the
  /// locale without being overwritten mid-flight.
  void hydrateFromSettings(String code) {
    if (_hydratedFromSettings) return;
    _hydratedFromSettings = true;
    setLanguageCode(code);
  }
}
