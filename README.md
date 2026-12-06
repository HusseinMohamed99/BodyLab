# BodyLab — Know Your Body

[![forthebadge](https://forthebadge.com/images/badges/made-with-flutter.svg)](https://flutter.dev/)

**Version:** 2.1.0+18

BodyLab is not just a BMI calculator anymore. Enter your gender, height, age, weight and activity level once — and get a full body report: BMI, BMR, daily calories, ideal weight range, body-fat estimate and an indicative health score, with calorie goals and personal tips for your category. Every check is saved on your device (the latest 20), so your history survives closing the app.

## What you get from one tap

- **BMI** — with an animated gauge and a clear category (Underweight / Normal / Overweight / Obese)
- **BMR** — your basal metabolic rate (Mifflin-St Jeor equation)
- **Daily calories (TDEE)** — BMR × your activity level, plus Lose / Maintain / Gain targets
- **Ideal weight range** — the healthy BMI range (18.5–24.9) for your height
- **Body fat %** — Deurenberg estimate from BMI, age and gender (labeled as an estimate)
- **Health score** — an indicative score from your BMI (100 means right in the healthy zone, minimum 25)
- **Personal tips** — 3 actions tailored to your category
- **Session history** — your latest 20 checks, with BMI, calories and score
- **Weight goal** — set a target weight and see how far you have to go on every result
- **Waist-to-height ratio** — optional waist input, with a healthy-zone callout
- **Macros** — daily protein / carbs / fat in grams from your TDEE
- **Water intake** — 35 ml per kg of body weight, every day
- **BMI delta** — how much your BMI moved since your last check (it still shows after restarting the app)
- **Trend chart** — your BMI over time with the healthy zone shaded (custom painter)
- **Persistent history** — checks and inputs survive closing the app (SharedPreferences)
- **Share** — send your report as text from the result screen

## Design

A dark "Neon Lab" theme: near-black background, chunky 24px cards, neon lime primary with cyan and pink accents, oversized display numbers, and a hand-drawn animated gauge (custom painter — no chart package).

## Stack

- Flutter + Dart, with BLoC (`flutter_bloc`) for state management
- Firebase (`firebase_core` + `firebase_remote_config`, Analytics off), initialized at startup with offline fallback
- `sentry_flutter` for crash reporting (disabled by default; enabled only when `--dart-define=SENTRY_DSN` is passed)
- `flutter_screenutil` for responsive sizing (design size 375x812)
- `shared_preferences` for persistent history and saved inputs (`package_info_plus` was removed in commit `0344548`)
- `share_plus` for sharing a result as text

## DevOps & CI/CD

### Sentry (crash reporting)

Sentry is **disabled by default** and is only initialized when `SENTRY_DSN` is provided at build/run time:

```bash
flutter run --dart-define=SENTRY_DSN=<your-sentry-dsn>
```

Never commit or hardcode a Sentry DSN in the repository.

### Firebase Remote Config

Initialized at startup in `lib/main.dart` inside a `try/catch` with safe local defaults (app starts and works normally offline):

- `force_update_enabled`: `false`
- `min_supported_version`: `"2.1.0"`
- `latest_version`: `"2.1.0"`

### Fastlane (`android/fastlane` & `ios/fastlane`)

Both platforms define two free-tooling lanes:

- `build` — builds the release artifact (`appbundle` on Android, `ios --no-codesign` or signed `ipa` when `IOS_EXPORT_OPTIONS_PLIST` is set)
- `beta` — builds and uploads to Firebase App Distribution

Required environment variables (never commit secrets, keystores, or service-account files):

- **Firebase App Distribution:** `GOOGLE_APPLICATION_CREDENTIALS` (path to service-account JSON) or `FIREBASE_TOKEN`, plus optional `FIREBASE_APP_ID_ANDROID`, `FIREBASE_APP_ID_IOS`, `FIREBASE_TESTER_GROUPS`, `FIREBASE_RELEASE_NOTES`
- **Optional Sentry:** `SENTRY_DSN`
- **Android signing (`android/key.properties`):** generated locally or in CI from keystore secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`)
- **iOS signing & App Store Connect:** `APPLE_ID`, `APPLE_TEAM_ID`, `ITC_TEAM_ID`, `IOS_EXPORT_OPTIONS_PLIST`

### GitHub Actions (`ci-workflows/`)

Workflow definitions live in `ci-workflows/` because the GitHub App cannot write directly to `.github/workflows/`:

- `ci-workflows/ci.yml` — runs `flutter analyze` and `flutter test` on every push and pull request to `main`
- `ci-workflows/release.yml` — runs `flutter analyze`, `flutter test`, and builds the Android release AAB on `v*` tags

### Manual maintainer steps

1. Copy `ci-workflows/ci.yml` and `ci-workflows/release.yml` into `.github/workflows/` via the GitHub web UI.
2. Add GitHub repository secrets (`SENTRY_DSN`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, and Firebase/Apple credentials if automating distribution).
3. Configure iOS code signing in Xcode and create the export options plist for Fastlane `ios beta`.
4. Create the Sentry project and configure the Remote Config parameters (`force_update_enabled`, `min_supported_version`, `latest_version`) in the Firebase console.

## Getting Started

To run **BodyLab** on your local machine, ensure you have [Flutter](https://flutter.dev/docs/get-started/install) installed (SDK ^3.8.0). Then:

```bash
git clone https://github.com/HusseinMohamed99/BodyLab.git
cd BodyLab
flutter pub get
flutter run
```

## How it works

1. **Your body**: pick gender, slide your height, step your age and weight, choose your activity level.
2. **Calculate**: one tap runs every formula at once.
3. **Your report**: gauge + category, health score, your numbers (BMR, calories, ideal weight, body fat), calorie goals, and tips.
4. **History**: the clock icon (or "My history") lists every check — saved on your device, with a BMI trend chart.

## Formulas (all standard)

- **BMI** = weight (kg) / height (m)²
- **BMR** = Mifflin-St Jeor: 10×kg + 6.25×cm − 5×age + 5 (men) / − 161 (women)
- **TDEE** = BMR × activity factor (1.2 sedentary → 1.9 athlete)
- **Ideal weight** = 18.5–24.9 × height (m)²
- **Body fat %** = 1.20×BMI + 0.23×age − 10.8×(1 if male, 0 if female) − 5.4 (Deurenberg estimate)

All numbers are estimates for guidance — not medical advice.

## Contact

For any questions, issues, or suggestions, feel free to reach out to me at [husseinhtm99@gmail.com](mailto:husseinhtm99@gmail.com)

---
