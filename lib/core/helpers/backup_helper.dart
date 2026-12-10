import 'dart:convert';

import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/app_units_formatter.dart';
import 'package:bodylab/cubit/body_state.dart';

/// Builds the JSON backup the Settings screen shares.
///
/// One self-describing document: app name, backup format version,
/// export time, and every user-owned dataset (inputs, check history,
/// water intake, weight log, unit preference). Internal metric values
/// are exported as stored, so a future import needs no conversion.
/// Consumers: SettingsScreen share action and unit tests.
abstract final class BackupHelper {
  /// Backup format version; bump only on a breaking shape change.
  static const int formatVersion = 1;

  static String buildJson(BodyState state, DateTime exportedAt) {
    return const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
      'app': 'BodyLab',
      'backupVersion': formatVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'units': state.units.name,
      'language': LanguageController.current.name,
      'inputs': <String, dynamic>{
        'isMale': state.isMale,
        'age': state.age,
        'weight': state.weight,
        'height': state.height,
        'activity': state.activity.index,
        'targetWeight': state.targetWeight,
        'waist': state.waist,
      },
      'history': state.history
          .map((BodyResult result) => result.toJson())
          .toList(),
      'waterByDay': state.waterByDay,
      'weightLog': state.weightLog
          .map((WeightLogEntry entry) => entry.toJson())
          .toList(),
    });
  }

  /// Parses and validates [raw] as a BodyLab backup.
  ///
  /// Returns null for non-JSON, a different app's file, an unknown
  /// format version, or any malformed section — the caller shows a
  /// localized error and the current data stays untouched. Values
  /// are clamped to the same ranges the input widgets enforce.
  static BackupData? tryParse(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      if (decoded['app'] != 'BodyLab' ||
          decoded['backupVersion'] != BackupHelper.formatVersion) {
        return null;
      }
      final Object? inputsRaw = decoded['inputs'];
      final Object? historyRaw = decoded['history'];
      final Object? waterRaw = decoded['waterByDay'];
      final Object? weightLogRaw = decoded['weightLog'];
      if (inputsRaw is! Map<String, dynamic> ||
          historyRaw is! List ||
          waterRaw is! Map<String, dynamic> ||
          weightLogRaw is! List) {
        return null;
      }
      int reqInt(Map<String, dynamic> map, String key) {
        final Object? value = map[key];
        if (value is! num) {
          throw const FormatException('bad int');
        }
        return value.toInt();
      }

      double reqDouble(Map<String, dynamic> map, String key) {
        final Object? value = map[key];
        if (value is! num) {
          throw const FormatException('bad double');
        }
        return value.toDouble();
      }

      if (inputsRaw['isMale'] is! bool) {
        return null;
      }
      final Object? targetRaw = inputsRaw['targetWeight'];
      if (targetRaw != null && targetRaw is! num) {
        return null;
      }
      final List<BodyResult> history = historyRaw
          .map((e) => BodyResult.fromJson(e as Map<String, dynamic>))
          .toList();
      final List<WeightLogEntry> weightLog = weightLogRaw
          .map((e) => WeightLogEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      final Map<String, int> waterByDay = waterRaw.map(
        (String key, dynamic value) =>
            MapEntry<String, int>(key, (value as num).toInt()),
      );
      return BackupData(
        units: AppUnits.fromName(decoded['units'] as String?),
        language: AppLanguage.fromName(decoded['language'] as String?),
        isMale: inputsRaw['isMale'] as bool,
        age: reqInt(inputsRaw, 'age').clamp(10, 100).toInt(),
        weight: reqInt(inputsRaw, 'weight').clamp(30, 250).toInt(),
        height: reqDouble(inputsRaw, 'height').clamp(120, 220).toDouble(),
        activity:
            ActivityLevel.values[reqInt(
              inputsRaw,
              'activity',
            ).clamp(0, ActivityLevel.values.length - 1).toInt()],
        targetWeight: (targetRaw as num?)?.toInt().clamp(30, 250).toInt(),
        waist: reqDouble(inputsRaw, 'waist').clamp(0, 150).toDouble(),
        history: history.length > 20 ? history.sublist(0, 20) : history,
        waterByDay: waterByDay,
        weightLog: weightLog.length > 100
            ? weightLog.sublist(0, 100)
            : weightLog,
      );
    } catch (_) {
      return null;
    }
  }
}

/// A validated backup document, ready to restore.
///
/// Produced only by [BackupHelper.tryParse], which rejects anything
/// that is not a well-formed BodyLab backup — so restoring can never
/// half-apply: either the whole document validates or nothing
/// changes on the device.
class BackupData {
  const BackupData({
    required this.units,
    required this.language,
    required this.isMale,
    required this.age,
    required this.weight,
    required this.height,
    required this.activity,
    required this.targetWeight,
    required this.waist,
    required this.history,
    required this.waterByDay,
    required this.weightLog,
  });

  final AppUnits units;

  /// Null on backups exported before language was included.
  final AppLanguage? language;
  final bool isMale;
  final int age;
  final int weight;
  final double height;
  final ActivityLevel activity;
  final int? targetWeight;
  final double waist;
  final List<BodyResult> history;
  final Map<String, int> waterByDay;
  final List<WeightLogEntry> weightLog;
}
