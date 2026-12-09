// ignore_for_file: type=lint
import 'package:bodylab/cubit/body_state.dart';

/// Summary numbers for the History stats header.
///
/// Computed from the saved checks only (newest first, cap 20) — no
/// invented aggregates. [bmiChangeSinceFirst] is null with fewer than
/// two checks so the UI can show a dash instead of a fake zero.
class HistoryStats {
  const HistoryStats({
    required this.totalChecks,
    required this.bestHealthScore,
    required this.bmiChangeSinceFirst,
    required this.checksThisMonth,
  });

  final int totalChecks;
  final int bestHealthScore;
  final double? bmiChangeSinceFirst;
  final int checksThisMonth;
}

/// Pure history aggregation and CSV export for the History screen.
///
/// Consumers: HistoryScreen stats header, the export share action,
/// and unit tests. Everything here is deterministic given [now],
/// which tests inject; production passes DateTime.now().
abstract final class HistoryStatsHelper {
  static HistoryStats summarize(List<BodyResult> history, DateTime now) {
    if (history.isEmpty) {
      return const HistoryStats(
        totalChecks: 0,
        bestHealthScore: 0,
        bmiChangeSinceFirst: null,
        checksThisMonth: 0,
      );
    }
    int best = 0;
    int thisMonth = 0;
    for (final BodyResult entry in history) {
      if (entry.healthScore > best) {
        best = entry.healthScore;
      }
      if (entry.date.year == now.year && entry.date.month == now.month) {
        thisMonth++;
      }
    }
    return HistoryStats(
      totalChecks: history.length,
      bestHealthScore: best,
      bmiChangeSinceFirst: history.length < 2
          ? null
          : history.first.bmi - history.last.bmi,
      checksThisMonth: thisMonth,
    );
  }

  /// CSV of every saved check, oldest first so spreadsheet rows read
  /// chronologically. Weight/waist columns are empty for checks saved
  /// before those fields existed — never backfilled with guesses.
  static String toCsv(List<BodyResult> history) {
    final StringBuffer buffer = StringBuffer()
      ..writeln(
        'date,bmi,category,health_score,bmr_kcal,tdee_kcal,'
        'body_fat_percent,weight_kg,waist_cm,target_weight_kg',
      );
    for (final BodyResult entry in history.reversed) {
      buffer.writeln(
        <String>[
          entry.date.toIso8601String(),
          entry.bmi.toStringAsFixed(1),
          entry.category,
          '${entry.healthScore}',
          '${entry.bmr}',
          '${entry.tdee}',
          entry.bodyFat.toStringAsFixed(1),
          entry.weightKg?.toString() ?? '',
          entry.waistCm?.toStringAsFixed(0) ?? '',
          entry.targetWeight?.toString() ?? '',
        ].join(','),
      );
    }
    return buffer.toString();
  }
}
