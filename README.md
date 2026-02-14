## HeatSense AI  
**Protecting communities from extreme heat with data + AI.**

> A production-grade Flutter mobile app that delivers **hyper‑local heatwave intelligence** and **personalized health advisories** for at‑risk populations in India, with a special focus on dense Chennai neighborhoods.

---

## 📌 Concept & Problem Statement

Extreme heat disproportionately affects people in informal or poorly insulated housing, outdoor workers, seniors, and children. Traditional weather apps:

- Show **city‑level averages**, not micro‑climate risks.
- Ignore **housing conditions** (e.g., metal sheet vs concrete roofs).
- Do not offer **actionable, health‑aware guidance**.

HeatSense AI bridges this gap by combining:

- **Personal factors** – age, gender, occupation, pre‑existing conditions.  
- **Housing factors** – roof type, housing quality, and indoor exposure.  
- **Environmental factors** – location, hyper‑local weather, and urban heat pockets.

This powers a **housing‑aware risk score** and **behavioral guidance** that is more relevant than generic “feels like 38°C” messages.

---

## ✨ User‑Facing Features

- **Real‑Time Dashboard**
  - Current temperature, humidity, and “feels‑like” indices.
  - Color‑coded **risk score card** (Low → Critical) with localized labels.
  - Hourly trend graph and quick heat‑safety tips.

- **Personalized Advisory**
  - Groq‑powered AI generates **natural‑language advisories** based on:
    - Profile (age, occupation, health conditions).
    - Housing context (roof type, indoor risk).
    - Current and forecasted weather.
  - Supports multiple languages (currently: **English, Hindi, Tamil, Marathi**).

- **Safety & Community Support**
  - In‑app **Safety Guide** with tutorial videos and FAQs.
  - “Cooling Centers” map powered by **OpenStreetMap / Overpass**:
    - Finds community centers, libraries, parks, malls, hospitals, etc.
    - Uses distance filtering and retry logic to handle API overloads.
  - Emergency contacts card with localized national helplines.

- **Settings & Preferences**
  - Profile & personal info management (age, housing, health profile).
  - **Language selection** (persisted via Supabase and used across the entire UI + AI prompts).
  - **Dark mode** toggle with live theme switching.
  - Help Center, Privacy Policy, Terms of Service, Tutorial screens with consistent “Cream” theme.

- **Onboarding & Auth**
  - Unified auth flow (Sign Up / Login / Forgot Password) using Supabase.
  - Step‑wise profile completion to capture demographics and housing.

---

## 🧰 Tech Stack (High‑Level)

- **Framework**: Flutter (Dart, Material 3)
- **State Management**: `provider`
- **Backend**: Supabase (`supabase_flutter`)
  - Authentication
  - `user_profile` and `user_settings` tables (language, dark mode, etc.)
  - Row‑level security and policies (see `RLS_POLICY_MOBILE_ACCESS.sql`)
- **APIs & Services**
  - Weather + risk model (`weather_service.dart`, `risk_calculator.dart`)
  - Groq AI advisory (`ai_service.dart`)
  - Cooling centers via OpenStreetMap Overpass + Nominatim (`cooling_center_service.dart`)
- **UI Libraries**
  - `google_fonts` (`Manrope` + `Inter` typography system)
  - `flutter_animate`, `shimmer`, `fl_chart`, `carousel_slider`
  - `flutter_map` + `latlong2` for interactive maps
- **Platform & Utilities**
  - `geolocator`, `geocoding` for location
  - `shared_preferences` via `CacheService` for local caching
  - `flutter_dotenv` for environment variables
  - `url_launcher` for external links (e.g., Google Maps directions)

---

## 🏗️ Project Architecture

The `lib/` folder is organized by responsibility:

- `config/`
  - `constants.dart` – design system: colors (Cream `#FFF9F5`, accent orange `#FF5F26`, typography scales), padding, etc.
  - `env.dart`, `supabase_config.dart` – environment loading and Supabase initialization.

- `models/`
  - Strongly‑typed DTOs for user profile, user settings, weather, risk results, advisories, cooling centers.
  - Generated `*.g.dart` files using `json_serializable` and `build_runner`.

- `services/`
  - `auth_service.dart` – wraps Supabase auth (sign up, login, password reset, sign out).
  - `database_service.dart` – CRUD for `user_profile` and `user_settings`, with robust error handling and constraint checks (e.g., language enum).
  - `weather_service.dart`, `heatmap_service.dart` – fetch and transform weather + spatial heat data.
  - `risk_calculator.dart` – domain logic that combines profile + weather into a risk level.
  - `ai_service.dart` – orchestrates prompts to Groq and post‑processes advisory text.
  - `cooling_center_service.dart` – Overpass + Nominatim client with:
    - Request timeouts and retry on 502/504.
    - Haversine distance calculation.
    - Result limiting, Sorting, and `CacheService` integration.

- `providers/`
  - `AuthProvider` – owns auth state, profile and settings hydration, and exposes `updateSettings` (including language + dark mode).
  - `WeatherProvider` – fetches weather, calculates risk, and powers dashboard widgets.
  - `LocaleProvider` – manages current `Locale` and one‑time hydration from `user_settings.language` to avoid race conditions.

