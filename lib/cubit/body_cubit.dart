part of './../core/helpers/export_manager/export_manager.dart';

class BodyCubit extends Cubit<BodyState> {
  BodyCubit() : super(const BodyState());

  static BodyCubit get(BuildContext context) =>
      BlocProvider.of<BodyCubit>(context);

  void changeGender(bool isMale) => emit(state.copyWith(isMale: isMale));

  void setHeight(double height) =>
      emit(state.copyWith(height: height.clamp(120, 220).toDouble()));

  void setActivity(ActivityLevel activity) =>
      emit(state.copyWith(activity: activity));

  void incrementAge() {
    if (state.age < 100) {
      emit(state.copyWith(age: state.age + 1));
    }
  }

  void decrementAge() {
    if (state.age > 10) {
      emit(state.copyWith(age: state.age - 1));
    }
  }

  void incrementWeight() {
    if (state.weight < 250) {
      emit(state.copyWith(weight: state.weight + 1));
    }
  }

  void decrementWeight() {
    if (state.weight > 30) {
      emit(state.copyWith(weight: state.weight - 1));
    }
  }

  void calculate() {
    final double heightM = state.height / 100;
    final double bmi = state.weight / pow(heightM, 2);
    final double bmr = _bmr();
    final int tdee = (bmr * state.activity.factor).round();
    final double idealMin = 18.5 * heightM * heightM;
    final double idealMax = 24.9 * heightM * heightM;
    final double bodyFat = _bodyFat(bmi);
    final int score = _healthScore(bmi);
    final Map<String, dynamic> category = _category(bmi);

    final BodyResult result = BodyResult(
      bmi: bmi,
      bmr: bmr.round(),
      tdee: tdee,
      idealWeightMin: idealMin,
      idealWeightMax: idealMax,
      bodyFat: bodyFat,
      healthScore: score,
      category: category['category'] as String,
      categoryColor: category['color'] as Color,
      interpretation: category['interpretation'] as String,
      tips: category['tips'] as List<String>,
      date: DateTime.now(),
    );

    final List<BodyResult> history = <BodyResult>[result, ...state.history];
    emit(
      state.copyWith(
        result: result,
        history: history.length > 20 ? history.sublist(0, 20) : history,
      ),
    );
  }

  double _bmr() {
    // Mifflin-St Jeor equation.
    final double base =
        10 * state.weight + 6.25 * state.height - 5 * state.age;
    return state.isMale ? base + 5 : base - 161;
  }

  double _bodyFat(double bmi) {
    // Deurenberg formula — an estimate, not a measurement.
    final double value =
        1.2 * bmi + 0.23 * state.age - 10.8 * (state.isMale ? 1 : 0) - 5.4;
    return value.clamp(3, 60).toDouble();
  }

  int _healthScore(double bmi) {
    final double distance = bmi < 18.5
        ? 18.5 - bmi
        : bmi > 24.9
            ? bmi - 24.9
            : 0;
    return (100 - distance * 5).clamp(25, 99).round();
  }

  Map<String, dynamic> _category(double bmi) {
    if (bmi < 18.5) {
      return <String, dynamic>{
        'category': 'Underweight',
        'color': ColorManager.cyanColor,
        'interpretation': 'Below the healthy range — time to fuel up.',
        'tips': <String>[
          'Add 300-500 kcal a day with nutrient-dense foods.',
          'Strength train 2-3 times a week to build muscle.',
          'Track your weight weekly, not daily.',
        ],
      };
    }
    if (bmi < 25) {
      return <String, dynamic>{
        'category': 'Normal',
        'color': ColorManager.greenColor,
        'interpretation': 'Right in the healthy zone. Nice work.',
        'tips': <String>[
          'Keep moving 150 minutes a week.',
          'Protect your sleep — 7 to 9 hours.',
          'Recheck your numbers once a month.',
        ],
      };
    }
    if (bmi < 30) {
      return <String, dynamic>{
        'category': 'Overweight',
        'color': ColorManager.orangeColor,
        'interpretation': 'Above the healthy range — small changes add up.',
        'tips': <String>[
          'Aim for a 500 kcal daily deficit — slow and steady.',
          'Walk 8-10k steps a day.',
          'Strength train twice a week to keep muscle while you lose fat.',
        ],
      };
    }
    return <String, dynamic>{
      'category': 'Obese',
      'color': ColorManager.redColor,
      'interpretation': 'Well above the healthy range — a plan will help.',
      'tips': <String>[
        'Start with a 500 kcal deficit and daily walks.',
        'Talk to a doctor or dietitian for a plan that fits you.',
        'Small wins compound — focus on this week, not the year.',
      ],
    };
  }
}
