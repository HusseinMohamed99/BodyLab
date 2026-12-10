import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SplashScreen renders mark before navigating after ~1.2s', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      OnboardingPreferences.seenKey: true,
      'bodylab_privacy_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Know your body.'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Know your body.'), findsOneWidget);
  });

  testWidgets(
    'First run with empty SharedPreferences shows OnBoarding after splash',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();

      expect(find.text('Know your body'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('CALCULATE MY BODY'), findsNothing);
    },
  );

  testWidgets('Seen flag set skips OnBoarding and shows input screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      OnboardingPreferences.seenKey: true,
      'bodylab_privacy_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Know your body.'), findsOneWidget);
    expect(find.text('CALCULATE MY BODY'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('Existing saved inputs skip OnBoarding even without seen flag', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_inputs_v1': '{"isMale":true,"age":25}',
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Know your body.'), findsOneWidget);
    expect(find.text('CALCULATE MY BODY'), findsOneWidget);
  });

  testWidgets(
    'Existing saved history skips OnBoarding even without seen flag',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_history_v1': '[]',
      });
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();

      expect(find.text('Know your body.'), findsOneWidget);
      expect(find.text('CALCULATE MY BODY'), findsOneWidget);
    },
  );

  testWidgets('Tapping Skip sets seen flag and opens input screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Know your body.'), findsOneWidget);
    expect(find.text('CALCULATE MY BODY'), findsOneWidget);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingPreferences.seenKey), isTrue);
  });

  testWidgets(
    'Swiping to last page and tapping Get started sets flag and opens home',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();

      expect(find.text('Know your body'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Your numbers, your device'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Set a goal'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('How it works'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.text('Know your body.'), findsOneWidget);
      expect(find.text('CALCULATE MY BODY'), findsOneWidget);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(OnboardingPreferences.seenKey), isTrue);
    },
  );
}
