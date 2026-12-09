// ignore_for_file: type=lint
part of './../../core/helpers/export_manager/export_manager.dart';

/// Pure water-intake math and day-map helpers for the Water tab.
///
/// Intake is stored as a map of calendar day (`yyyy-MM-dd`) to
/// milliliters, capped to the most recent [maxStoredDays] days. A new
/// calendar day simply has no entry yet, which is what resets the
/// daily total — yesterday stays available for the 7-day strip.
class WaterMath {
  /// One glass, in milliliters.
  static const int glassMl = 250;

  /// How many days of intake history are kept.
  static const int maxStoredDays = 30;

  /// Daily goal in milliliters: 35 ml per kg of body weight.
  static int goalMl(int weightKg) => weightKg * 35;

  /// Whole glasses needed to reach the daily goal.
  static int goalGlasses(int weightKg) =>
      (goalMl(weightKg) / glassMl).round();

  /// Storage key for a calendar day, e.g. `2026-12-08`.
  static String dateKey(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  /// Intake logged on [date], 0 when nothing was logged that day.
  static int mlOn(Map<String, int> byDay, DateTime date) =>
      byDay[dateKey(date)] ?? 0;

  /// Returns a copy of [byDay] with [ml] logged on [date] (clamped at
  /// 0) and entries older than [maxStoredDays] pruned.
  static Map<String, int> withIntake(
    Map<String, int> byDay,
    DateTime date,
    int ml,
  ) {
    final Map<String, int> next = Map<String, int>.of(byDay);
    next[dateKey(date)] = ml.clamp(0, 100000).toInt();
    return prune(next, date);
  }

  /// Drops entries older than [maxStoredDays] before [today].
  static Map<String, int> prune(Map<String, int> byDay, DateTime today) {
    final DateTime cutoff = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: maxStoredDays - 1));
    final String cutoffKey = dateKey(cutoff);
    return <String, int>{
      for (final MapEntry<String, int> entry in byDay.entries)
        if (entry.key.compareTo(cutoffKey) >= 0) entry.key: entry.value,
    };
  }

  /// Intake for the last 7 calendar days ending [today], oldest first.
  static List<int> lastSevenDays(Map<String, int> byDay, DateTime today) {
    final DateTime start = DateTime(today.year, today.month, today.day);
    return List<int>.generate(
      7,
      (int i) => mlOn(byDay, start.subtract(Duration(days: 6 - i))),
    );
  }
}
