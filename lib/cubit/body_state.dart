import 'package:bodylab/core/helpers/app_units_formatter.dart';
import 'package:flutter/material.dart';

enum ActivityLevel { sedentary, light, moderate, active, athlete }

extension ActivityLevelX on ActivityLevel {
  double get factor {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.725;
      case ActivityLevel.athlete:
        return 1.9;
    }
  }

  String get label {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.light:
        return 'Lightly active';
      case ActivityLevel.moderate:
        return 'Moderately active';
      case ActivityLevel.active:
        return 'Very active';
      case ActivityLevel.athlete:
        return 'Athlete';
    }
  }

  String get description {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Little or no exercise';
      case ActivityLevel.light:
        return 'Exercise 1-3 days a week';
      case ActivityLevel.moderate:
        return 'Exercise 3-5 days a week';
      case ActivityLevel.active:
        return 'Exercise 6-7 days a week';
      case ActivityLevel.athlete:
        return 'Hard training twice a day';
    }
  }
}

class BodyResult {
  const BodyResult({
    required this.bmi,
    required this.bmr,
    required this.tdee,
    required this.idealWeightMin,
    required this.idealWeightMax,
    required this.bodyFat,
    required this.healthScore,
    required this.category,
    required this.categoryColor,
    required this.interpretation,
    required this.tips,
    required this.date,
    required this.waterLiters,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    this.whtr,
    this.bmiDelta,
    this.targetWeight,
    this.kgToGoal,
    this.weightKg,
    this.waistCm,
    this.isMale,
  });

  factory BodyResult.fromJson(Map<String, dynamic> json) {
    return BodyResult(
      bmi: (json['bmi'] as num).toDouble(),
      bmr: json['bmr'] as int,
      tdee: json['tdee'] as int,
      idealWeightMin: (json['idealWeightMin'] as num).toDouble(),
      idealWeightMax: (json['idealWeightMax'] as num).toDouble(),
      bodyFat: (json['bodyFat'] as num).toDouble(),
      healthScore: json['healthScore'] as int,
      category: json['category'] as String,
      categoryColor: Color(json['categoryColor'] as int),
      interpretation: json['interpretation'] as String,
      tips: (json['tips'] as List).map((e) => e.toString()).toList(),
      date: DateTime.parse(json['date'] as String),
      waterLiters: (json['waterLiters'] as num?)?.toDouble() ?? 0,
      proteinGrams: json['proteinGrams'] as int? ?? 0,
      carbsGrams: json['carbsGrams'] as int? ?? 0,
      fatGrams: json['fatGrams'] as int? ?? 0,
      whtr: (json['whtr'] as num?)?.toDouble(),
      bmiDelta: (json['bmiDelta'] as num?)?.toDouble(),
      targetWeight: json['targetWeight'] as int?,
      kgToGoal: (json['kgToGoal'] as num?)?.toDouble(),
      weightKg: json['weightKg'] as int?,
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      isMale: json['isMale'] as bool?,
    );
  }

  final double bmi;
  final int bmr;
  final int tdee;
  final double idealWeightMin;
  final double idealWeightMax;
  final double bodyFat;
  final int healthScore;
  final String category;
  final Color categoryColor;
  final String interpretation;
  final List<String> tips;
  final DateTime date;

  /// Recommended daily water intake in liters (35 ml per kg).
  final double waterLiters;

  /// Daily macros in grams, split 30% protein / 40% carbs / 30% fat of TDEE.
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

  /// Waist-to-height ratio, null when no waist was entered.
  final double? whtr;

  /// BMI change vs the previous check, null on the first check.
  final double? bmiDelta;

  /// Target weight the user set, null when unset.
  final int? targetWeight;

  /// Current weight minus target weight (positive = to lose).
  final double? kgToGoal;

  /// Weight at check time in kg. Null on checks saved before this
  /// field existed; history stats and CSV leave those blank rather
  /// than guessing.
  final int? weightKg;

  /// Waist at check time in cm, null when not entered or on old
  /// checks saved before this field existed.
  final double? waistCm;

  /// Sex at check time, needed for the body-fat category ranges.
  /// Null on old checks, which then show no category label.
  final bool? isMale;

  /// Body-fat category from the standard ACE ranges (sex-specific).
  /// Null when [isMale] is unknown (old saved checks).
  String? get bodyFatCategory {
    final bool? male = isMale;
    if (male == null) {
      return null;
    }
    if (male) {
      if (bodyFat < 6) {
        return 'Essential';
      }
      if (bodyFat < 14) {
        return 'Athletic';
      }
      if (bodyFat < 18) {
        return 'Fitness';
      }
      if (bodyFat < 25) {
        return 'Average';
      }
      return 'Obese';
    }
    if (bodyFat < 14) {
      return 'Essential';
    }
    if (bodyFat < 21) {
      return 'Athletic';
    }
    if (bodyFat < 25) {
      return 'Fitness';
    }
    if (bodyFat < 32) {
      return 'Average';
    }
    return 'Obese';
  }

