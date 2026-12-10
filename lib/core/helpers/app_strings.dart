import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UI language the user picked (or the device default on first run).
///
/// Persisted by [LanguageController] under `bodylab_language_v1` as
/// [AppLanguage.name]. Arabic flips the whole app to RTL; numbers stay
/// Western digits in both languages, and saved data (history entries
/// store English category/interpretation/tips) is never rewritten —
/// [AppStrings] translates those canonical strings at display time.
enum AppLanguage {
  en,
  ar;

  bool get isArabic => this == AppLanguage.ar;

  TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  /// Defensive parse for the persisted value; null when unknown so the
  /// caller can fall back to the device locale.
  static AppLanguage? fromName(String? name) {
    for (final AppLanguage language in AppLanguage.values) {
      if (language.name == name) {
        return language;
      }
    }
    return null;
  }

  /// First-run default: Arabic devices get Arabic, everything else
  /// English.
  static AppLanguage fromLocale(ui.Locale locale) =>
      locale.languageCode == 'ar' ? AppLanguage.ar : AppLanguage.en;
}

/// Owns the current [AppLanguage] for the whole app.
///
/// A plain [ValueNotifier] instead of the BodyCubit because the
/// language is needed before the cubit exists (onboarding) and above
/// it (MaterialApp directionality). [BodyLabApp] listens and rebuilds
/// the tree, so every screen reading [AppStrings.current] re-renders
/// in the new language, pushed routes included.
abstract final class LanguageController {
  static const String prefsKey = 'bodylab_language_v1';

  static final ValueNotifier<AppLanguage> notifier = ValueNotifier<AppLanguage>(
    AppLanguage.fromLocale(ui.PlatformDispatcher.instance.locale),
  );

  static AppLanguage get current => notifier.value;

  /// Loads the saved choice before the first frame. Best-effort: any
  /// failure keeps the device-locale default.
  static Future<void> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AppLanguage? saved = AppLanguage.fromName(
        prefs.getString(prefsKey),
      );
      if (saved != null) {
        notifier.value = saved;
      }
    } catch (_) {
      // Keep the device-locale default.
    }
  }

  /// Switches the language everywhere and persists the choice.
  static Future<void> setLanguage(AppLanguage language) async {
    notifier.value = language;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, language.name);
    } catch (_) {
      // Saving is best-effort — the in-memory choice still works.
    }
  }
}

