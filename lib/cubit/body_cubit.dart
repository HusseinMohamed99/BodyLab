part of './../core/helpers/export_manager/export_manager.dart';

class BodyCubit extends Cubit<BodyState> {
  BodyCubit() : super(const BodyState()) {
    _initFuture = _loadSaved();
  }

  static BodyCubit get(BuildContext context) =>
      BlocProvider.of<BodyCubit>(context);

  static const String _historyKey = 'bodylab_history_v1';
  static const String _inputsKey = 'bodylab_inputs_v1';
  static const String _waterKey = 'bodylab_water_v1';
  static const String _unitsKey = 'bodylab_units_v1';
  static const String _weightLogKey = 'bodylab_weight_log_v1';

  late final Future<void> _initFuture;

  void changeGender(bool isMale) => emit(state.copyWith(isMale: isMale));

  void setHeight(double height) =>
      emit(state.copyWith(height: height.clamp(120, 220).toDouble()));

  void setActivity(ActivityLevel activity) =>
      emit(state.copyWith(activity: activity));

  void setWaist(double waist) =>
      emit(state.copyWith(waist: waist.clamp(0, 150).toDouble()));

  /// Switches the display unit system and persists the choice.
  /// Internal values stay metric; only rendering converts.
  Future<void> setUnits(AppUnits units) async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    emit(state.copyWith(units: units));
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_unitsKey, units.name);
    } catch (_) {
      // Saving is best-effort — the in-memory choice still works.
    }
  }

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

  void incrementTarget() {
    final int base = state.targetWeight ?? state.weight;
    if (base < 250) {
      emit(state.copyWith(targetWeight: base + 1));
    }
  }

  void decrementTarget() {
    final int base = state.targetWeight ?? state.weight;
    if (base > 30) {
      emit(state.copyWith(targetWeight: base - 1));
    }
  }

  void clearTarget() {
    emit(state.copyWith(clearTargetWeight: true));
  }

  Future<void> clearHistory() async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    emit(state.copyWith(history: const []));
    await _save();
  }

  /// Logs [ml] more water for today (negative removes).
  Future<void> addWater(int ml) async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    final DateTime today = DateTime.now();
    final int next = WaterMath.mlOn(state.waterByDay, today) + ml;
    emit(
      state.copyWith(
        waterByDay: WaterMath.withIntake(state.waterByDay, today, next),
      ),
    );
    await _saveWater();
  }

  /// Sets today's intake to exactly [glasses] glasses.
  Future<void> setWaterGlasses(int glasses) async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        waterByDay: WaterMath.withIntake(
          state.waterByDay,
          DateTime.now(),
          glasses * WaterMath.glassMl,
        ),
      ),
    );
    await _saveWater();
  }

  /// Logs [weightKg] for [date] (today by default) in the quick
  /// weight log. Same-day logging replaces that day's entry; the log
  /// stays newest first and capped (see [WeightLogMath]).
  Future<void> logWeight(double weightKg, {DateTime? date}) async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        weightLog: WeightLogMath.withEntry(
          state.weightLog,
          date ?? DateTime.now(),
          weightKg.clamp(30, 250).toDouble(),
        ),
      ),
    );
    await _saveWeightLog();
  }

  /// Removes the weight-log entry on [date]'s calendar day.
  Future<void> deleteWeightEntry(DateTime date) async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        weightLog: WeightLogMath.withoutEntry(state.weightLog, date),
      ),
    );
    await _saveWeightLog();
  }

  /// Deletes every user dataset: inputs, check history, water
  /// intake, and the weight log. The onboarding-seen flag and the
  /// unit preference are kept — they are preferences, not data, and
  /// re-showing onboarding after a data wipe would just annoy.
  Future<void> clearAllData() async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    final AppUnits units = state.units;
    emit(BodyState(isReady: true, units: units));
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_inputsKey);
      await prefs.remove(_historyKey);
      await prefs.remove(_waterKey);
      await prefs.remove(_weightLogKey);
    } catch (_) {
      // Best-effort — in-memory state is already cleared.
    }
  }

  /// Restores a validated backup wholesale: inputs, history, water,
  /// weight log, units and language replace the current data and are
  /// persisted. [data] only exists when BackupHelper.tryParse fully
  /// validated the file, so this never half-applies.
  Future<void> restoreBackup(BackupData data) async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    emit(
      BodyState(
        isMale: data.isMale,
        age: data.age,
        weight: data.weight,
        height: data.height,
        activity: data.activity,
        targetWeight: data.targetWeight,
        waist: data.waist,
        history: data.history,
        isReady: true,
        waterByDay: data.waterByDay,
        units: data.units,
        weightLog: data.weightLog,
      ),
    );
    await _save();
    await _saveWater();
    await _saveWeightLog();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_unitsKey, data.units.name);
    } catch (_) {
      // Best-effort — in-memory restore already applied.
    }
    final AppLanguage? language = data.language;
    if (language != null) {
      await LanguageController.setLanguage(language);
    }
  }

  Future<void> calculate() async {
    if (!isClosed) {
      emit(state.copyWith(isCalculating: true));
    }
    try {
      await _calculateAndSave();
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isCalculating: false));
      }
    }
  }

  Future<void> _calculateAndSave() async {
    await _initFuture;
    if (isClosed) {
      return;
    }
    final double heightM = state.height / 100;
    final double bmi = state.weight / pow(heightM, 2);
    final double bmr = _bmr();
    final int tdee = (bmr * state.activity.factor).round();
    final double idealMin = 18.5 * heightM * heightM;
    final double idealMax = 24.9 * heightM * heightM;
    final double bodyFat = _bodyFat(bmi);
    final int score = _healthScore(bmi);
    final Map<String, dynamic> category = _category(bmi);
    // Delta vs the previous check: the in-session result when present,
    // otherwise the newest saved check (history is newest first) so the
    // badge survives an app restart.
    final double? previousBmi =
        state.result?.bmi ?? state.history.firstOrNull?.bmi;
    final double? whtr = state.waist > 0 ? state.waist / state.height : null;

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
      waterLiters: state.weight * 35 / 1000,
      proteinGrams: (tdee * 0.30 / 4).round(),
      carbsGrams: (tdee * 0.40 / 4).round(),
      fatGrams: (tdee * 0.30 / 9).round(),
      whtr: whtr,
      bmiDelta: previousBmi == null ? null : bmi - previousBmi,
      targetWeight: state.targetWeight,
      kgToGoal: state.targetWeight == null
          ? null
          : (state.weight - state.targetWeight!).toDouble(),
      weightKg: state.weight,
      waistCm: state.waist > 0 ? state.waist : null,
      isMale: state.isMale,
    );

    final List<BodyResult> history = <BodyResult>[result, ...state.history];
    emit(
      state.copyWith(
        result: result,
        history: history.length > 20 ? history.sublist(0, 20) : history,
      ),
    );
    await _save();
  }

  /// Wrong-typed saved values (e.g. a string where a number belongs)
  /// read as null so the field falls back instead of throwing.
  static int? _savedInt(Object? value) => value is num ? value.toInt() : null;

  static double? _savedDouble(Object? value) =>
      value is num ? value.toDouble() : null;

  Future<void> _loadSaved() async {
    // Snapshot the state this cubit started with, synchronously, before
    // the first await: if the user edits anything while the saved data
    // is still loading, those edits win and are not overwritten below.
    final BodyState initial = state;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? inputsRaw = prefs.getString(_inputsKey);
      final String? historyRaw = prefs.getString(_historyKey);
      final String? waterRaw = prefs.getString(_waterKey);
      final String? weightLogRaw = prefs.getString(_weightLogKey);
      final AppUnits savedUnits = AppUnits.fromName(prefs.getString(_unitsKey));

      // Each saved section parses in isolation: one corrupted key
      // (bad JSON, wrong types) falls back to its empty default and
      // never takes the other sections down with it.
      Map<String, int> waterByDay = const <String, int>{};
      if (waterRaw != null && waterRaw.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded =
              jsonDecode(waterRaw) as Map<String, dynamic>;
          waterByDay = WaterMath.prune(
            decoded.map(
              (String key, dynamic value) =>
                  MapEntry<String, int>(key, (value as num).toInt()),
            ),
            DateTime.now(),
          );
        } catch (_) {
          waterByDay = const <String, int>{};
        }
      }

      List<WeightLogEntry> weightLog = const <WeightLogEntry>[];
      if (weightLogRaw != null && weightLogRaw.isNotEmpty) {
        try {
          final List<dynamic> decoded =
              jsonDecode(weightLogRaw) as List<dynamic>;
          weightLog = decoded
              .map((e) {
                try {
                  return WeightLogEntry.fromJson(e as Map<String, dynamic>);
                } catch (_) {
                  return null;
                }
              })
              .whereType<WeightLogEntry>()
              .toList();
          if (weightLog.length > WeightLogMath.maxEntries) {
            weightLog = weightLog.sublist(0, WeightLogMath.maxEntries);
          }
        } catch (_) {
          weightLog = const <WeightLogEntry>[];
        }
      }

      List<BodyResult> history = const [];
      if (historyRaw != null && historyRaw.isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(historyRaw) as List<dynamic>;
          history = decoded
              .map((e) {
                try {
                  return BodyResult.fromJson(e as Map<String, dynamic>);
                } catch (_) {
                  return null;
                }
              })
              .whereType<BodyResult>()
              .toList();
        } catch (_) {
          history = const [];
        }
      }

      Map<String, dynamic>? inputs;
      if (inputsRaw != null && inputsRaw.isNotEmpty) {
        try {
          inputs = jsonDecode(inputsRaw) as Map<String, dynamic>;
        } catch (_) {
          inputs = null;
        }
      }
      if (inputs == null) {
        if (!isClosed) {
          emit(
            state.copyWith(
              history: history,
              waterByDay: waterByDay,
              weightLog: weightLog,
              units: state.units == initial.units ? savedUnits : state.units,
            ),
          );
        }
        return;
      }

      // Clamp every saved value to the input widgets' valid ranges so a
      // corrupt or out-of-range saved value can never crash a Slider
      // (height 120–220, waist 0–150) or divide by zero.
      final bool savedIsMale = inputs['isMale'] is bool
          ? inputs['isMale'] as bool
          : initial.isMale;
      final int savedAge = (_savedInt(inputs['age']) ?? initial.age)
          .clamp(10, 100)
          .toInt();
      final int savedWeight = (_savedInt(inputs['weight']) ?? initial.weight)
          .clamp(30, 250)
          .toInt();
      final double savedHeight =
          (_savedDouble(inputs['height']) ?? initial.height)
              .clamp(120, 220)
              .toDouble();
      final ActivityLevel savedActivity =
          ActivityLevel.values[((inputs['activity'] as num?)?.toInt() ??
                  initial.activity.index)
              .clamp(0, ActivityLevel.values.length - 1)];
      final int? savedTargetWeight = _savedInt(inputs['targetWeight']);
      final int? clampedTargetWeight = savedTargetWeight
          ?.clamp(30, 250)
          .toInt();
      final double savedWaist = (_savedDouble(inputs['waist']) ?? 0)
          .clamp(0, 150)
          .toDouble();
      if (isClosed) {
        return;
      }
      // Apply each saved field only if the user has not already changed
      // it since this cubit was created.
      final BodyState current = state;
      emit(
        current.copyWith(
          isMale: current.isMale == initial.isMale
              ? savedIsMale
              : current.isMale,
          age: current.age == initial.age ? savedAge : current.age,
          weight: current.weight == initial.weight
              ? savedWeight
              : current.weight,
          height: current.height == initial.height
              ? savedHeight
              : current.height,
          activity: current.activity == initial.activity
              ? savedActivity
              : current.activity,
          targetWeight: current.targetWeight == initial.targetWeight
              ? clampedTargetWeight
              : current.targetWeight,
          waist: current.waist == initial.waist ? savedWaist : current.waist,
          history: history,
          waterByDay: waterByDay,
          weightLog: weightLog,
          units: current.units == initial.units ? savedUnits : current.units,
        ),
      );
    } catch (_) {
      // Saved data is corrupt or unavailable — start fresh.
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isReady: true));
      }
    }
  }

  Future<void> _save() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _historyKey,
        jsonEncode(state.history.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _inputsKey,
        jsonEncode(<String, dynamic>{
          'isMale': state.isMale,
          'age': state.age,
          'weight': state.weight,
          'height': state.height,
          'activity': state.activity.index,
          'targetWeight': state.targetWeight,
          'waist': state.waist,
        }),
      );
    } catch (_) {
      // Saving is best-effort — the in-memory result still works.
    }
  }

  Future<void> _saveWater() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_waterKey, jsonEncode(state.waterByDay));
    } catch (_) {
      // Saving is best-effort — the in-memory intake still works.
    }
  }

  Future<void> _saveWeightLog() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _weightLogKey,
        jsonEncode(state.weightLog.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Saving is best-effort — the in-memory log still works.
    }
  }

  double _bmr() {
    // Mifflin-St Jeor equation.
    final double base = 10 * state.weight + 6.25 * state.height - 5 * state.age;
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
    return (100 - distance * 5).clamp(25, 100).round();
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
