import 'dart:convert';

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
}
