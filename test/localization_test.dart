import 'dart:ui' as ui;

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
    });
    LanguageController.notifier.value = AppLanguage.en;
  });

  tearDown(() {
    LanguageController.notifier.value = AppLanguage.en;
  });

  group('AppLanguage', () {
    test('device locale default: Arabic devices get Arabic', () {
      expect(
        AppLanguage.fromLocale(const ui.Locale('ar', 'EG')),
        AppLanguage.ar,
      );
      expect(
        AppLanguage.fromLocale(const ui.Locale('en', 'US')),
        AppLanguage.en,
      );
      expect(AppLanguage.fromLocale(const ui.Locale('fr')), AppLanguage.en);
    });

    test('persisted value parses defensively', () {
      expect(AppLanguage.fromName('ar'), AppLanguage.ar);
      expect(AppLanguage.fromName('en'), AppLanguage.en);
      expect(AppLanguage.fromName('xx'), isNull);
      expect(AppLanguage.fromName(null), isNull);
    });

    test('Arabic is RTL, English is LTR', () {
      expect(AppLanguage.ar.direction, TextDirection.rtl);
      expect(AppLanguage.en.direction, TextDirection.ltr);
    });
  });

  group('LanguageController persistence', () {
    test(
      'setLanguage persists bodylab_language_v1 and load reads it',
      () async {
        await LanguageController.setLanguage(AppLanguage.ar);
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('bodylab_language_v1'), 'ar');

        LanguageController.notifier.value = AppLanguage.en;
        await LanguageController.load();
        expect(LanguageController.current, AppLanguage.ar);
      },
    );

    test('load with no saved value keeps the current default', () async {
      await LanguageController.load();
      expect(LanguageController.current, AppLanguage.en);
    });
  });

  group('AppStrings', () {
    const AppStrings en = AppStrings(AppLanguage.en);
    const AppStrings ar = AppStrings(AppLanguage.ar);

    test('English values match the shipped strings', () {
      expect(en.knowYourBody, 'Know your body.');
      expect(en.calculateButton, 'CALCULATE MY BODY');
      expect(en.yourResult, 'Your Result');
      expect(en.category('Normal'), 'Normal');
      expect(en.tip('Walk 8-10k steps a day.'), 'Walk 8-10k steps a day.');
    });

    test('Arabic translates UI and canonical saved strings', () {
      expect(ar.knowYourBody, 'اعرف جسمك.');
      expect(ar.category('Normal'), 'طبيعي');
      expect(ar.category('Overweight'), 'زيادة الوزن');
      expect(
        ar.interpretation('Right in the healthy zone. Nice work.'),
        'في المنطقة الصحية تمامًا. أحسنت.',
      );
      expect(ar.tip('Walk 8-10k steps a day.'), 'امشِ 8-10 آلاف خطوة يوميًا.');
      // Unknown saved text shows as-is instead of disappearing.
      expect(ar.tip('Some future tip'), 'Some future tip');
      expect(ar.onboardingPages.length, 4);
      expect(ar.dayLetters.length, 7);
    });

    test('share report localizes and keeps Western digits', () {
      final String report = ar.shareReport(
        bmi: '22.9',
        category: 'Normal',
        bmr: 1674,
        tdee: 2594,
        idealMin: '56.7',
        idealMax: '76.3',
        bodyFat: '16.5',
        healthScore: 100,
      );
      expect(report, contains('طبيعي'));
      expect(report, contains('22.9'));
      expect(report, contains('2594'));
    });
  });

  testWidgets('Arabic renders Check screen RTL with Arabic strings', (
    WidgetTester tester,
  ) async {
    LanguageController.notifier.value = AppLanguage.ar;
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('اعرف جسمك.'), findsOneWidget);
    expect(find.text('احسب جسمي'), findsOneWidget);
    expect(find.text('الفحص'), findsOneWidget);
    expect(find.text('الماء'), findsOneWidget);
    expect(find.text('السجل'), findsOneWidget);

    final BuildContext context = tester.element(find.text('اعرف جسمك.'));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('English default renders LTR unchanged', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Know your body.'), findsOneWidget);
    expect(find.text('CALCULATE MY BODY'), findsOneWidget);
    final BuildContext context = tester.element(find.text('Know your body.'));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets('Settings language toggle switches app to Arabic and persists', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsWidgets);

    await tester.tap(find.text('العربية').first);
    await tester.pumpAndSettle();

    expect(LanguageController.current, AppLanguage.ar);
    expect(find.text('الإعدادات'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('bodylab_language_v1'), 'ar');

    // Back to Check: whole app flipped.
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('اعرف جسمك.'), findsOneWidget);
  });

  testWidgets('Arabic Water and History tabs render Arabic strings', (
    WidgetTester tester,
  ) async {
    LanguageController.notifier.value = AppLanguage.ar;
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الماء'));
    await tester.pumpAndSettle();
    expect(find.text('حافظ على ترطيبك.'), findsOneWidget);
    expect(find.text('آخر 7 أيام'), findsOneWidget);

    await tester.tap(find.text('السجل'));
    await tester.pumpAndSettle();
    expect(find.text('سجل الوزن'), findsOneWidget);
    expect(find.text('لا فحوصات بعد'), findsOneWidget);
  });

  testWidgets('Arabic onboarding renders Arabic first page', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    LanguageController.notifier.value = AppLanguage.ar;
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('اعرف جسمك'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
  });
}
