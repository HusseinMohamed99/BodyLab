import 'package:bodylab/core/helpers/app_units_formatter.dart';
import 'package:bodylab/core/helpers/history_stats_helper.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

BodyResult _check({
  required double bmi,
  required int score,
  required DateTime date,
  double bodyFat = 16.5,
  bool? isMale = true,
  int? weightKg = 70,
  double? waistCm = 80,
  int? targetWeight = 68,
}) {
  return BodyResult(
    bmi: bmi,
    bmr: 1674,
    tdee: 2594,
    idealWeightMin: 56.7,
    idealWeightMax: 76.3,
    bodyFat: bodyFat,
    healthScore: score,
    category: 'Normal',
    categoryColor: Colors.green,
    interpretation: 'Right in the healthy zone. Nice work.',
    tips: const <String>['Keep moving 150 minutes a week.'],
    date: date,
    waterLiters: 2.5,
    proteinGrams: 195,
    carbsGrams: 259,
    fatGrams: 86,
    weightKg: weightKg,
    waistCm: waistCm,
    targetWeight: targetWeight,
    isMale: isMale,
  );
}

void main() {
  group('AppUnits', () {
    test('fromName parses saved values and falls back to metric', () {
      expect(AppUnits.fromName('imperial'), AppUnits.imperial);
      expect(AppUnits.fromName('metric'), AppUnits.metric);
      expect(AppUnits.fromName(null), AppUnits.metric);
      expect(AppUnits.fromName('stones'), AppUnits.metric);
      expect(AppUnits.imperial.isImperial, isTrue);
      expect(AppUnits.metric.isImperial, isFalse);
    });
  });

  group('AppUnitsFormatter conversions', () {
    test('kg and lb convert with the exact factor and round-trip', () {
      // 70 * 2.20462 = 154.3234
      expect(AppUnitsFormatter.kgToLb(70), closeTo(154.3234, 1e-4));
      expect(AppUnitsFormatter.lbToKg(154.3234), closeTo(70, 1e-4));
    });

    test('cm and inches convert with the exact factor', () {
      // 175 * 0.393701 = 68.897675
      expect(AppUnitsFormatter.cmToInches(175), closeTo(68.8977, 1e-4));
      expect(AppUnitsFormatter.inchesToCm(68.897675), closeTo(175, 1e-4));
    });

    test('weightValue and weightUnit switch with the unit system', () {
      expect(AppUnitsFormatter.weightValue(70, AppUnits.metric), '70');
      expect(AppUnitsFormatter.weightValue(70, AppUnits.imperial), '154');
      expect(AppUnitsFormatter.weightUnit(AppUnits.metric), 'kg');
      expect(AppUnitsFormatter.weightUnit(AppUnits.imperial), 'lb');
    });

    test('weightDelta keeps one decimal in both systems', () {
      expect(AppUnitsFormatter.weightDelta(2, AppUnits.metric), '2.0 kg');
      // 2 kg = 4.40924 lb -> 4.4
      expect(AppUnitsFormatter.weightDelta(2, AppUnits.imperial), '4.4 lb');
    });

    test('heightValue is cm metric and feet/inches imperial', () {
      expect(AppUnitsFormatter.heightValue(175, AppUnits.metric), '175');
      // 175 cm = 68.9 in -> 69 in = 5'9"
      expect(AppUnitsFormatter.heightValue(175, AppUnits.imperial), '5\'9"');
      // 183 cm = 72.05 in -> 72 in = 6'0"
      expect(AppUnitsFormatter.heightValue(183, AppUnits.imperial), '6\'0"');
    });

    test('waistValue carries its unit', () {
      expect(AppUnitsFormatter.waistValue(80, AppUnits.metric), '80 cm');
      // 80 cm = 31.496 in -> 31.5
      expect(AppUnitsFormatter.waistValue(80, AppUnits.imperial), '31.5 in');
    });

    test('weightRange is one decimal metric, whole pounds imperial', () {
      expect(
        AppUnitsFormatter.weightRange(56.7, 76.3, AppUnits.metric),
        '56.7 – 76.3',
      );
      // 56.7 kg = 125.0 lb; 76.3 kg = 168.2 lb
      expect(
        AppUnitsFormatter.weightRange(56.7, 76.3, AppUnits.imperial),
        '125 – 168',
      );
    });
  });

  group('HistoryStatsHelper.summarize', () {
    final DateTime now = DateTime(2026, 12, 10);

    test('empty history summarizes to zeros and no change', () {
      final HistoryStats stats =
          HistoryStatsHelper.summarize(const <BodyResult>[], now);
      expect(stats.totalChecks, 0);
      expect(stats.bestHealthScore, 0);
      expect(stats.bmiChangeSinceFirst, isNull);
      expect(stats.checksThisMonth, 0);
    });

    test('single check has no BMI change yet', () {
      final HistoryStats stats = HistoryStatsHelper.summarize(
        <BodyResult>[_check(bmi: 22.9, score: 100, date: now)],
        now,
      );
      expect(stats.totalChecks, 1);
      expect(stats.bestHealthScore, 100);
      expect(stats.bmiChangeSinceFirst, isNull);
      expect(stats.checksThisMonth, 1);
    });

    test('totals, best score, change and month count are real', () {
      // Newest first, as saved.
      final List<BodyResult> history = <BodyResult>[
        _check(bmi: 22.9, score: 100, date: DateTime(2026, 12, 6)),
        _check(bmi: 23.4, score: 95, date: DateTime(2026, 12, 2)),
        _check(bmi: 26.1, score: 88, date: DateTime(2026, 11, 20)),
        _check(bmi: 27.0, score: 82, date: DateTime(2025, 12, 15)),
      ];
      final HistoryStats stats = HistoryStatsHelper.summarize(history, now);
      expect(stats.totalChecks, 4);
      expect(stats.bestHealthScore, 100);
      // Newest minus oldest: 22.9 - 27.0 = -4.1
      expect(stats.bmiChangeSinceFirst, closeTo(-4.1, 1e-9));
      // December 2026 only — last December does not count.
      expect(stats.checksThisMonth, 2);
    });
  });

  group('HistoryStatsHelper.toCsv', () {
    test('header plus oldest-first rows with real values', () {
      final List<BodyResult> history = <BodyResult>[
        _check(bmi: 22.9, score: 100, date: DateTime(2026, 12, 6, 14, 30)),
        _check(bmi: 26.1, score: 88, date: DateTime(2026, 11, 20, 9, 5)),
      ];
      final List<String> lines =
          HistoryStatsHelper.toCsv(history).trim().split('\n');
      expect(lines, hasLength(3));
      expect(
        lines.first,
        'date,bmi,category,health_score,bmr_kcal,tdee_kcal,'
        'body_fat_percent,weight_kg,waist_cm,target_weight_kg',
      );
      // Oldest check first.
      expect(
        lines[1],
        '2026-11-20T09:05:00.000,26.1,Normal,88,1674,2594,16.5,70,80,68',
      );
      expect(
        lines[2],
        '2026-12-06T14:30:00.000,22.9,Normal,100,1674,2594,16.5,70,80,68',
      );
    });

    test('old checks leave weight, waist and target blank', () {
      final List<BodyResult> history = <BodyResult>[
        _check(
          bmi: 22.9,
          score: 100,
          date: DateTime(2026, 12, 6, 14, 30),
          weightKg: null,
          waistCm: null,
          targetWeight: null,
        ),
      ];
      final List<String> lines =
          HistoryStatsHelper.toCsv(history).trim().split('\n');
      expect(lines[1].endsWith(',16.5,,,'), isTrue);
    });
  });

  group('BodyResult.bodyFatCategory', () {
    String? category(double bodyFat, {bool? isMale = true}) {
      return _check(
        bmi: 22.9,
        score: 100,
        date: DateTime(2026, 12, 6),
        bodyFat: bodyFat,
        isMale: isMale,
      ).bodyFatCategory;
    }

    test('male ACE boundaries', () {
      expect(category(5.9), 'Essential');
      expect(category(6), 'Athletic');
      expect(category(13.9), 'Athletic');
      expect(category(14), 'Fitness');
      expect(category(17.9), 'Fitness');
      expect(category(18), 'Average');
      expect(category(24.9), 'Average');
      expect(category(25), 'Obese');
    });

    test('female ACE boundaries', () {
      expect(category(13.9, isMale: false), 'Essential');
      expect(category(14, isMale: false), 'Athletic');
      expect(category(20.9, isMale: false), 'Athletic');
      expect(category(21, isMale: false), 'Fitness');
      expect(category(24.9, isMale: false), 'Fitness');
      expect(category(25, isMale: false), 'Average');
      expect(category(31.9, isMale: false), 'Average');
      expect(category(32, isMale: false), 'Obese');
    });

    test('unknown sex on old checks gives no category', () {
      expect(category(16.5, isMale: null), isNull);
    });
  });
}