/// Every user-visible string in the app, English and Arabic.
///
/// Manual map instead of flutter_localizations: no new package, and
/// the app has no locale delegates to configure. English values are
/// byte-identical to the strings the app shipped with, so existing
/// tests and saved data keep matching.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get _ar => language.isArabic;

  static AppStrings get current => AppStrings(LanguageController.current);

  // ---- General ----
  String get back => _ar ? 'رجوع' : 'Back';
  String get cancel => _ar ? 'إلغاء' : 'Cancel';
  String get save => _ar ? 'حفظ' : 'Save';
  String get settings => _ar ? 'الإعدادات' : 'Settings';
  String get checkTab => _ar ? 'الفحص' : 'Check';
  String get waterTab => _ar ? 'الماء' : 'Water';
  String get historyTab => _ar ? 'السجل' : 'History';
  String get useMetricUnits =>
      _ar ? 'استخدام الوحدات المترية' : 'Use metric units';
  String get useImperialUnits =>
      _ar ? 'استخدام الوحدات الإمبراطورية' : 'Use imperial units';
  String get estimatesOnly => _ar
      ? 'تقديرات فقط — ليست نصيحة طبية.'
      : 'Estimates only — not medical advice.';

  // ---- Check ----
  String get knowYourBody => _ar ? 'اعرف جسمك.' : 'Know your body.';
  String get checkSubtitle => _ar
      ? 'مؤشر كتلة الجسم والسعرات والوزن المثالي والمزيد — بضغطة واحدة.'
      : 'BMI, calories, ideal weight and more — in one tap.';
  String get profile => _ar ? 'الملف الشخصي' : 'PROFILE';
  String get bodyMetrics => _ar ? 'قياسات الجسم' : 'BODY METRICS';
  String get activityAndGoals => _ar ? 'النشاط والأهداف' : 'ACTIVITY & GOALS';
  String get targetWeight => _ar ? 'الوزن المستهدف' : 'TARGET WEIGHT';
  String get clearGoal => _ar ? 'مسح الهدف' : 'Clear goal';
  String get clearTargetGoal =>
      _ar ? 'مسح هدف الوزن المستهدف' : 'Clear target weight goal';
  String get male => _ar ? 'ذكر' : 'Male';
  String get female => _ar ? 'أنثى' : 'Female';
  String selectGender(String title) =>
      _ar ? 'اختيار جنس $title' : 'Select $title gender';
  String get age => _ar ? 'العمر' : 'AGE';
  String get yearsUnit => _ar ? 'سنة' : 'yrs';
  String get weight => _ar ? 'الوزن' : 'WEIGHT';
  String get height => _ar ? 'الطول' : 'HEIGHT';
  String heightSemantics(String value) =>
      _ar ? 'الطول، $value' : 'Height, $value';
  String heightCmSemantics(int cm) =>
      _ar ? 'الطول بالسنتيمتر، $cm سم' : 'Height in centimeters, $cm cm';
  String bmiGaugeSemantics(String bmi) =>
      _ar ? 'مؤشر كتلة الجسم $bmi' : 'Body mass index gauge, BMI $bmi';
  String healthScoreSemantics(int score) =>
      _ar ? 'نتيجة الصحة $score من 100' : 'Health score $score out of 100';
  String macrosSemantics(int protein, int carbs, int fat, int kcal) => _ar
      ? 'توزيع المغذيات: بروتين $protein جرام، '
            'كربوهيدرات $carbs جرام، دهون $fat جرام، '
            'من $kcal سعر حراري يوميًا'
      : 'Macro split: protein $protein grams, '
            'carbs $carbs grams, fat $fat grams, '
            'of $kcal kilocalories per day';
  String bmiScaleSemantics(String bmi) => _ar
      ? 'مقياس مؤشر كتلة الجسم، قيمتك $bmi بين النطاقات الأربعة'
      : 'BMI scale bar, your BMI $bmi across the four category zones';
  String trendSemantics(int count, String first, String last) => _ar
      ? 'رسم اتجاه مؤشر كتلة الجسم عبر $count فحوصات، من $first إلى $last'
      : 'BMI trend chart over $count checks, from $first to $last';
  String waterRingSemantics(int todayMl, int goalMl, int percent) => _ar
      ? 'تقدم شرب الماء: $todayMl من $goalMl ملليلتر، $percent بالمئة من الهدف'
      : 'Water progress: $todayMl of $goalMl milliliters, '
            '$percent percent of goal';
  String get shareFailed => _ar
      ? 'تعذّرت المشاركة. حاول مرة أخرى.'
      : 'Sharing failed. Please try again.';
  String get historyCleared =>
      _ar ? 'تم مسح سجل الفحوصات.' : 'Check history cleared.';
  String get waistOptional => _ar ? 'محيط الخصر (اختياري)' : 'WAIST (OPTIONAL)';
  String get notSet => _ar ? 'غير محدد' : 'Not set';
  String get waistHint => _ar
      ? 'يُستخدم لحساب نسبة الخصر إلى الطول. حرّك المؤشر إلى 0 لتخطيه.'
      : 'Used for your waist-to-height ratio. Slide to 0 to skip it.';
  String get waistNotSetSemantics =>
      _ar ? 'محيط الخصر، غير محدد' : 'Waist circumference, not set';
  String waistSemantics(String value) =>
      _ar ? 'محيط الخصر، $value' : 'Waist circumference, $value';
  String get activityLevel => _ar ? 'مستوى النشاط' : 'ACTIVITY LEVEL';
  String decrease(String title) => _ar ? 'إنقاص $title' : 'Decrease $title';
  String increase(String title) => _ar ? 'زيادة $title' : 'Increase $title';
  String get calculateMyBody => _ar ? 'احسب جسمي' : 'Calculate my body';
  String get calculatingReport =>
      _ar ? 'جارٍ حساب تقرير الجسم' : 'Calculating body report';
  String get calculateButton => _ar ? 'احسب جسمي' : 'CALCULATE MY BODY';
  String get calculatingButton => _ar ? 'جارٍ الحساب...' : 'CALCULATING...';

  /// Activity label by [ActivityLevel] name (the enum lives in
  /// body_state.dart; passing the name keeps this file standalone).
  String activityLabel(String name) {
    if (!_ar) {
      return switch (name) {
        'sedentary' => 'Sedentary',
        'light' => 'Lightly active',
        'moderate' => 'Moderately active',
        'active' => 'Very active',
        'athlete' => 'Athlete',
        _ => name,
      };
    }
    return switch (name) {
      'sedentary' => 'قليل الحركة',
      'light' => 'نشاط خفيف',
      'moderate' => 'نشاط متوسط',
      'active' => 'نشاط عالٍ',
      'athlete' => 'رياضي',
      _ => name,
    };
  }

  String activityDescription(String name) {
    if (!_ar) {
      return switch (name) {
        'sedentary' => 'Little or no exercise',
        'light' => 'Exercise 1-3 days a week',
        'moderate' => 'Exercise 3-5 days a week',
        'active' => 'Exercise 6-7 days a week',
        'athlete' => 'Hard training twice a day',
        _ => '',
      };
    }
    return switch (name) {
      'sedentary' => 'تمرين قليل أو معدوم',
      'light' => 'تمرين 1-3 أيام في الأسبوع',
      'moderate' => 'تمرين 3-5 أيام في الأسبوع',
      'active' => 'تمرين 6-7 أيام في الأسبوع',
      'athlete' => 'تدريب مكثف مرتين يوميًا',
      _ => '',
    };
  }

  // ---- Result ----
  String get yourResult => _ar ? 'نتيجتك' : 'Your Result';
  String get noResultYet => _ar
      ? 'لا توجد نتيجة بعد — احسب أولًا.'
      : 'No result yet — calculate first.';
  String get yourNumbers => _ar ? 'أرقامك' : 'Your numbers';
  String get bmr => 'BMR';
  String get kcalPerDay => _ar ? 'سعرة / يوم' : 'kcal / day';
  String get dailyCalories => _ar ? 'السعرات اليومية' : 'Daily calories';
  String get idealWeight => _ar ? 'الوزن المثالي' : 'Ideal weight';
  String get bodyFat => _ar ? 'دهون الجسم' : 'Body fat';
  String get estimate => _ar ? 'تقدير' : 'estimate';
  String get water => _ar ? 'الماء' : 'Water';
  String get litersPerDay => _ar ? 'لتر / يوم' : 'liters / day';
  String get waistToHeight => _ar ? 'الخصر إلى الطول' : 'Waist-to-height';
  String get setWaistOnInput =>
      _ar ? 'أدخل الخصر في الإدخال' : 'set waist on input';
  String get calorieGoals => _ar ? 'أهداف السعرات' : 'Calorie goals';
  String get lose => _ar ? 'إنقاص' : 'Lose';
  String get maintain => _ar ? 'ثبات' : 'Maintain';
  String get gain => _ar ? 'زيادة' : 'Gain';
  String get kcal => _ar ? 'سعرة' : 'kcal';
  String get yourMacros => _ar ? 'عناصرك الغذائية' : 'Your macros';
  String get protein => _ar ? 'بروتين' : 'Protein';
  String get carbs => _ar ? 'كربوهيدرات' : 'Carbs';
  String get fat => _ar ? 'دهون' : 'Fat';
  String get whatToDoNext => _ar ? 'ما الخطوة التالية' : 'What to do next';
  String get shareMyResult => _ar ? 'شارك نتيجتي' : 'Share my result';
  String get checkAgain => _ar ? 'افحص مجددًا' : 'Check again';
  String get myHistory => _ar ? 'سجلي' : 'My history';
  String sinceLastCheck(String delta) =>
      _ar ? '$delta منذ آخر فحص' : '$delta since last check';
  String get healthScoreOverline => _ar ? 'درجة الصحة' : 'HEALTH SCORE';
  String get healthScore => _ar ? 'درجة الصحة' : 'Health score';
  String get healthScoreDescription => _ar
      ? 'درجة استرشادية من مؤشر كتلة جسمك — '
            '100 تعني أنك في المنطقة الصحية تمامًا.'
      : 'An indicative score from your BMI — '
            '100 means right in the healthy zone.';
  String get whereYouSit => _ar ? 'أين تقع' : 'WHERE YOU SIT';
  String get scaleUnder => _ar ? 'أقل' : 'Under';
  String get scaleNormal => _ar ? 'طبيعي' : 'Normal';
  String get scaleOver => _ar ? 'أعلى' : 'Over';
  String get scaleObese => _ar ? 'سمنة' : 'Obese';
  String yourGoal(String goal) => _ar ? 'هدفك: $goal' : 'Your goal: $goal';
  String get atYourGoal => _ar ? 'أنت عند هدفك.' : 'You are at your goal.';
  String toLose(String delta) => _ar ? '$delta للإنقاص' : '$delta to lose';
  String toGain(String delta) => _ar ? '$delta للزيادة' : '$delta to gain';
  String etaWeeks(int weeks) => _ar
      ? 'حوالي $weeks أسبوع بهذا المعدل (500 سعرة يوميًا).'
      : 'About $weeks weeks at this pace (500 kcal a day).';

  /// Translates the canonical English category stored in history.
  String category(String english) {
    if (!_ar) {
      return english;
    }
    return switch (english) {
      'Underweight' => 'نقص الوزن',
      'Normal' => 'طبيعي',
      'Overweight' => 'زيادة الوزن',
      'Obese' => 'سمنة',
      _ => english,
    };
  }

  /// Translates the canonical English interpretation stored in
  /// history; unknown text (future versions) shows as saved.
  String interpretation(String english) {
    if (!_ar) {
      return english;
    }
    return switch (english) {
      'Below the healthy range — time to fuel up.' =>
        'أقل من النطاق الصحي — وقت التغذية الجيدة.',
      'Right in the healthy zone. Nice work.' =>
        'في المنطقة الصحية تمامًا. أحسنت.',
      'Above the healthy range — small changes add up.' =>
        'أعلى من النطاق الصحي — التغييرات الصغيرة تصنع الفرق.',
      'Well above the healthy range — a plan will help.' =>
        'أعلى بكثير من النطاق الصحي — خطة واضحة ستساعدك.',
      _ => english,
    };
  }

  /// Translates one canonical English tip stored in history.
  String tip(String english) {
    if (!_ar) {
      return english;
    }
    return switch (english) {
      'Add 300-500 kcal a day with nutrient-dense foods.' =>
        'أضف 300-500 سعرة يوميًا من أطعمة غنية بالعناصر الغذائية.',
      'Strength train 2-3 times a week to build muscle.' =>
        'تدرّب على القوة 2-3 مرات أسبوعيًا لبناء العضلات.',
      'Track your weight weekly, not daily.' =>
        'تابع وزنك أسبوعيًا، لا يوميًا.',
      'Keep moving 150 minutes a week.' => 'واصل الحركة 150 دقيقة أسبوعيًا.',
      'Protect your sleep — 7 to 9 hours.' =>
        'حافظ على نومك — من 7 إلى 9 ساعات.',
      'Recheck your numbers once a month.' => 'أعد فحص أرقامك مرة كل شهر.',
      'Aim for a 500 kcal daily deficit — slow and steady.' =>
        'استهدف عجزًا قدره 500 سعرة يوميًا — ببطء وثبات.',
      'Walk 8-10k steps a day.' => 'امشِ 8-10 آلاف خطوة يوميًا.',
      'Strength train twice a week to keep muscle while you lose fat.' =>
        'تدرّب على القوة مرتين أسبوعيًا للحفاظ على العضلات أثناء إنقاص الدهون.',
      'Start with a 500 kcal deficit and daily walks.' =>
        'ابدأ بعجز 500 سعرة ومشي يومي.',
      'Talk to a doctor or dietitian for a plan that fits you.' =>
        'تحدث مع طبيب أو أخصائي تغذية لوضع خطة تناسبك.',
      'Small wins compound — focus on this week, not the year.' =>
        'الانتصارات الصغيرة تتراكم — ركّز على هذا الأسبوع، لا السنة.',
      _ => english,
    };
  }

  /// ACE body-fat category label, stored/computed in English.
  String bodyFatCategory(String? english) {
    if (english == null) {
      return estimate;
    }
    if (!_ar) {
      return english;
    }
    return switch (english) {
      'Essential' => 'أساسية',
      'Athletic' => 'رياضية',
      'Fitness' => 'لياقة',
      'Average' => 'متوسطة',
      'Obese' => 'سمنة',
      _ => english,
    };
  }

  /// Waist-to-height category label, computed in English.
  String whtrCategory(String english) {
    if (!_ar) {
      return english;
    }
    return switch (english) {
      'healthy' => 'صحي',
      'watch it' => 'انتبه',
      'high' => 'مرتفع',
      _ => english,
    };
  }

  String shareReport({
    required String bmi,
    required String category,
    required int bmr,
    required int tdee,
    required String idealMin,
    required String idealMax,
    required String bodyFat,
    required int healthScore,
  }) {
    if (_ar) {
      return 'تقرير BodyLab الخاص بي:\n'
          'مؤشر كتلة الجسم: $bmi (${this.category(category)})\n'
          'معدل الأيض الأساسي: $bmr سعرة/يوم\n'
          'السعرات اليومية: $tdee سعرة\n'
          'الوزن المثالي: $idealMin - $idealMax كجم\n'
          'دهون الجسم: ~$bodyFat%\n'
          'درجة الصحة: $healthScore/100\n'
          'تم الحساب بواسطة BodyLab';
    }
    return 'My BodyLab report:\n'
        'BMI: $bmi ($category)\n'
        'BMR: $bmr kcal/day\n'
        'Daily calories: $tdee kcal\n'
        'Ideal weight: $idealMin - $idealMax kg\n'
        'Body fat: ~$bodyFat%\n'
        'Health score: $healthScore/100\n'
        'Calculated with BodyLab';
  }

  // ---- History ----
  String get myHistoryTitle => _ar ? 'سجلي' : 'My History';
  String get clearHistoryQuestion => _ar ? 'مسح السجل؟' : 'Clear history?';
  String get clearHistoryBody => _ar
      ? 'سيؤدي هذا إلى حذف جميع الفحوصات المحفوظة. لا يمكنك التراجع.'
      : 'This deletes all saved checks. You cannot undo it.';
  String get clear => _ar ? 'مسح' : 'Clear';
  String get exportCsvTooltip =>
      _ar ? 'تصدير السجل كملف CSV' : 'Export history as CSV';
  String get clearHistoryTooltip => _ar ? 'مسح السجل' : 'Clear history';
  String get statChecks => _ar ? 'الفحوصات' : 'Checks';
  String get statBestScore => _ar ? 'أفضل درجة' : 'Best score';
  String get statBmiChange => _ar ? 'تغيّر المؤشر' : 'BMI change';
  String get statThisMonth => _ar ? 'هذا الشهر' : 'This month';
  String get noChecksYet => _ar ? 'لا فحوصات بعد' : 'No checks yet';
  String get noChecksBody => _ar
      ? 'احسب جسمك مرة واحدة وستظهر فحوصاتك هنا.'
      : 'Calculate your body once and your check-ins will '
            'show up here.';
  String get goToCheck => _ar ? 'اذهب إلى الفحص' : 'Go to Check';
  String get goToCheckSemantics =>
      _ar ? 'اذهب إلى تبويب الفحص' : 'Go to Check tab';
  String historyTileSubtitle(int tdee, int score) => _ar
      ? '$tdee سعرة / يوم  ·  $score/100 درجة'
      : '$tdee kcal / day  ·  $score/100 score';
  String get csvSubject => _ar ? 'سجل BodyLab (CSV)' : 'BodyLab history (CSV)';
  String get bmiTrend => _ar ? 'اتجاه مؤشر كتلة الجسم' : 'BMI trend';
  String checksCount(int count) => _ar ? '$count فحص' : '$count checks';
  String get healthyZone =>
      _ar ? 'المنطقة الصحية 18.5 – 24.9' : 'Healthy zone 18.5 – 24.9';
  String latestDate(String date) => _ar ? '$date · الأحدث' : '$date · Latest';

  // ---- Weight log ----
  String get weightLog => _ar ? 'سجل الوزن' : 'Weight log';
  String get logWeight => _ar ? 'سجّل الوزن' : 'Log weight';
  String get logYourWeight => _ar ? 'سجّل وزنك' : 'Log your weight';
  String get noWeightsYet => _ar
      ? 'لم تُسجَّل أوزان بعد. اضغط «سجّل الوزن» بعد قياسك القادم '
            'وشاهد الاتجاه يتكوّن.'
      : 'No weights logged yet. Tap "Log weight" after your '
            'next weigh-in and watch the trend build.';
  String sinceFirstLog(String change) =>
      _ar ? '$change منذ أول تسجيل' : '$change since first log';
  String get targetReached =>
      _ar ? 'تم بلوغ الهدف — أحسنت.' : 'Target reached — nice work.';
  String weightToGo(String delta, String target) =>
      _ar ? '$delta متبقية · الهدف $target' : '$delta to go · target $target';
  String weightPastTarget(String delta, String target) => _ar
      ? '$delta بعد الهدف · الهدف $target'
      : '$delta past target · target $target';
  String get deleteWeightEntry =>
      _ar ? 'حذف تسجيل الوزن هذا' : 'Delete this weight entry';
  String get decreaseWeight => _ar ? 'إنقاص الوزن' : 'Decrease weight';
  String get increaseWeight => _ar ? 'زيادة الوزن' : 'Increase weight';
  String get chooseWeightDate => _ar
      ? 'اختيار تاريخ تسجيل الوزن هذا'
      : 'Choose the date for this weight entry';

  // ---- Water ----
  String get waterTitle => _ar ? 'الماء' : 'Water';
  String get stayHydrated => _ar ? 'حافظ على ترطيبك.' : 'Stay hydrated.';
  String get waterGoalHint => _ar
      ? 'هدفك يعتمد على وزنك: 35 مل لكل كجم.'
      : 'Your goal is based on your weight: 35 ml per kg.';
  String setWaterGlasses(int glasses) =>
      _ar ? 'تعيين الماء إلى $glasses أكواب' : 'Set water to $glasses glasses';
  String glassesLine(int filled, int goal, int glassMl) => _ar
      ? '$filled من $goal أكواب ($glassMl مل لكل كوب)'
      : '$filled of $goal glasses ($glassMl ml each)';
  String get removeGlass => _ar ? 'إزالة كوب ماء' : 'Remove a glass of water';
  String get addGlass => _ar ? 'إضافة كوب ماء' : 'Add a glass of water';
  String get last7Days => _ar ? 'آخر 7 أيام' : 'Last 7 days';
  String mlValue(int ml) => _ar ? '$ml مل' : '$ml ml';
  String ofGoalMl(int goalMl, int percent) =>
      _ar ? 'من $goalMl مل · $percent%' : 'of $goalMl ml · $percent%';
  List<String> get dayLetters => _ar
      ? const <String>['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح']
      : const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  String get noStreakYet => _ar ? 'لا سلسلة بعد' : 'No streak yet';
  String streakTitle(int days) => _ar ? 'سلسلة $days يوم' : '$days-day streak';
  String get streakHintEmpty => _ar
      ? 'حقّق هدف الماء اليوم لبدء سلسلة.'
      : 'Hit your water goal today to start one.';
  String streakHint(int days) {
    if (_ar) {
      return 'واصل الاشتعال — حققت الهدف $days '
          '${days == 1 ? 'يوم' : 'أيام'} متتالية.';
    }
    return 'Keep it burning — goal hit $days '
        '${days == 1 ? 'day' : 'days'} in a row.';
  }

  String get bestStreak => _ar ? 'أفضل سلسلة' : 'Best streak';

  // ---- Settings ----
  String get languageTitle => _ar ? 'اللغة' : 'Language';
  String get languageName => _ar ? 'العربية' : 'English';
  String get units => _ar ? 'الوحدات' : 'Units';
  String get yourData => _ar ? 'بياناتك' : 'Your data';
  String get exportBackup => _ar ? 'تصدير نسخة احتياطية' : 'Export backup';
  String get exportBackupSubtitle => _ar
      ? 'شارك نسخة احتياطية JSON من مدخلاتك وفحوصاتك ومائك وسجل وزنك.'
      : 'Share a JSON backup of your inputs, checks, '
            'water and weight log.';
  String get importBackup => _ar ? 'استيراد نسخة احتياطية' : 'Import backup';
  String get importBackupSubtitle => _ar
      ? 'استعد نسخة BodyLab الاحتياطية JSON. تحل محل البيانات الحالية.'
      : 'Restore a BodyLab JSON backup. It replaces your current data.';
  String get importBackupQuestion =>
      _ar ? 'استيراد هذه النسخة الاحتياطية؟' : 'Import this backup?';
  String get importBackupBody => _ar
      ? 'ستحل النسخة الاحتياطية محل مدخلاتك وفحوصاتك ومائك وسجل وزنك '
            'الحالية. لا يمكنك التراجع.'
      : 'The backup will replace your current inputs, checks, water '
            'and weight log. You cannot undo it.';
  String get importAction => _ar ? 'استيراد' : 'Import';
  String get backupImported =>
      _ar ? 'تم استيراد النسخة الاحتياطية' : 'Backup imported';
  String get backupInvalid => _ar
      ? 'هذا الملف ليس نسخة BodyLab احتياطية صالحة. لم يتغير شيء.'
      : 'That file is not a valid BodyLab backup. Nothing changed.';
  String get reminders => _ar ? 'التذكيرات' : 'Reminders';
  String get waterReminder =>
      _ar ? 'تذكير الماء اليومي' : 'Daily water reminder';
  String get weightReminder =>
      _ar ? 'تذكير الوزن الأسبوعي' : 'Weekly weight reminder';
  String get remindersLocalOnly => _ar
      ? 'تذكيرات محلية على هذا الجهاز فقط — لا شيء يغادر هاتفك.'
      : 'Local reminders on this device only — nothing leaves your phone.';
  String get reminderPermissionDenied => _ar
      ? 'إذن الإشعارات مرفوض، لذا لا يمكن جدولة التذكيرات.'
      : 'Notification permission denied, so reminders cannot be scheduled.';
  String get waterReminderTitle => _ar ? 'حان وقت الماء' : 'Time for water';
  String get waterReminderBody => _ar
      ? 'اشرب كوبًا وسجّله في BodyLab.'
      : 'Drink a glass and log it in BodyLab.';
  String get weightReminderTitle => _ar ? 'سجّل وزنك' : 'Log your weight';
  String get weightReminderBody => _ar
      ? 'تسجيل أسبوعي سريع يبقي تقدمك واضحًا.'
      : 'A quick weekly log keeps your progress clear.';
  String reminderAt(String time) => _ar ? 'الساعة $time' : 'At $time';
  String get changeTime => _ar ? 'تغيير الوقت' : 'Change time';
  String get clearAllData => _ar ? 'مسح جميع البيانات' : 'Clear all data';
  String get clearAllDataSubtitle => _ar
      ? 'حذف المدخلات والفحوصات والماء وسجل الوزن من هذا الجهاز.'
      : 'Delete inputs, checks, water and weight log '
            'from this device.';
  String get about => _ar ? 'حول' : 'About';
  String versionLine(String version) => _ar
      ? 'الإصدار $version · اعرف جسمك.'
      : 'Version $version · Know your body.';
  String get privacyPromptTitle => _ar ? 'خصوصيتك أولًا' : 'Your privacy first';
  String get privacyPromptBody => _ar
      ? 'يبقى BodyLab بيانات جسمك على هذا الجهاز فقط. لا حسابات، '
            'لا إعلانات، ولا تُرفع قياساتك إلى أي مكان. بالمتابعة '
            'أنت توافق على سياسة الخصوصية.'
      : 'BodyLab keeps your body data on this device only. '
            'No accounts, no ads, and your measurements are never '
            'uploaded anywhere. By continuing you agree to the '
            'privacy policy.';
  String get readPrivacyPolicy => _ar ? 'قراءة السياسة' : 'Read policy';
  String get agree => _ar ? 'أوافق' : 'Agree';
  String get privacyPolicy => _ar ? 'سياسة الخصوصية' : 'Privacy policy';
  String get tapToCopyLink =>
      _ar ? 'اضغط لنسخ الرابط.' : 'Tap to copy the link.';
  String get privacyLinkCopied =>
      _ar ? 'تم نسخ رابط سياسة الخصوصية' : 'Privacy policy link copied';
  String get support => _ar ? 'الدعم' : 'Support';
  String get supportLinkCopied =>
      _ar ? 'تم نسخ رابط الدعم' : 'Support link copied';
  String get settingsFooter => _ar
      ? 'تقديرات فقط — ليست نصيحة طبية. تبقى بياناتك على هذا الجهاز '
            'ما لم تصدّرها.'
      : 'Estimates only — not medical advice. Your data stays '
            'on this device unless you export it.';
  String get backupSubject =>
      _ar ? 'نسخة BodyLab الاحتياطية (JSON)' : 'BodyLab backup (JSON)';
  String get clearAllQuestion => _ar ? 'مسح جميع البيانات؟' : 'Clear all data?';
  String get clearAllBody => _ar
      ? 'سيؤدي هذا إلى حذف مدخلاتك وفحوصاتك المحفوظة وكمية الماء وسجل '
            'الوزن من هذا الجهاز. لا يمكنك التراجع. صدّر نسخة احتياطية '
            'أولًا إذا أردت الاحتفاظ بنسخة.'
      : 'This deletes your inputs, saved checks, water intake and '
            'weight log from this device. You cannot undo it. Export a '
            'backup first if you want to keep a copy.';
  String get clearAll => _ar ? 'مسح الكل' : 'Clear all';
  String get allDataCleared =>
      _ar ? 'تم مسح جميع البيانات' : 'All data cleared';
  String get unitSystem => _ar ? 'نظام الوحدات' : 'Unit system';
  String get poundsInches =>
      _ar ? 'الأرطال والبوصات (lb / in)' : 'Pounds and inches (lb / in)';
  String get kilogramsCentimeters => _ar
      ? 'الكيلوجرامات والسنتيمترات (kg / cm)'
      : 'Kilograms and centimeters (kg / cm)';

  // ---- Onboarding ----
  List<({String overline, String title, String description})>
  get onboardingPages {
    if (_ar) {
      return const <({String overline, String title, String description})>[
        (
          overline: 'تقرير بضغطة واحدة',
          title: 'اعرف جسمك',
          description:
              'احصل على مؤشر كتلة جسمك وسعراتك اليومية ونطاق وزنك المثالي '
              'وتقدير دهون جسمك بضغطة واحدة.',
        ),
        (
          overline: 'يعمل دون اتصال أولًا',
          title: 'أرقامك على جهازك',
          description:
              'كل شيء يُحسب ويُخزَّن على هذا الجهاز فقط. لا حاجة لحساب ولا '
              'تُرفع أي بيانات.',
        ),
        (
          overline: 'تتبّع التقدّم',
          title: 'حدّد هدفًا',
          description:
              'حدّد وزنًا مستهدفًا وتابع كيف يتحرك مؤشر كتلة جسمك وفحوصاتك '
              'بمرور الوقت.',
        ),
        (
          overline: 'كيف يعمل',
          title: 'كيف يعمل',
          description:
              'أدخل جنسك وطولك وعمرك ووزنك ومستوى نشاطك — واضغط مرة واحدة '
              'للحصول على تقريرك الكامل.',
        ),
      ];
    }
    return const <({String overline, String title, String description})>[
      (
        overline: 'ONE-TAP REPORT',
        title: 'Know your body',
        description:
            'Get your BMI, daily calories, ideal weight range, and body fat '
            'estimate in one tap.',
      ),
      (
        overline: 'OFFLINE-FIRST',
        title: 'Your numbers, your device',
        description:
            'Everything is calculated and stored only on this device. No '
            'account needed and no data uploaded.',
      ),
      (
        overline: 'PROGRESS TRACKING',
        title: 'Set a goal',
        description:
            'Set a target weight and track how your BMI and check-ins move '
            'over time.',
      ),
      (
        overline: 'HOW IT WORKS',
        title: 'How it works',
        description:
            'Enter your gender, height, age, weight, and activity level — tap '
            'once to get your full report.',
      ),
    ];
  }

  String get skip => _ar ? 'تخطي' : 'Skip';
  String get skipOnboarding => _ar ? 'تخطي المقدمة' : 'Skip onboarding';
  String get next => _ar ? 'التالي' : 'Next';
  String get nextPage => _ar ? 'الصفحة التالية' : 'Next page';
  String get getStarted => _ar ? 'ابدأ الآن' : 'Get started';
}

/// `context.strings` shortcut used across the screens.
extension AppStringsContext on BuildContext {
  AppStrings get strings => AppStrings.current;
}

/// Rebuilds [builder] whenever the language changes.
///
/// Needed because Navigator routes do not rebuild just because an
/// ancestor above MaterialApp changed — without this, a pushed route
/// (or the tab shell under it) would keep showing the old language
/// until its next state change. Wrap each screen's Scaffold in it.
class LanguageScope extends StatelessWidget {
  const LanguageScope({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LanguageController.notifier,
      builder: (BuildContext context, AppLanguage language, Widget? _) {
        return builder(context);
      },
    );
  }
}
