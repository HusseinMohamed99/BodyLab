import 'dart:convert';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<BodyCubit> _loadedCubit() async {
  final BodyCubit cubit = BodyCubit();
  // _loadSaved is async; poll until it flips isReady.
  for (int i = 0; i < 50 && !cubit.state.isReady; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return cubit;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('corrupted prefs recovery', () {
    test('garbage in every key loads empty and ready, no crash', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_history_v1': 'not json {{{',
        'bodylab_water_v1': '[1,2,3]',
        'bodylab_weight_log_v1': '{"a":1}',
        'bodylab_inputs_v1': '###',
      });
      final BodyCubit cubit = await _loadedCubit();
      addTearDown(cubit.close);
      expect(cubit.state.isReady, isTrue);
      expect(cubit.state.history, isEmpty);
      expect(cubit.state.waterByDay, isEmpty);
      expect(cubit.state.weightLog, isEmpty);
    });

    test('one corrupt section does not take the others down', () async {
      final String today = DateTime.now().toIso8601String().substring(0, 10);
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_history_v1': 'broken!!',
        'bodylab_water_v1': jsonEncode(<String, int>{today: 500}),
        'bodylab_weight_log_v1': jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'date': DateTime.now().toIso8601String(),
            'weightKg': 70.5,
          },
        ]),
        'bodylab_inputs_v1': jsonEncode(<String, dynamic>{
          'isMale': false,
          'age': 'thirty',
          'weight': 65,
          'height': 170,
          'activity': 2,
          'waist': 80,
        }),
      });
      final BodyCubit cubit = await _loadedCubit();
      addTearDown(cubit.close);
      expect(cubit.state.isReady, isTrue);
      expect(cubit.state.history, isEmpty);
      expect(cubit.state.waterByDay[today], 500);
      expect(cubit.state.weightLog, hasLength(1));
      // Wrong-typed age falls back; valid fields still apply.
      expect(cubit.state.isMale, isFalse);
      expect(cubit.state.weight, 65);
    });
  });

  group('semantics labels', () {
    testWidgets('result visuals expose localized summary labels', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_onboarding_seen_v1': true,
        'bodylab_privacy_seen_v1': true,
      });
      LanguageController.notifier.value = AppLanguage.en;
      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);
      cubit.emit(
        cubit.state.copyWith(
          result: BodyResult(
            bmi: 22.9,
            bmr: 1674,
            tdee: 2594,
            category: 'Normal',
            categoryColor: ColorManager.greenColor,
            interpretation: 'Right in the healthy zone. Nice work.',
            tips: const <String>['Keep moving 150 minutes a week.'],
            date: DateTime(2026, 12, 9),
            waterLiters: 2.5,
            proteinGrams: 195,
            carbsGrams: 259,
            fatGrams: 86,
            healthScore: 100,
            idealWeightMin: 56.7,
            idealWeightMax: 76.3,
            bodyFat: 16.5,
          ),
        ),
      );
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (BuildContext context, Widget? _) {
            return MaterialApp(
              home: BlocProvider<BodyCubit>.value(
                value: cubit,
                child: const BodyResultScreen(),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('Body mass index gauge, BMI 22.9'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Health score 100 out of 100'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('BMI scale bar, your BMI 22.9')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.bySemanticsLabel(RegExp('Macro split: protein 195 grams')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.bySemanticsLabel(RegExp('Macro split: protein 195 grams')),
        findsOneWidget,
      );
    });
  });

  group('touch targets and text scaling', () {
    testWidgets('units toggle target is at least 48px tall', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_onboarding_seen_v1': true,
        'bodylab_privacy_seen_v1': true,
      });
      LanguageController.notifier.value = AppLanguage.en;
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();
      final Size size = tester.getSize(
        find.bySemanticsLabel(RegExp(r'^Use metric units')),
      );
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    });

    testWidgets('system text scale is respected up to the 1.3 clamp', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_onboarding_seen_v1': true,
        'bodylab_privacy_seen_v1': true,
      });
      LanguageController.notifier.value = AppLanguage.en;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final BuildContext context = tester.element(find.byType(Scaffold).first);
      expect(MediaQuery.textScalerOf(context).scale(1), closeTo(1.3, 0.001));
    });
  });
}
