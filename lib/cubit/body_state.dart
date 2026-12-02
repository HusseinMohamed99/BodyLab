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
  });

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
}

class BodyState {
  const BodyState({
    this.isMale = true,
    this.age = 25,
    this.weight = 70,
    this.height = 175,
    this.activity = ActivityLevel.moderate,
    this.result,
    this.history = const [],
  });

  final bool isMale;
  final int age;
  final int weight;
  final double height;
  final ActivityLevel activity;
  final BodyResult? result;
  final List<BodyResult> history;

  BodyState copyWith({
    bool? isMale,
    int? age,
    int? weight,
    double? height,
    ActivityLevel? activity,
    BodyResult? result,
    List<BodyResult>? history,
  }) {
    return BodyState(
      isMale: isMale ?? this.isMale,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      activity: activity ?? this.activity,
      result: result ?? this.result,
      history: history ?? this.history,
    );
  }
}
