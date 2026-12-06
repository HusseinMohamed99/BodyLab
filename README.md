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
- Firebase (`firebase_core` only, Analytics off), initialized at startup
- `flutter_screenutil` for responsive sizing (design size 375x812)
- `shared_preferences` for persistent history and saved inputs (`package_info_plus` was removed in commit `0344548`)
- `share_plus` for sharing a result as text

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
