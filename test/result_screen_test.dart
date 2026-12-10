import 'dart:convert';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithApp(BodyCubit cubit, Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (BuildContext context, Widget? _) {
      return MaterialApp(
        theme: ThemeData(scaffoldBackgroundColor: ColorManager.backgroundColor),
        home: BlocProvider<BodyCubit>.value(value: cubit, child: child),
      );
    },
  );
}

BodyResult _sampleResult({
  int tdee = 2594,
  double bmi = 22.9,
  int? targetWeight = 68,
  double? kgToGoal = 2.0,
  double? whtr = 0.46,
}) {
  return BodyResult(
    bmi: bmi,
    bmr: 1674,
    tdee: tdee,
    idealWeightMin: 56.7,
    idealWeightMax: 76.3,
    bodyFat: 16.5,
    healthScore: 100,
    category: 'Normal',
    categoryColor: ColorManager.greenColor,
    interpretation: 'Right in the healthy zone. Nice work.',
    tips: const <String>[
      'Keep moving 150 minutes a week.',
      'Protect your sleep — 7 to 9 hours.',
    ],
    date: DateTime(2026, 12, 6, 12),
    waterLiters: 2.5,
    proteinGrams: 195,
    carbsGrams: 259,
    fatGrams: 86,
    whtr: whtr,
    bmiDelta: -0.4,
    targetWeight: targetWeight,
    kgToGoal: kgToGoal,
  );
}

void main() {
  testWidgets(
    'BodyResultScreen renders all sections for a known saved result',
    (WidgetTester tester) async {
      final BodyResult seeded = _sampleResult();
      final BodyResult olderCheck = _sampleResult(kgToGoal: 5.0);
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_onboarding_seen_v1': true,
        'bodylab_privacy_seen_v1': true,
        'bodylab_history_v1': jsonEncode(<Map<String, dynamic>>[
          seeded.toJson(),
          olderCheck.toJson(),
        ]),
      });

      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);
      // Allow async _loadSaved to complete, then set active result.
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      cubit.emit(cubit.state.copyWith(result: seeded));

      await tester.pumpWidget(_wrapWithApp(cubit, const BodyResultScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Your Result'), findsOneWidget);
      expect(find.text('22.9'), findsOneWidget);
      expect(find.text('Normal'), findsNWidgets(2));
      expect(
        find.text('Right in the healthy zone. Nice work.'),
        findsOneWidget,
      );
      expect(find.text('0.4 since last check'), findsOneWidget);
      expect(find.text('Health score'), findsOneWidget);
      expect(find.text('Your goal: 68 kg'), findsOneWidget);
      expect(find.text('2.0 kg to lose'), findsOneWidget);
      expect(
        find.text('About 5 weeks at this pace (500 kcal a day).'),
        findsOneWidget,
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      expect(find.text('Your numbers'), findsOneWidget);
      expect(find.text('BMR'), findsOneWidget);
      expect(find.text('1674'), findsOneWidget);
      expect(find.text('Daily calories'), findsOneWidget);
      expect(find.text('2594'), findsNWidgets(3));
      expect(find.text('Ideal weight'), findsOneWidget);
      expect(find.text('Body fat'), findsOneWidget);
      expect(find.text('16.5%'), findsOneWidget);
      expect(find.text('Water'), findsOneWidget);
      expect(find.text('2.5'), findsOneWidget);
      expect(find.text('Waist-to-height'), findsOneWidget);
      expect(find.text('0.46'), findsOneWidget);
      expect(find.text('healthy'), findsOneWidget);

      expect(find.text('Calorie goals'), findsOneWidget);
      expect(find.text('Lose'), findsOneWidget);
      expect(find.text('2094'), findsOneWidget);
      expect(find.text('Maintain'), findsOneWidget);
      expect(find.text('Gain'), findsOneWidget);
      expect(find.text('3094'), findsOneWidget);

      expect(find.text('Your macros'), findsOneWidget);
      expect(find.text('Protein'), findsOneWidget);
      expect(find.text('195 g'), findsOneWidget);
      expect(find.text('Carbs'), findsOneWidget);
      expect(find.text('259 g'), findsOneWidget);
      expect(find.text('Fat'), findsOneWidget);
      expect(find.text('86 g'), findsOneWidget);

      expect(find.text('What to do next'), findsOneWidget);
      expect(find.text('Keep moving 150 minutes a week.'), findsOneWidget);
      expect(find.text('Estimates only — not medical advice.'), findsOneWidget);
      expect(find.text('Share my result'), findsOneWidget);
      expect(find.text('Check again'), findsOneWidget);
      expect(find.text('My history'), findsOneWidget);
    },
  );

  testWidgets('Lose calorie goal never goes below 1200 kcal', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
    });
    final BodyCubit cubit = BodyCubit();
    addTearDown(cubit.close);
    cubit.emit(
      cubit.state.copyWith(
        result: _sampleResult(tdee: 950, targetWeight: null, kgToGoal: null),
      ),
    );

    await tester.pumpWidget(_wrapWithApp(cubit, const BodyResultScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Lose'), findsOneWidget);
    expect(find.text('1200'), findsOneWidget);
    expect(find.text('450'), findsNothing);
    expect(find.text('Share my result'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('Tapping My history opens History tab of HomeShell', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CALCULATE MY BODY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CALCULATE MY BODY'));
    await tester.pumpAndSettle();

    expect(find.text('Your Result'), findsOneWidget);

    await tester.ensureVisible(find.text('My history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My history'));
    await tester.pumpAndSettle();

    expect(find.text('Your Result'), findsNothing);
    expect(find.text('My History'), findsOneWidget);
  });
}
