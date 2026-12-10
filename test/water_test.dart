import 'dart:convert';

import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('WaterMath goal', () {
    test('goal is 35 ml per kg of body weight', () {
      expect(WaterMath.goalMl(70), 2450);
      expect(WaterMath.goalMl(50), 1750);
      expect(WaterMath.goalMl(100), 3500);
    });

    test('goal glasses rounds to whole 250 ml glasses', () {
      // 2450 / 250 = 9.8 -> 10; 2100 / 250 = 8.4 -> 8.
      expect(WaterMath.goalGlasses(70), 10);
      expect(WaterMath.goalGlasses(60), 8);
      expect(WaterMath.goalGlasses(50), 7);
      expect(WaterMath.glassMl, 250);
    });
  });

  group('WaterMath day map', () {
    final DateTime today = DateTime(2026, 12, 10, 15, 30);

    test('dateKey is zero-padded yyyy-MM-dd', () {
      expect(WaterMath.dateKey(today), '2026-12-10');
      expect(WaterMath.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('a new day starts at zero while yesterday is kept', () {
      final Map<String, int> byDay = <String, int>{'2026-12-09': 1500};
      expect(WaterMath.mlOn(byDay, today), 0);
      expect(WaterMath.mlOn(byDay, DateTime(2026, 12, 9)), 1500);
    });

    test('withIntake logs today, clamps at zero, keeps other days', () {
      final Map<String, int> byDay = <String, int>{'2026-12-09': 1500};
      final Map<String, int> next = WaterMath.withIntake(byDay, today, 500);
      expect(next['2026-12-10'], 500);
      expect(next['2026-12-09'], 1500);
      expect(byDay.containsKey('2026-12-10'), isFalse);

      final Map<String, int> removed =
          WaterMath.withIntake(next, today, -250);
      expect(removed['2026-12-10'], 0);
    });

    test('prune keeps 30 days including today, drops older', () {
      final Map<String, int> byDay = <String, int>{
        // 29 days before today: oldest kept day.
        '2026-11-11': 1000,
        // 30 days before today: pruned.
        '2026-11-10': 1000,
        '2026-12-10': 750,
      };
      final Map<String, int> pruned = WaterMath.prune(byDay, today);
      expect(pruned.keys, containsAll(<String>['2026-11-11', '2026-12-10']));
      expect(pruned.containsKey('2026-11-10'), isFalse);
      expect(WaterMath.maxStoredDays, 30);
    });

    test('lastSevenDays is oldest first with zeros for missing days', () {
      final Map<String, int> byDay = <String, int>{
        '2026-12-04': 250,
        '2026-12-09': 1500,
        '2026-12-10': 500,
      };
      expect(
        WaterMath.lastSevenDays(byDay, today),
        <int>[250, 0, 0, 0, 0, 1500, 500],
      );
    });
  });

  group('BodyCubit water', () {
    test('addWater and setWaterGlasses log and persist today', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);

      await cubit.addWater(250);
      await cubit.addWater(250);
      expect(WaterMath.mlOn(cubit.state.waterByDay, DateTime.now()), 500);

      await cubit.addWater(-250);
      expect(WaterMath.mlOn(cubit.state.waterByDay, DateTime.now()), 250);

      await cubit.setWaterGlasses(4);
      expect(WaterMath.mlOn(cubit.state.waterByDay, DateTime.now()), 1000);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> saved =
          jsonDecode(prefs.getString('bodylab_water_v1')!)
              as Map<String, dynamic>;
      expect(saved[WaterMath.dateKey(DateTime.now())], 1000);
    });

    test('saved intake loads pruned to the last 30 days', () async {
      final DateTime now = DateTime.now();
      final String todayKey = WaterMath.dateKey(now);
      final String oldKey =
          WaterMath.dateKey(now.subtract(const Duration(days: 40)));
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_water_v1': jsonEncode(<String, int>{
          todayKey: 750,
          oldKey: 2000,
        }),
      });
      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);

      // Let the constructor's async load finish.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cubit.state.waterByDay[todayKey], 750);
      expect(cubit.state.waterByDay.containsKey(oldKey), isFalse);
    });
  });
}
