// ignore_for_file: type=lint
// Water tracker math, persistence, and tab behavior.
import 'dart:convert';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WaterMath', () {
    test('goal is 35 ml per kg, glasses of 250 ml rounded', () {
      expect(WaterMath.goalMl(70), 2450);
      expect(WaterMath.goalGlasses(70), 10);
      expect(WaterMath.goalMl(80), 2800);
      expect(WaterMath.goalGlasses(80), 11);
    });

    test('dateKey formats yyyy-MM-dd', () {
      expect(WaterMath.dateKey(DateTime(2026, 12, 8)), '2026-12-08');
      expect(WaterMath.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('new day starts at zero, yesterday kept for the strip', () {
      final DateTime today = DateTime(2026, 12, 8);
      final Map<String, int> byDay = WaterMath.withIntake(
        const <String, int>{},
        today.subtract(const Duration(days: 1)),
        1500,
      );
      expect(WaterMath.mlOn(byDay, today), 0);
      expect(
        WaterMath.mlOn(byDay, today.subtract(const Duration(days: 1))),
        1500,
      );
      expect(
        WaterMath.lastSevenDays(byDay, today),
        const <int>[0, 0, 0, 0, 0, 1500, 0],
      );
    });

    test('intake clamps at zero and old days prune at 30', () {
      final DateTime today = DateTime(2026, 12, 8);
      Map<String, int> byDay = WaterMath.withIntake(
        const <String, int>{},
        today,
        -500,
      );
      expect(WaterMath.mlOn(byDay, today), 0);

      byDay = <String, int>{
        WaterMath.dateKey(today.subtract(const Duration(days: 40))): 900,
        WaterMath.dateKey(today.subtract(const Duration(days: 29))): 800,
        WaterMath.dateKey(today): 700,
      };
      final Map<String, int> pruned = WaterMath.prune(byDay, today);
      expect(pruned.length, 2);
      expect(WaterMath.mlOn(pruned, today), 700);
    });
  });

  test('cubit logs water, persists per day, reloads it', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final BodyCubit cubit = BodyCubit();
    addTearDown(cubit.close);
    await cubit.stream.firstWhere((BodyState s) => s.isReady);

    await cubit.addWater(WaterMath.glassMl);
    await cubit.addWater(WaterMath.glassMl);
    expect(
      WaterMath.mlOn(cubit.state.waterByDay, DateTime.now()),
      500,
    );

    await cubit.setWaterGlasses(4);
    expect(
      WaterMath.mlOn(cubit.state.waterByDay, DateTime.now()),
      1000,
    );

    await cubit.addWater(-WaterMath.glassMl);
    expect(
      WaterMath.mlOn(cubit.state.waterByDay, DateTime.now()),
      750,
    );

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> saved =
        jsonDecode(prefs.getString('bodylab_water_v1')!)
            as Map<String, dynamic>;
    expect(saved[WaterMath.dateKey(DateTime.now())], 750);
  });

  testWidgets('Water tab shows goal and logging updates the total',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Water'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stay hydrated.'), findsOneWidget);
    expect(find.text('0 ml'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('250 ml'), findsOneWidget);
  });
}
