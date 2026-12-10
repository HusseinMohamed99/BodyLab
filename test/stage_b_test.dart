// Stage B coverage: quick weight log, water streak, settings
// (backup export shape, clear all data, widget smoke).
import 'dart:convert';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/app_units_formatter.dart';
import 'package:bodylab/core/helpers/backup_helper.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('WeightLogMath', () {
    test('entries stay newest first, one per day', () {
      List<WeightLogEntry> log = const <WeightLogEntry>[];
      log = WeightLogMath.withEntry(log, DateTime(2026, 12, 8, 9), 80);
      log = WeightLogMath.withEntry(log, DateTime(2026, 12, 10, 9), 79.5);
      log = WeightLogMath.withEntry(log, DateTime(2026, 12, 9, 9), 79.8);
      expect(log.map((WeightLogEntry e) => e.weightKg), <double>[
        79.5,
        79.8,
        80,
      ]);

      // Same-day re-log replaces instead of duplicating.
      log = WeightLogMath.withEntry(log, DateTime(2026, 12, 10, 21), 79.2);
      expect(log.length, 3);
      expect(log.first.weightKg, 79.2);
      expect(log.first.date, DateTime(2026, 12, 10));
    });

    test('cap drops the oldest entries past 100', () {
      List<WeightLogEntry> log = const <WeightLogEntry>[];
      for (int i = 0; i < 105; i++) {
        log = WeightLogMath.withEntry(
          log,
          DateTime(2026).add(Duration(days: i)),
          80,
        );
      }
      expect(log.length, WeightLogMath.maxEntries);
      expect(log.last.date, DateTime(2026).add(const Duration(days: 5)));
    });

    test('change, kg-to-target and progress math', () {
      final List<WeightLogEntry> log = <WeightLogEntry>[
        WeightLogEntry(date: DateTime(2026, 12, 10), weightKg: 75),
        WeightLogEntry(date: DateTime(2026, 11, 10), weightKg: 80),
      ];
      expect(WeightLogMath.changeSinceFirst(log), -5);
      expect(WeightLogMath.kgToTarget(log, 70), 5);
      // Half of the 80 -> 70 journey done.
      expect(WeightLogMath.progressToTarget(log, 70), 0.5);
      // Overshoot clamps to 1, moving away clamps to 0.
      final List<WeightLogEntry> overshot = <WeightLogEntry>[
        WeightLogEntry(date: DateTime(2026, 12, 10), weightKg: 68),
        WeightLogEntry(date: DateTime(2026, 11, 10), weightKg: 80),
      ];
      expect(WeightLogMath.progressToTarget(overshot, 70), 1);
      // Nothing honest to show: empty log / start already at target.
      expect(WeightLogMath.progressToTarget(const [], 70), isNull);
      expect(WeightLogMath.changeSinceFirst(const []), isNull);
      expect(WeightLogMath.kgToTarget(const [], 70), isNull);
    });
  });

  group('BodyCubit weight log', () {
    test('logWeight persists and reloads, history untouched', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_history_v1': '[]',
      });
      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);

      await cubit.logWeight(80.5, date: DateTime(2026, 12, 9));
      await cubit.logWeight(80, date: DateTime(2026, 12, 10));
      expect(cubit.state.weightLog.length, 2);
      expect(cubit.state.weightLog.first.weightKg, 80);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<dynamic> saved = jsonDecode(
        prefs.getString('bodylab_weight_log_v1')!,
      ) as List<dynamic>;
      expect(saved.length, 2);
      // Existing keys are not rewritten by weight logging.
      expect(prefs.getString('bodylab_history_v1'), '[]');

      await cubit.deleteWeightEntry(DateTime(2026, 12, 10));
      expect(cubit.state.weightLog.length, 1);

      final BodyCubit reloaded = BodyCubit();
      addTearDown(reloaded.close);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloaded.state.weightLog.length, 1);
      expect(reloaded.state.weightLog.first.weightKg, 80.5);
    });
  });

  group('WaterStreak', () {
    final DateTime today = DateTime(2026, 12, 10, 15);
    const int goal = 2450;

    test('current streak counts back from a met today', () {
      final Map<String, int> byDay = <String, int>{
        '2026-12-10': 2500,
        '2026-12-09': 2450,
        '2026-12-08': 3000,
        '2026-12-07': 1000,
      };
      expect(WaterStreak.current(byDay, goal, today), 3);
    });

    test('unfinished today does not break the streak', () {
      final Map<String, int> byDay = <String, int>{
        '2026-12-10': 500,
        '2026-12-09': 2500,
        '2026-12-08': 2500,
      };
      expect(WaterStreak.current(byDay, goal, today), 2);
    });

    test('no streak when today and yesterday both missed', () {
      final Map<String, int> byDay = <String, int>{
        '2026-12-10': 500,
        '2026-12-09': 500,
        '2026-12-08': 2500,
      };
      expect(WaterStreak.current(byDay, goal, today), 0);
      expect(WaterStreak.current(const <String, int>{}, goal, today), 0);
    });

    test('best streak finds the longest run anywhere', () {
      final Map<String, int> byDay = <String, int>{
        '2026-11-20': 2500,
        '2026-11-21': 2500,
        '2026-11-22': 2500,
        '2026-11-23': 2500,
        '2026-12-09': 2500,
        '2026-12-10': 2500,
      };
      expect(WaterStreak.best(byDay, goal), 4);
      expect(WaterStreak.best(const <String, int>{}, goal), 0);
    });
  });

  group('Settings data', () {
    test('backup JSON carries every dataset', () {
      final BodyState state = BodyState(
        weight: 80,
        targetWeight: 70,
        units: AppUnits.imperial,
        waterByDay: const <String, int>{'2026-12-10': 1500},
        weightLog: <WeightLogEntry>[
          WeightLogEntry(date: DateTime(2026, 12, 10), weightKg: 80),
        ],
      );
      final Map<String, dynamic> backup = jsonDecode(
        BackupHelper.buildJson(state, DateTime(2026, 12, 10, 12)),
      ) as Map<String, dynamic>;
      expect(backup['app'], 'BodyLab');
      expect(backup['backupVersion'], BackupHelper.formatVersion);
      expect(backup['units'], 'imperial');
      final Map<String, dynamic> inputs =
          backup['inputs'] as Map<String, dynamic>;
      expect(inputs['weight'], 80);
      expect(inputs['targetWeight'], 70);
      expect(backup['history'], isEmpty);
      expect(
        (backup['waterByDay'] as Map<String, dynamic>)['2026-12-10'],
        1500,
      );
      final List<dynamic> weightLog = backup['weightLog'] as List<dynamic>;
      expect((weightLog.single as Map<String, dynamic>)['weightKg'], 80);
    });

    test('clearAllData wipes data, keeps onboarding and units', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'bodylab_onboarding_seen_v1': true,
        'bodylab_privacy_seen_v1': true,
        'bodylab_inputs_v1': '{"weight":80}',
        'bodylab_history_v1': '[]',
        'bodylab_water_v1': '{"2026-12-10":1500}',
        'bodylab_weight_log_v1': '[]',
        'bodylab_units_v1': 'imperial',
      });
      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await cubit.logWeight(80);

      await cubit.clearAllData();
      expect(cubit.state.weightLog, isEmpty);
      expect(cubit.state.history, isEmpty);
      expect(cubit.state.waterByDay, isEmpty);
      expect(cubit.state.result, isNull);
      expect(cubit.state.units, AppUnits.imperial);
      expect(cubit.state.isReady, isTrue);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bodylab_inputs_v1'), isNull);
      expect(prefs.getString('bodylab_history_v1'), isNull);
      expect(prefs.getString('bodylab_water_v1'), isNull);
      expect(prefs.getString('bodylab_weight_log_v1'), isNull);
      expect(prefs.getBool('bodylab_onboarding_seen_v1'), isTrue);
      expect(prefs.getString('bodylab_units_v1'), 'imperial');
    });
  });

  testWidgets('Settings opens from the Check gear icon', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Unit system'), findsOneWidget);
    expect(find.text('Export backup'), findsOneWidget);
    expect(find.text('Clear all data'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Privacy policy'), 150);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
    expect(
      find.textContaining('Version ${SettingsScreen.appVersion}'),
      findsOneWidget,
    );
  });

  testWidgets('History shows the weight log card', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bodylab_onboarding_seen_v1': true,
      'bodylab_privacy_seen_v1': true,
      'bodylab_weight_log_v1': jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'date': DateTime(2026, 12, 10).toIso8601String(),
          'weightKg': 80.0,
        },
      ]),
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Weight log'), findsOneWidget);
    expect(find.text('Log weight'), findsOneWidget);
    expect(find.text('80.0 kg'), findsWidgets);
    expect(find.text('No checks yet'), findsOneWidget);
  });
}
