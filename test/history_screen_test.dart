import 'dart:convert';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BodyResult _historyItem({
  required double bmi,
  required String category,
  required Color color,
  required int tdee,
  required int score,
  required DateTime date,
}) {
  return BodyResult(
    bmi: bmi,
    bmr: 1650,
    tdee: tdee,
    idealWeightMin: 56.7,
    idealWeightMax: 76.3,
    bodyFat: 17.2,
    healthScore: score,
    category: category,
    categoryColor: color,
    interpretation: 'Guidance note.',
    tips: const <String>['Tip one.'],
    date: date,
    waterLiters: 2.5,
    proteinGrams: 180,
    carbsGrams: 240,
    fatGrams: 80,
  );
}

void main() {
  testWidgets(
    'Empty history renders friendly empty state with button to Check tab',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_onboarding_seen_v1': true,
        'bodylab_privacy_seen_v1': true,
      });
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      expect(find.text('No checks yet'), findsOneWidget);
      expect(find.text('Go to Check'), findsOneWidget);
      expect(find.byType(TrendChart), findsNothing);

      await tester.ensureVisible(find.text('Go to Check'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go to Check'));
      await tester.pumpAndSettle();

      expect(find.text('Know your body.'), findsOneWidget);
      expect(find.text('CALCULATE MY BODY'), findsOneWidget);
    },
  );

  testWidgets('Seeded history renders TrendChart and check list rows', (
    WidgetTester tester,
  ) async {
    final BodyResult newest = _historyItem(
      bmi: 22.4,
      category: 'Normal',
      color: ColorManager.greenColor,
      tdee: 2510,
      score: 100,
      date: DateTime(2026, 12, 6, 14, 30),
    );
    final BodyResult older = _historyItem(
      bmi: 26.1,
      category: 'Overweight',
      color: ColorManager.orangeColor,
      tdee: 2740,
      score: 94,
      date: DateTime(2026, 11, 20, 9, 5),
    );

    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
      'bodylab_history_v1': jsonEncode(<Map<String, dynamic>>[
        newest.toJson(),
        older.toJson(),
      ]),
    });

    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    // The weight-log card sits above the check sections now.
    await tester.scrollUntilVisible(
      find.byType(TrendChart),
      150,
      scrollable: find.descendant(
        of: find.byType(HistoryScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TrendChart), findsOneWidget);
    expect(find.text('BMI trend'), findsOneWidget);
    expect(find.text('2 checks'), findsOneWidget);
    expect(find.text('20/11'), findsOneWidget);
    expect(find.text('06/12 · Latest'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('22.4'),
      150,
      scrollable: find.descendant(
        of: find.byType(HistoryScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('22.4'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('2510 kcal / day  ·  100/100 score'), findsOneWidget);
    expect(find.text('06/12 14:30'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('26.1'),
      150,
      scrollable: find.descendant(
        of: find.byType(HistoryScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('26.1'), findsOneWidget);
    expect(find.text('Overweight'), findsOneWidget);
    expect(find.text('2740 kcal / day  ·  94/100 score'), findsOneWidget);
    expect(find.text('20/11 09:05'), findsOneWidget);
  });

  testWidgets('Confirming clear-history dialog empties list and persists', (
    WidgetTester tester,
  ) async {
    final BodyResult check = _historyItem(
      bmi: 22.4,
      category: 'Normal',
      color: ColorManager.greenColor,
      tdee: 2510,
      score: 100,
      date: DateTime(2026, 12, 6, 14, 30),
    );

    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
      'bodylab_history_v1': jsonEncode(<Map<String, dynamic>>[check.toJson()]),
    });

    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('22.4'),
      150,
      scrollable: find.descendant(
        of: find.byType(HistoryScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('22.4'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Clear history?'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(find.text('No checks yet'), findsOneWidget);
    expect(find.text('22.4'), findsNothing);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('bodylab_history_v1'), '[]');
  });
}
