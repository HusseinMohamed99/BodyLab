# BodyLab — Know Your Body

[![forthebadge](https://forthebadge.com/images/badges/made-with-flutter.svg)](https://flutter.dev/)

**Version:** 2.0.0

BodyLab (formerly BMI Calculator) is not just a BMI calculator anymore. Enter your gender, height, age, weight and activity level once — and get a full body report: BMI, BMR, daily calories, ideal weight range, body-fat estimate and an indicative health score, with calorie goals and personal tips for your category. Every check is saved to a session history you can review anytime.

## What you get from one tap

- **BMI** — with an animated gauge and a clear category (Underweight / Normal / Overweight / Obese)
- **BMR** — your basal metabolic rate (Mifflin-St Jeor equation)
- **Daily calories (TDEE)** — BMR × your activity level, plus Lose / Maintain / Gain targets
- **Ideal weight range** — the healthy BMI range (18.5–24.9) for your height
- **Body fat %** — Deurenberg estimate from BMI, age and gender (labeled as an estimate)
- **Health score** — an indicative 0–100 score from your BMI
- **Personal tips** — 3 actions tailored to your category
- **Session history** — every check this session, with BMI, calories and score

## Design

A dark "Neon Lab" theme: near-black background, chunky 24px cards, neon lime primary with cyan and pink accents, oversized display numbers, and a hand-drawn animated gauge (custom painter — no chart package).

## Stack

- Flutter + Dart, with BLoC (`flutter_bloc`) for state management
- Firebase (`firebase_core`), initialized at startup
- `flutter_screenutil` for responsive sizing (design size 375x812)
- `package_info_plus` for the in-app version display

## Getting Started

To run **BodyLab** on your local machine, ensure you have [Flutter](https://flutter.dev/docs/get-started/install) installed (SDK ^3.8.0). Then:

```bash
git clone https://github.com/HusseinMohamed99/BMI-Calculator.git
cd BMI-Calculator
flutter pub get
flutter run
```

## How it works

1. **Your body**: pick gender, slide your height, step your age and weight, choose your activity level.
2. **Calculate**: one tap runs every formula at once.
3. **Your report**: gauge + category, health score, your numbers (BMR, calories, ideal weight, body fat), calorie goals, and tips.
4. **History**: the clock icon (or "My history") lists every check from this session.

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