- `localization/`
  - `app_localizations.dart` – custom localization system:
    - Central key–value map for all UI strings.
    - Language codes: `en`, `hi`, `ta`, `mr`.
    - Fallback strategy: unknown keys return the key to avoid hard crashes.

- `screens/`
  - `main_dashboard_screen.dart` – primary home dashboard with heat risk, trends, tips.
  - `advisory_screen.dart` – AI advisory view with explainers and timelines.
  - `safety_screen.dart` – safety guide + “Community & Emergency Aid” + cooling centers map.
  - `setting.dart`, `preferences.dart`, `account.dart` – profile and preferences flows.
  - Auth, onboarding, help/FAQ, tutorial, policy pages.

- `widgets/`
  - Reusable, themed UI components: `risk_score_card`, `quick_tips_slider`, `interactive_heat_map`, `emergency_contacts_card`, vertical steppers, feature cards, etc.

---

## 🌐 Localization & Theming

- **Localization**
  - `AppLocalizations` + `LocaleProvider` integrate with `MaterialApp` via:
    - `supportedLocales: [Locale('en'), Locale('hi'), Locale('ta'), Locale('mr')]`
    - Delegates: `GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations`, `GlobalCupertinoLocalizations`.
  - Language choice:
    - Stored in Supabase `user_settings.language` (with DB `CHECK` constraint patched by `fix_language_constraint_safe.sql`).
    - Hydrated on app startup and used by both the UI and Groq AI prompts.

- **Theming**
  - Premium **Cream** background (`#FFF9F5`) with deep navy headers and orange accent buttons.
  - Light and dark themes defined in `main.dart` using `ThemeData`.
  - Global typography:
    - Headers: `Inter`.
    - Body: `Manrope`.
  - Settings page, support pages, and bottom navigation bar are all aligned to this design system.

---

## 🛰️ Data Flow (Example: Cooling Centers)

1. **User opens Safety → Cooling Centers**
2. `SafetyScreen` asks for location permission (optional but recommended).
3. If granted, it calls `CoolingCenterService.findNearbyCoolingCenters(lat, lon)`:
   - Checks `CacheService` for recent results (≤ 30 minutes).
   - Builds an Overpass QL query matching the web app and posts to the Overpass API.
   - Retries with a smaller radius if the API is overloaded (502/504).
   - Filters and sorts facilities by distance and type, then returns at most 20 centers.
4. `SafetyScreen` renders results on a `flutter_map` map with markers and a list, showing loading states and friendly empty‑state messages.
5. Tapping on a center can launch Google Maps directions using `url_launcher`.

Similar flows exist for:

- **Weather & risk** – `WeatherService` + `RiskCalculator` → `WeatherProvider` → dashboard widgets.
- **Advisories** – `AiService` uses localized prompts + risk context to generate tailored text.
- **Settings** – `AuthProvider.updateSettings` syncs language and dark mode to Supabase, then updates local providers.

---

## 🚀 Getting Started (Local Development)

### 1. Prerequisites

- Flutter SDK installed (`flutter --version`)
- A configured Android/iOS emulator or a physical device
- A Supabase project with:
  - URL and anon key
  - `user_profile` and `user_settings` tables
  - RLS policies configured (see SQL files in the project root)

### 2. Clone & Install

```bash
# Clone the repository
git clone <repository_url>

# Go into the project folder (this repo)
cd heatsenseai-

# Install dependencies
flutter pub get
```

### 3. Environment Setup

Create a `.env` file in the project root (the path is already wired in `main.dart` and `pubspec.yaml`):

```bash
SUPABASE_URL=...
SUPABASE_ANON_KEY=...
GROQ_API_KEY=...
WEATHER_API_KEY=...
```

> Never commit real keys to version control. Use your own secrets management strategy for production.

### 4. Run the App

```bash
flutter run
```

You can target an emulator, a physical Android device, or iOS (on macOS with Xcode installed).

---

## 🧪 Development & Maintenance Tips

```bash
# Static analysis
flutter analyze

# Run widget tests
flutter test

# Regenerate JSON model code after editing any model in lib/models
flutter pub run build_runner build --delete-conflicting-outputs

# Clean build artifacts
flutter clean
```

Useful internal documentation in the repo:

- `SUPABASE_DATA_FLOW.md` – deeper explanation of how the app talks to Supabase.
- `SCHEMA_FIXES_SUMMARY.md`, `PGRST204_FIXES_SUMMARY.md`, `RLS_POLICY_MOBILE_ACCESS.sql` – schema and policy notes.
- `SEQUENTIAL_ONBOARDING_IMPLEMENTATION.md`, `SMART_PROFILE_VALIDATION_IMPLEMENTATION.md` – onboarding and profile logic.
- `coolingcentres.md`, `Heatmap.md` – domain‑specific notes for cooling centers and heatmaps.

---

## 🔒 Privacy & Ethics

- **Location access is optional.** The app can still function without GPS; some features (e.g., cooling centers, hyper‑local heat maps) simply become less precise.
- Minimal personally identifiable information is stored; most analytics are based on **risk categories**, not raw health data.
- All network requests are made over HTTPS; secrets are kept in `.env` and should never be committed.

---

## 📄 License

This repository is currently **unlicensed** (or private/internal).  
Add a `LICENSE` file if you plan to open‑source the project or share it publicly.
