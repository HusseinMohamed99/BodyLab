part of './../../core/helpers/export_manager/export_manager.dart';

/// Water-goal streaks computed from the saved day map
/// (`bodylab_water_v1`, see [WaterMath]).
///
/// A day counts when its intake reaches the goal. The goal is the
/// current one (35 ml per kg of current weight) applied to every
/// stored day — past goals are not stored, so this is the honest
/// approximation the UI shows. Consumers: the Water tab streak card
/// and unit tests.
abstract final class WaterStreak {
  /// Consecutive goal days ending today — or ending yesterday when
  /// today has not reached the goal yet, so an unfinished today does
  /// not break a live streak. Zero when neither today nor yesterday
  /// reached the goal.
  static int current(Map<String, int> byDay, int goalMl, DateTime today) {
    if (goalMl <= 0) {
      return 0;
    }
    DateTime day = DateTime(today.year, today.month, today.day);
    if (WaterMath.mlOn(byDay, day) < goalMl) {
      day = day.subtract(const Duration(days: 1));
      if (WaterMath.mlOn(byDay, day) < goalMl) {
        return 0;
      }
    }
    int streak = 0;
    while (WaterMath.mlOn(byDay, day) >= goalMl) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Longest run of consecutive goal days anywhere in the stored map.
  static int best(Map<String, int> byDay, int goalMl) {
    if (goalMl <= 0 || byDay.isEmpty) {
      return 0;
    }
    final List<DateTime> goalDays = <DateTime>[
      for (final MapEntry<String, int> entry in byDay.entries)
        if (entry.value >= goalMl) DateTime.parse(entry.key),
    ]..sort();
    int longest = 0;
    int run = 0;
    DateTime? previous;
    for (final DateTime day in goalDays) {
      final bool consecutive =
          previous != null && day.difference(previous).inDays == 1;
      run = consecutive ? run + 1 : 1;
      if (run > longest) {
        longest = run;
      }
      previous = day;
    }
    return longest;
  }
}
