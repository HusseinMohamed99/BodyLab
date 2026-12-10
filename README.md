# BodyLab — Know Your Body

[![forthebadge](https://forthebadge.com/images/badges/made-with-flutter.svg)](https://flutter.dev/)

**Version:** 2.5.2+24

🌐 **Landing page:** https://husseinmohamed99.github.io/BodyLab/
📥 **Download (Android APK, 60.5 MB):** https://github.com/HusseinMohamed99/BodyLab/releases/download/v2.4.0/bodylab-2.4.0.apk

BodyLab is a fast, offline-first body-metrics app for Android and iOS. Enter your gender, height, age, weight, activity level, and optional waist & target weight once — and get a full report: BMI with an animated gauge, BMR, daily calories (TDEE), ideal weight range, body-fat estimate, water intake, macros, waist-to-height ratio, and an indicative health score. Everything is calculated and saved locally on your device (the latest 20 checks).

## What's new in 2.5.2

- Release-build fix: local notifications now build correctly on Android (core library desugaring enabled; notifications plugin pinned to the line compatible with compileSdk 35 / Android 6.0+)

## What's new in 2.5.1

- First-launch privacy prompt (Arabic/English, shown once)
- Privacy policy now also in Simplified Chinese

## What's new in 2.5.0

- Daily water reminder and weekly weight reminder (local notifications, Arabic/English, permission-gated)
- Backup import: restore a BodyLab JSON backup with full validation before anything changes
- Fresh screenshots of the current app, including Arabic RTL, Water and Settings

## What's new in 2.4.0

- **Arabic / English bilingual** — full Arabic translation with RTL layout, switchable in Settings
- **Quick weight log** — log today's weight in one tap and watch goal progress update
- **Water streak** — consecutive days hitting your water goal, shown on the Water tab
- **Settings + backup export** — language, units, and a full backup export you can share or save
- **Accessibility** — screen-reader semantics across the app and text scaling up to 1.3×
- **Corrupted-data recovery** — damaged saved data no longer crashes the app; it recovers cleanly with feedback
- **84 tests** — expanded unit and widget coverage across calculations, water, units, history, and settings

## What you get from one tap

- **Splash & OnBoarding** — 1.2s animated Neon Lab splash screen followed by a 4-page first-run onboarding flow (`bodylab_onboarding_seen_v1`; skipped for returning users)
- **Three-tab Home Shell** — bottom navigation switching between **Check** (inputs), **Water** (daily intake tracker), and **History** with shared state
- **BMI** — animated custom-painted gauge and WHO category (`Underweight` / `Normal` / `Overweight` / `Obese`)
- **BMR** — basal metabolic rate (Mifflin-St Jeor equation)
- **Daily calories (TDEE)** — BMR × activity factor, plus `Lose` (1200 kcal floor), `Maintain`, and `Gain` targets
- **Ideal weight range** — healthy BMI range (`18.5–24.9`) for your height
- **Body fat %** — Deurenberg estimate from BMI, age, and gender (labeled as an estimate, clamped `3–60%`)
- **Health score** — indicative score from BMI (`25–100`, 100 inside `18.5–24.9`)
- **Personal tips** — 3 actionable tips tailored to your category
- **Weight goal** — optional target weight with kg-to-go readout and stored-check progress bar
- **Waist-to-height ratio** — optional waist input with `< 0.5` healthy / `≤ 0.6` watch it / `> 0.6` high callouts
- **Macros & Water** — `30%` protein / `40%` carbs / `30%` fat of TDEE in grams, plus `35 ml/kg` daily water
- **BMI delta & Trend chart** — BMI change since the previous check and a custom-painted BMI history chart with the healthy zone shaded and date-range labels
- **Persistent history** — latest 20 checks and inputs saved locally via `SharedPreferences`
- **Share** — export your text report directly from the result screen

## Design

A dark "Neon Lab" theme (`#0B0B14` background, `#171724` cards, `#262640` borders, `#C8F542` lime primary with `#4DE3FF` cyan and `#FF5C8A` pink accents), **Space Grotesk** (SIL OFL 1.1) for headings and display numbers paired with the system font for body copy, custom-painted animated gauge and trend chart, and portrait-only layout.

## Stack

- Flutter + Dart (`^3.8.0`), with BLoC (`flutter_bloc`) for state management
- Firebase (`firebase_core` + `firebase_remote_config`, Analytics off), initialized at startup with offline fallback
- `sentry_flutter` for optional crash reporting (disabled by default; enabled when `--dart-define=SENTRY_DSN` is passed)
- `flutter_screenutil` for responsive sizing (design size `375x812`)
- `shared_preferences` for persistent history, saved inputs, and onboarding state (`package_info_plus` was removed in commit `0344548`)
- `share_plus` for sharing a result as text

## DevOps & CI/CD

### Sentry (crash reporting)

Sentry (`bodylab` project) is **disabled by default** and is only initialized when `SENTRY_DSN` is provided at build/run time:

```bash
flutter run --dart-define=SENTRY_DSN=<your-sentry-dsn>
```

Never commit or hardcode a Sentry DSN in the repository.

### Firebase Remote Config

Initialized at startup in `lib/main.dart` inside a `try/catch` with safe local defaults (app starts and works offline):

- `force_update_enabled`: `false`
- `min_supported_version`: `"2.1.0"`
- `latest_version`: `"2.1.0"`

### GitHub Actions (`.github/workflows/`)

- `.github/workflows/ci.yml` — runs `flutter analyze` and `flutter test` on every push and pull request to `main`
- `.github/workflows/release.yml` — runs `flutter analyze`, `flutter test`, configures Android signing when keystore secrets are present, and builds the Android release AAB on `v*` tags (passing `--dart-define=SENTRY_DSN` from the `SENTRY_DSN` secret when set)

### Fastlane (`android/fastlane` & `ios/fastlane`)

Both platforms define two free-tooling lanes:

- `build` — builds the release artifact (`appbundle` on Android, `ios --no-codesign` or signed `ipa` when `IOS_EXPORT_OPTIONS_PLIST` is set)
- `beta` — builds and uploads to Firebase App Distribution

Environment variables used (never commit keystores, plists, or service-account JSON):

- **Firebase App Distribution:** `GOOGLE_APPLICATION_CREDENTIALS` or `FIREBASE_TOKEN`, plus optional `FIREBASE_APP_ID_ANDROID`, `FIREBASE_APP_ID_IOS`, `FIREBASE_TESTER_GROUPS`, `FIREBASE_RELEASE_NOTES`
- **Optional Sentry:** `SENTRY_DSN`
- **Android signing (`android/key.properties`):** `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`
- **iOS signing & App Store Connect:** `APPLE_ID`, `APPLE_TEAM_ID`, `ITC_TEAM_ID`, `IOS_EXPORT_OPTIONS_PLIST`

### Remaining maintainer release steps

1. The Android upload keystore is created locally (`android/app/upload-keystore.jks`, gitignored); add the four GitHub secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) via **Settings → Secrets and variables → Actions** in the GitHub web UI.
2. Configure iOS code signing in Xcode and provide `IOS_EXPORT_OPTIONS_PLIST` for signed IPA builds.

## Getting Started

To run **BodyLab** on your local machine, ensure you have [Flutter](https://flutter.dev/docs/get-started/install) installed (SDK `^3.8.0`). Then:

```bash
git clone https://github.com/HusseinMohamed99/BodyLab.git
cd BodyLab
flutter pub get
flutter run
```

## How it works

1. **Splash & OnBoarding**: cold starts show the Neon Lab splash for ~1.2s, followed by a one-time onboarding flow on the very first run.
2. **Check tab**: pick gender, slide height (`120–220 cm`), step age (`10–100`) and weight (`30–250 kg`), set optional waist (`0–150 cm`) and target weight (`30–250 kg`), and choose your activity level.
3. **Your report**: animated BMI gauge + category, health score, numbers grid (BMR, calories, ideal weight, body fat, water, waist-to-height), calorie goals, macros, personal tips, and text share.
4. **History tab**: view your BMI trend chart and your latest 20 checks saved on-device, or clear history at any time.

## Formulas (all standard)

- **BMI** = weight (kg) / height (m)²
- **BMR** = Mifflin-St Jeor: `10×kg + 6.25×cm − 5×age + 5` (men) / `− 161` (women)
- **TDEE** = BMR × activity factor (`1.2` sedentary → `1.9` athlete)
- **Ideal weight** = `18.5–24.9` × height (m)²
- **Body fat %** = `1.20×BMI + 0.23×age − 10.8×(1 if male, 0 if female) − 5.4` (Deurenberg estimate)

All numbers are estimates for guidance — not medical advice.

## Contact

For any questions, issues, or suggestions, feel free to reach out to me at [husseinhtm99@gmail.com](mailto:husseinhtm99@gmail.com)

---
