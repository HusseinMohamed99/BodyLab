import 'dart:convert';

import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/backup_helper.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/core/helpers/reminder_service.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeScheduler implements ReminderScheduler {
  bool granted = true;
  ReminderSettings? applied;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> apply(ReminderSettings settings, AppStrings strings) async {
    applied = settings;
  }
}

void main() {
  group('ReminderMath', () {
    test('nextDaily same day when time is ahead', () {
      final DateTime now = DateTime(2026, 12, 10, 9, 30);
      expect(ReminderMath.nextDaily(now, 10, 0), DateTime(2026, 12, 10, 10));
    });

    test('nextDaily rolls to tomorrow when time passed', () {
      final DateTime now = DateTime(2026, 12, 10, 10, 30);
      expect(ReminderMath.nextDaily(now, 10, 0), DateTime(2026, 12, 11, 10));
    });

    test('nextWeekly finds the next matching weekday', () {
      // 2026-12-10 is a Thursday.
      final DateTime now = DateTime(2026, 12, 10, 12);
      expect(
        ReminderMath.nextWeekly(now, DateTime.monday, 9, 0),
        DateTime(2026, 12, 14, 9),
      );
      expect(
        ReminderMath.nextWeekly(now, DateTime.thursday, 9, 0),
        DateTime(2026, 12, 17, 9),
      );
    });
  });

  group('ReminderSettings', () {
    test('JSON roundtrip and clamping', () {
      const ReminderSettings settings = ReminderSettings(
        waterEnabled: true,
        waterHour: 8,
        waterMinute: 30,
        weightEnabled: true,
        weightWeekday: DateTime.friday,
        weightHour: 7,
        weightMinute: 15,
      );
      final ReminderSettings parsed = ReminderSettings.fromJson(
        jsonDecode(jsonEncode(settings.toJson())) as Map<String, dynamic>,
      );
      expect(parsed.waterEnabled, isTrue);
      expect(parsed.waterHour, 8);
      expect(parsed.weightWeekday, DateTime.friday);
      final ReminderSettings clamped = ReminderSettings.fromJson(
        <String, dynamic>{'waterHour': 99, 'weightWeekday': 0},
      );
      expect(clamped.waterHour, 23);
      expect(clamped.weightWeekday, 1);
    });

    test('saveAndApply persists and applies via scheduler', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final _FakeScheduler fake = _FakeScheduler();
      ReminderService.scheduler = fake;
      const ReminderSettings settings = ReminderSettings(waterEnabled: true);
      await ReminderService.saveAndApply(settings);
      expect(fake.applied?.waterEnabled, isTrue);
      final ReminderSettings loaded = await ReminderService.load();
      expect(loaded.waterEnabled, isTrue);
    });
  });

  group('Backup import', () {
    BodyState sampleState() {
      return const BodyState(
        isMale: false,
        age: 31,
        weight: 64,
        height: 168,
        activity: ActivityLevel.light,
        targetWeight: 60,
        waist: 72,
        waterByDay: <String, int>{'2026-12-10': 1500},
      );
    }

    test('export then parse roundtrips', () {
      final String json = BackupHelper.buildJson(
        sampleState(),
        DateTime(2026, 12, 10),
      );
      final BackupData? data = BackupHelper.tryParse(json);
      expect(data, isNotNull);
      expect(data!.isMale, isFalse);
      expect(data.age, 31);
      expect(data.weight, 64);
      expect(data.targetWeight, 60);
      expect(data.waterByDay['2026-12-10'], 1500);
      expect(data.language, isNotNull);
    });

    test('rejects garbage, wrong app, wrong version', () {
      expect(BackupHelper.tryParse('not json'), isNull);
      expect(BackupHelper.tryParse('[]'), isNull);
      expect(
        BackupHelper.tryParse(
          jsonEncode(<String, dynamic>{'app': 'Other', 'backupVersion': 1}),
        ),
        isNull,
      );
      final Map<String, dynamic> doc =
          jsonDecode(
                BackupHelper.buildJson(sampleState(), DateTime(2026, 12, 10)),
              )
              as Map<String, dynamic>;
      doc['backupVersion'] = 99;
      expect(BackupHelper.tryParse(jsonEncode(doc)), isNull);
      doc['backupVersion'] = 1;
      doc['history'] = 'broken';
      expect(BackupHelper.tryParse(jsonEncode(doc)), isNull);
    });

    test('restore replaces state and persists', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final BackupData data = BackupHelper.tryParse(
        BackupHelper.buildJson(sampleState(), DateTime(2026, 12, 10)),
      )!;
      final BodyCubit cubit = BodyCubit();
      addTearDown(cubit.close);
      await cubit.restoreBackup(data);
      expect(cubit.state.age, 31);
      expect(cubit.state.weight, 64);
      expect(cubit.state.waterByDay['2026-12-10'], 1500);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bodylab_inputs_v1'), isNotNull);
      expect(prefs.getString('bodylab_water_v1'), contains('1500'));
    });
  });
}
