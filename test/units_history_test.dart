// ignore_for_file: type=lint
import 'package:bodylab/core/helpers/app_units_formatter.dart';
import 'package:bodylab/core/helpers/history_stats_helper.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

BodyResult _result({
  required DateTime date,
  double bmi = 22.9,
  int healthScore = 100,
  double bodyFat = 16.5,
  int? weightKg,
  double? waistCm,
  bool? isMale,
}) {
  return BodyResult(
    bmi: bmi,
    bmr: 1674,
    tdee: 2594,
    idealWeightMin: 56.7,
    idealWeightMax: 76.3,
    bodyFat: bodyFat,
    healthScore: healthScore,
    category: 'Normal',
    categoryColor: const Color(0xFF3DDC84),
    interpretation: 'Right in the healthy zone. Nice work.',
    tips: const <String>['Keep moving.'],
    date: date,
    waterLiters: 2.5,
    proteinGrams: 195,
    carbsGrams: 259,
    fatGrams: 86,
    weightKg: weightKg,
    waistCm: waistCm,
    isMale: isMale,
  );
}

void main() {
  group('AppUnitsFormatter', () {
    test('conversion factors round-trip', () {
      expect(AppUnitsFormatter.kgToLb(70), closeTo(154.3234, 0.001));
      expect(
        AppUnitsFormatter.lbToKg(AppUnitsFormatter.kgToLb(70)),
        closeTo(70, 0.0001),
      );
      expect(AppUnitsFormatter.cmToInches(175), closeTo(68.8977, 0.001));
      expect(
        AppUnitsFormatter.inchesToCm(AppUnitsFormatter.cmToInches(175)),
        closeTo(175, 0.0001),
      );
    });

    test('metric formatting is unchanged', () {
      expect(
        AppUnitsFormatter.weightValue(70, AppUnits.metric),
        '70',
      );
      expect(AppUnitsFormatter.weightUnit(AppUnits.metric), 'kg');
      expect(
        AppUnitsFormatter.weightDelta(2, AppUnits.metric),
        '2.0 kg',
      );
      expect(
        AppUnitsFormatter.heightValue(175, AppUnits.metric),
        '175',
      );
      expect(
        AppUnitsFormatter.waistValue(80, AppUnits.metric),
        '80 cm',
      );
      expect(
        AppUnitsFormatter.weightRange(56.7, 76.3, AppUnits.metric),
        '56.7 – 76.3',
      );
    });

    test('imperial formatting converts at the edge', () {
      expect(
        AppUnitsFormatter.weightValue(70, AppUnits.imperial),
        '154',
      );
      expect(AppUnitsFormatter.weightUnit(AppUnits.imperial), 'lb');
      expect(
        AppUnitsFormatter.weightDelta(2, AppUnits.imperial),
        '4.4 lb',
      );
      expect(
        AppUnitsFormatter.heightValue(175, AppUnits.imperial),
        '5\'9"',
      );
      expect(
        AppUnitsFormatter.heightValue(120, AppUnits.imperial),
        '3\'11"',
      );
      expect(
        AppUnitsFormatter.waistValue(80, AppUnits.imperial),
        '31.5 in',
      );
      expect(
        AppUnitsFormatter.weightRange(56.7, 76.3, AppUnits.imperial),
        '125 – 168',
      );
    });

    test('persisted name parses defensively', () {
      expect(AppUnits.fromName('imperial'), AppUnits.imperial);
      expect(AppUnits.fromName('metric'), AppUnits.metric);
      expect(AppUnits.fromName(null), AppUnits.metric);
      expect(AppUnits.fromName('stones'), AppUnits.metric);
    });
  });

  group('body fat category', () {
    test('male ranges', () {
      String? category(double fat) => _result(
            date: DateTime(2026, 12, 8),
            bodyFat: fat,
            isMale: true,
          ).bodyFatCategory;
      expect(category(4), 'Essential');
      expect(category(10), 'Athletic');
      expect(category(16.5), 'Fitness');
      expect(category(20), 'Average');
      expect(category(28), 'Obese');
    });

    test('female ranges', () {
      String? category(double fat) => _result(
            date: DateTime(2026, 12, 8),
            bodyFat: fat,
            isMale: false,
          ).bodyFatCategory;
      expect(category(12), 'Essential');
      expect(category(18), 'Athletic');
      expect(category(22), 'Fitness');
      expect(category(28), 'Average');
      expect(category(35), 'Obese');
    });

    test('old checks without sex show no category', () {
      expect(
        _result(date: DateTime(2026, 12, 8)).bodyFatCategory,
        isNull,
      );
    });
  });

  group('HistoryStatsHelper', () {
    test('summarizes totals, best score, change, this month', () {
      final List<BodyResult> history = <BodyResult>[
        _result(
          date: DateTime(2026, 12, 6),
          bmi: 22.4,
          healthScore: 100,
        ),
        _result(
          date: DateTime(2026, 11, 20),
          bmi: 26.1,
          healthScore: 94,
        ),
      ];
      final HistoryStats stats = HistoryStatsHelper.summarize(
        history,
        DateTime(2026, 12, 8),
      );
      expect(stats.totalChecks, 2);
      expect(stats.bestHealthScore, 100);
      expect(stats.bmiChangeSinceFirst, closeTo(-3.7, 0.001));
      expect(stats.checksThisMonth, 1);
    });

    test('single check has no BMI change; empty is all zero', () {
      final HistoryStats single = HistoryStatsHelper.summarize(
        <BodyResult>[_result(date: DateTime(2026, 12, 6))],
        DateTime(2026, 12, 8),
      );
      expect(single.bmiChangeSinceFirst, isNull);

      final HistoryStats empty = HistoryStatsHelper.summarize(
        const <BodyResult>[],
        DateTime(2026, 12, 8),
      );
      expect(empty.totalChecks, 0);
      expect(empty.bestHealthScore, 0);
      expect(empty.checksThisMonth, 0);
    });

    test('CSV is chronological with blanks for old checks', () {
      final List<BodyResult> history = <BodyResult>[
        _result(
          date: DateTime(2026, 12, 6, 14, 30),
          bmi: 22.4,
          weightKg: 70,
          waistCm: 80,
          isMale: true,
        ),
        _result(date: DateTime(2026, 11, 20, 9, 5), bmi: 26.1),
      ];
      final List<String> lines =
          HistoryStatsHelper.toCsv(history).trim().split('\n');
      expect(lines.length, 3);
      expect(
        lines.first,
        'date,bmi,category,health_score,bmr_kcal,tdee_kcal,'
        'body_fat_percent,weight_kg,waist_cm,target_weight_kg',
      );
      expect(lines[1], contains('2026-11-20'));
      expect(lines[1], endsWith(',,,'));
      expect(lines[2], contains('2026-12-06'));
      expect(lines[2], contains(',70,80,'));
    });

    test('result JSON round-trips new fields, old JSON still loads', () {
      final BodyResult withFields = _result(
        date: DateTime(2026, 12, 6),
        weightKg: 70,
        waistCm: 80,
        isMale: true,
      );
      final BodyResult restored =
          BodyResult.fromJson(withFields.toJson());
      expect(restored.weightKg, 70);
      expect(restored.waistCm, 80);
      expect(restored.isMale, isTrue);

      final Map<String, dynamic> oldJson = withFields.toJson()
        ..remove('weightKg')
        ..remove('waistCm')
        ..remove('isMale');
      final BodyResult old = BodyResult.fromJson(oldJson);
      expect(old.weightKg, isNull);
      expect(old.waistCm, isNull);
      expect(old.isMale, isNull);
    });
  });
}
