part of './../../core/helpers/export_manager/export_manager.dart';

/// Pure helpers for the quick weight log.
///
/// Entries are newest first, one per calendar day, capped at
/// [maxEntries]. Consumers: BodyCubit (persistence), the History
/// weight-log card (progress toward target), and unit tests.
abstract final class WeightLogMath {
  /// How many entries are kept; older ones drop off the end.
  static const int maxEntries = 100;

  /// Returns a new list with [weightKg] logged on [date]'s calendar
  /// day. Logging again on a day that already has an entry replaces
  /// that entry instead of adding a second one. The result stays
  /// newest first and is capped at [maxEntries].
  static List<WeightLogEntry> withEntry(
    List<WeightLogEntry> log,
    DateTime date,
    double weightKg,
  ) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final List<WeightLogEntry> next = <WeightLogEntry>[
      WeightLogEntry(date: day, weightKg: weightKg),
      for (final WeightLogEntry entry in log)
        if (!_sameDay(entry.date, day)) entry,
    ]..sort((WeightLogEntry a, WeightLogEntry b) => b.date.compareTo(a.date));
    return next.length > maxEntries ? next.sublist(0, maxEntries) : next;
  }

  /// Returns a new list without the entry on [date]'s calendar day.
  static List<WeightLogEntry> withoutEntry(
    List<WeightLogEntry> log,
    DateTime date,
  ) {
    return <WeightLogEntry>[
      for (final WeightLogEntry entry in log)
        if (!_sameDay(entry.date, date)) entry,
    ];
  }

  /// Weight change from the oldest entry to the newest, in kg
  /// (negative = lost weight). Null with fewer than two entries.
  static double? changeSinceFirst(List<WeightLogEntry> log) {
    if (log.length < 2) {
      return null;
    }
    return log.first.weightKg - log.last.weightKg;
  }

  /// Kilograms still to go from the newest entry to [targetKg]
  /// (positive = above target). Null when the log is empty.
  static double? kgToTarget(List<WeightLogEntry> log, int targetKg) {
    if (log.isEmpty) {
      return null;
    }
    return log.first.weightKg - targetKg;
  }

  /// Progress from the oldest entry toward [targetKg], 0..1.
  ///
  /// Null when there is nothing honest to show: empty log, or the
  /// oldest entry already equals the target (no journey to measure).
  /// Overshooting the target clamps to 1; moving away clamps to 0.
  static double? progressToTarget(List<WeightLogEntry> log, int targetKg) {
    if (log.isEmpty) {
      return null;
    }
    final double start = log.last.weightKg;
    final double current = log.first.weightKg;
    final double journey = start - targetKg;
    if (journey == 0) {
      return null;
    }
    return ((start - current) / journey).clamp(0.0, 1.0).toDouble();
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