  /// Daily calorie target for steady weight loss (floored at 1200 kcal).
  int get loseCalories => (tdee - 500).clamp(1200, 100000);

  /// Daily calorie target to maintain current weight.
  int get maintainCalories => tdee;

  /// Daily calorie target for steady weight gain.
  int get gainCalories => tdee + 500;

  /// Waist-to-height ratio category (< 0.5 healthy, <= 0.6 watch it,
  /// > 0.6 high).
  String? get whtrCategory {
    final double? ratio = whtr;
    if (ratio == null) {
      return null;
    }
    if (ratio < 0.5) {
      return 'healthy';
    }
    if (ratio <= 0.6) {
      return 'watch it';
    }
    return 'high';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bmi': bmi,
      'bmr': bmr,
      'tdee': tdee,
      'idealWeightMin': idealWeightMin,
      'idealWeightMax': idealWeightMax,
      'bodyFat': bodyFat,
      'healthScore': healthScore,
      'category': category,
      'categoryColor': categoryColor.toARGB32(),
      'interpretation': interpretation,
      'tips': tips,
      'date': date.toIso8601String(),
      'waterLiters': waterLiters,
      'proteinGrams': proteinGrams,
      'carbsGrams': carbsGrams,
      'fatGrams': fatGrams,
      'whtr': whtr,
      'bmiDelta': bmiDelta,
      'targetWeight': targetWeight,
      'kgToGoal': kgToGoal,
      'weightKg': weightKg,
      'waistCm': waistCm,
      'isMale': isMale,
    };
  }
}

/// One quick weight-log entry: a calendar day and the weight in kg
/// (internal values stay metric; the UI converts for display).
///
/// Persisted by BodyCubit under `bodylab_weight_log_v1` as a JSON
/// list, newest first, capped at 100 entries. One entry per calendar
/// day — logging again on the same day replaces that day's weight.
class WeightLogEntry {
  const WeightLogEntry({required this.date, required this.weightKg});

  factory WeightLogEntry.fromJson(Map<String, dynamic> json) {
    return WeightLogEntry(
      date: DateTime.parse(json['date'] as String),
      weightKg: (json['weightKg'] as num).toDouble(),
    );
  }

  final DateTime date;
  final double weightKg;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': date.toIso8601String(),
      'weightKg': weightKg,
    };
  }
}

class BodyState {
  const BodyState({
    this.isMale = true,
    this.age = 25,
    this.weight = 70,
    this.height = 175,
    this.activity = ActivityLevel.moderate,
    this.targetWeight,
    this.waist = 0,
    this.result,
    this.history = const [],
    this.isReady = false,
    this.isCalculating = false,
    this.waterByDay = const <String, int>{},
    this.units = AppUnits.metric,
    this.weightLog = const <WeightLogEntry>[],
  });

  final bool isMale;
  final int age;
  final int weight;
  final double height;
  final ActivityLevel activity;

  /// Target weight in kg, null when the user has not set one.
  final int? targetWeight;

  /// Waist circumference in cm, 0 means not set.
  final double waist;

  final BodyResult? result;
  final List<BodyResult> history;

  /// False until saved inputs/history finish loading; tabs show shimmer
  /// skeletons while this is false.
  final bool isReady;

  /// True while a calculation is running and being saved; the result
  /// screen shows a shimmer skeleton reveal while this is true.
  final bool isCalculating;

  /// Water intake in milliliters per calendar day (`yyyy-MM-dd`).
  final Map<String, int> waterByDay;

  /// Display unit system; internal values always stay metric.
  final AppUnits units;

  /// Quick weight-log entries, newest first (cap 100).
  final List<WeightLogEntry> weightLog;

  BodyState copyWith({
    bool? isMale,
    int? age,
    int? weight,
    double? height,
    ActivityLevel? activity,
    int? targetWeight,
    bool clearTargetWeight = false,
    double? waist,
    BodyResult? result,
    List<BodyResult>? history,
    bool? isReady,
    bool? isCalculating,
    Map<String, int>? waterByDay,
    AppUnits? units,
    List<WeightLogEntry>? weightLog,
    bool clearResult = false,
  }) {
    return BodyState(
      isMale: isMale ?? this.isMale,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      activity: activity ?? this.activity,
      targetWeight: clearTargetWeight
          ? null
          : (targetWeight ?? this.targetWeight),
      waist: waist ?? this.waist,
      result: clearResult ? null : (result ?? this.result),
      history: history ?? this.history,
      isReady: isReady ?? this.isReady,
      isCalculating: isCalculating ?? this.isCalculating,
      waterByDay: waterByDay ?? this.waterByDay,
      units: units ?? this.units,
      weightLog: weightLog ?? this.weightLog,
    );
  }
}
