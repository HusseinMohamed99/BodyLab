// Widget tests for the real BodyLab app (no counter template, no old
// bmi_calculator package names).
//
// The app reads saved inputs from SharedPreferences on start, so the
// tests seed an empty mock store first. BodyLabApp itself does no
// Firebase work (that lives in main()), so it can be pumped directly.

import 'package:bodylab/bodylab_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('BodyLabApp shows the input screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('BodyLab'), findsWidgets);
    expect(find.text('Know your body.'), findsOneWidget);
    expect(find.text('CALCULATE MY BODY'), findsOneWidget);
  });

  testWidgets('Tapping calculate opens the result screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CALCULATE MY BODY'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CALCULATE MY BODY'));
    await tester.pumpAndSettle();

    expect(find.text('Your Result'), findsOneWidget);
    expect(find.text('BMI'), findsWidgets);
  });
}
