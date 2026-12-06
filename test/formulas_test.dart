import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a fresh [BodyCubit] with explicit inputs and runs
/// [BodyCubit.calculate].
Future<BodyResult> _computeResult({
  bool isMale = true,
  int age = 25,
  int weight = 70,
  double height = 175,
  ActivityLevel activity = ActivityLevel.moderate,
  double waist = 0,
}) async {
  final BodyCubit cubit = BodyCubit();
  addTearDown(cubit.close);

  cubit.changeGender(isMale);
  cubit.setHeight(height);
  cubit.setActivity(activity);
  cubit.setWaist(waist);

  while (cubit.state.age < age) {
    cubit.incrementAge();
  }
  while (cubit.state.age > age) {
    cubit.decrementAge();
  }
  while (cubit.state.weight < weight) {
    cubit.incrementWeight();
  }
  while (cubit.state.weight > weight) {
    cubit.decrementWeight();
  }

  await cubit.calculate();
  return cubit.state.result!;
}

void main() {
  group('BodyLab pure-Dart formula tests', () {
    test('BMI and WHO category thresholds', () async {
      // 70 / 1.75^2 = 70 / 3.0625 = 22.857142857142858
      final BodyResult normal = await _computeResult();
      expect(normal.bmi, closeTo(22.8571, 1e-4));
      expect(normal.category, 'Normal');

      // 50 / 1.70^2 = 50 / 2.89 = 17.301038...
      final BodyResult underweight = await _computeResult(
        weight: 50,
        height: 170,
      );
      expect(underweight.bmi, closeTo(17.3010, 1e-4));
      expect(underweight.category, 'Underweight');

      // 81 / 1.80^2 = 81 / 3.24 = 25.0 (exact Overweight lower bound)
      final BodyResult overweight = await _computeResult(
        weight: 81,
        height: 180,
      );
      expect(overweight.bmi, closeTo(25.0, 1e-4));
      expect(overweight.category, 'Overweight');

      // 100 / 1.75^2 = 100 / 3.0625 = 32.653061...
      final BodyResult obese = await _computeResult(weight: 100);
      expect(obese.bmi, closeTo(32.6531, 1e-4));
      expect(obese.category, 'Obese');
    });

    test('Mifflin-St Jeor BMR for a man and a woman', () async {
      // Man: 10*70 + 6.25*175 - 5*25 + 5 = 1673.75 -> 1674
      final BodyResult man = await _computeResult();
      expect(man.bmr, 1674);

      // Woman: 10*60 + 6.25*165 - 5*30 - 161 = 1320.25 -> 1320
      final BodyResult woman = await _computeResult(
        isMale: false,
        weight: 60,
        height: 165,
        age: 30,
      );
      expect(woman.bmr, 1320);
    });

    test('TDEE across every activity factor', () async {
      // Base unrounded BMR = 1673.75
      final Map<ActivityLevel, int> expectedTdee = <ActivityLevel, int>{
        ActivityLevel.sedentary: 2009, // 1673.75 * 1.2 = 2008.5
        ActivityLevel.light: 2301, // 1673.75 * 1.375 = 2301.40625
        ActivityLevel.moderate: 2594, // 1673.75 * 1.55 = 2594.3125
        ActivityLevel.active: 2887, // 1673.75 * 1.725 = 2887.21875
        ActivityLevel.athlete: 3180, // 1673.75 * 1.9 = 3180.125
      };

      for (final MapEntry<ActivityLevel, int> entry in expectedTdee.entries) {
        final BodyResult result = await _computeResult(activity: entry.key);
        expect(result.tdee, entry.value, reason: 'Failed for ${entry.key}');
      }
    });

    test('Ideal weight range (BMI 18.5 to 24.9)', () async {
      // 1.80^2 = 3.24 -> 18.5 * 3.24 = 59.94, 24.9 * 3.24 = 80.676
      final BodyResult result = await _computeResult(height: 180);
      expect(result.idealWeightMin, closeTo(59.94, 1e-4));
      expect(result.idealWeightMax, closeTo(80.676, 1e-4));
    });

    test('Deurenberg body fat estimate and 3-60% clamp', () async {
      // Man: BMI = 72/3.24 = 22.2222 -> 1.2*22.2222 + 0.23*30 - 10.8 - 5.4
      // = 17.3667
      final BodyResult man = await _computeResult(
        weight: 72,
        height: 180,
        age: 30,
      );
      expect(man.bodyFat, closeTo(17.3667, 1e-4));

      // Woman: BMI = 60/2.56 = 23.4375 -> 1.2*23.4375 + 0.23*40 - 5.4 = 31.925
      final BodyResult woman = await _computeResult(
        isMale: false,
        weight: 60,
        height: 160,
        age: 40,
      );
      expect(woman.bodyFat, closeTo(31.925, 1e-4));

      // Lower clamp at 3%
      final BodyResult lowClamp = await _computeResult(
        weight: 30,
        height: 220,
        age: 10,
      );
      expect(lowClamp.bodyFat, 3.0);

      // Upper clamp at 60%
      final BodyResult highClamp = await _computeResult(
        isMale: false,
        weight: 250,
        height: 120,
        age: 100,
      );
      expect(highClamp.bodyFat, 60.0);
    });

    test('Water intake (35 ml per kg)', () async {
      final BodyResult seventyKg = await _computeResult();
      expect(seventyKg.waterLiters, closeTo(2.45, 1e-4));

      final BodyResult eightyKg = await _computeResult(weight: 80);
      expect(eightyKg.waterLiters, closeTo(2.8, 1e-4));
    });

    test('Macro grams (30% protein / 40% carbs / 30% fat of TDEE)', () async {
      // TDEE = 2594:
      // protein = round(2594 * 0.30 / 4) = round(194.55) = 195
      // carbs   = round(2594 * 0.40 / 4) = round(259.4)  = 259
      // fat     = round(2594 * 0.30 / 9) = round(86.467) = 86
      final BodyResult result = await _computeResult();
      expect(result.proteinGrams, 195);
      expect(result.carbsGrams, 259);
      expect(result.fatGrams, 86);
    });

    test('Waist-to-height ratio and cutoffs (< 0.5, <= 0.6, > 0.6)', () async {
      final BodyResult unset = await _computeResult();
      expect(unset.whtr, isNull);
      expect(unset.whtrCategory, isNull);

      // 80 / 175 = 0.457142... < 0.5
      final BodyResult healthy = await _computeResult(waist: 80);
      expect(healthy.whtr, closeTo(0.4571, 1e-4));
      expect(healthy.whtrCategory, 'healthy');

      // 87.5 / 175 = 0.5 (boundary -> watch it)
      final BodyResult boundaryWatch = await _computeResult(waist: 87.5);
      expect(boundaryWatch.whtr, closeTo(0.5, 1e-4));
      expect(boundaryWatch.whtrCategory, 'watch it');

      // 105 / 175 = 0.6 (upper boundary -> watch it)
      final BodyResult upperWatch = await _computeResult(waist: 105);
      expect(upperWatch.whtr, closeTo(0.6, 1e-4));
      expect(upperWatch.whtrCategory, 'watch it');

      // 110 / 175 = 0.628571... > 0.6
      final BodyResult high = await _computeResult(waist: 110);
      expect(high.whtr, closeTo(0.6286, 1e-4));
      expect(high.whtrCategory, 'high');
    });

    test('Calorie goals including 1200 kcal floor', () async {
      // TDEE = 2594 -> lose 2094, maintain 2594, gain 3094
      final BodyResult standard = await _computeResult();
      expect(standard.loseCalories, 2094);
      expect(standard.maintainCalories, 2594);
      expect(standard.gainCalories, 3094);

      // Woman, 50 kg, 160 cm, age 40, sedentary:
      // BMR = 500 + 1000 - 200 - 161 = 1139 -> TDEE = round(1366.8) = 1367
      // 1367 - 500 = 867 -> floored at 1200
      final BodyResult floored = await _computeResult(
        isMale: false,
        weight: 50,
        height: 160,
        age: 40,
        activity: ActivityLevel.sedentary,
      );
      expect(floored.tdee, 1367);
      expect(floored.loseCalories, 1200);
      expect(floored.maintainCalories, 1367);
      expect(floored.gainCalories, 1867);

      // Extreme low TDEE = round((300 + 750 - 500 - 161) * 1.2) = 467
      final BodyResult extremeFloor = await _computeResult(
        isMale: false,
        weight: 30,
        height: 120,
        age: 100,
        activity: ActivityLevel.sedentary,
      );
      expect(extremeFloor.tdee, 467);
      expect(extremeFloor.loseCalories, 1200);
    });

    test('Health score calculation and 25-100 clamp', () async {
      // Inside [18.5, 24.9] -> 100
      final BodyResult healthy = await _computeResult();
      expect(healthy.healthScore, 100);

      // Below 18.5: 50 / 3.0625 = 16.3265 -> 100 - 5*(18.5 - 16.3265) = 89.13
      final BodyResult below = await _computeResult(weight: 50);
      expect(below.healthScore, 89);

      // Above 24.9: 85 / 3.0625 = 27.7551 -> 100 - 5*(27.7551 - 24.9) = 85.72
      final BodyResult above = await _computeResult(weight: 85);
      expect(above.healthScore, 86);

      // Clamped at minimum 25: 250 / 1.5^2 = 111.11 -> 100 - 5*86.21 -> 25
      final BodyResult clamped = await _computeResult(
        weight: 250,
        height: 150,
      );
      expect(clamped.healthScore, 25);
    });
  });
}
