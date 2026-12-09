// ignore_for_file: type=lint
/// Unit system the user picked for display.
///
/// Internal state and every formula stay metric (kg, cm); this enum
/// only drives conversion at the UI edges. Persisted by BodyCubit
/// under `bodylab_units_v1` as [AppUnits.name]; unknown or missing
/// values fall back to [AppUnits.metric] so old installs and corrupt
/// prefs never break the Check screen.
enum AppUnits {
  metric,
  imperial;

  /// Defensive parse for the persisted value.
  static AppUnits fromName(String? name) {
    return AppUnits.values.firstWhere(
      (AppUnits units) => units.name == name,
      orElse: () => AppUnits.metric,
    );
  }

  bool get isImperial => this == AppUnits.imperial;
}

/// Conversions and display formatting between metric state values and
/// the user's chosen [AppUnits].
///
/// Consumers: Check inputs (height, weight, waist, target), the
/// result screen (goal card, ideal-weight tile), and unit tests.
/// Factors are the exact definitions rounded to the precision the UI
/// shows: 1 kg = 2.20462 lb, 1 cm = 0.393701 in.
abstract final class AppUnitsFormatter {
  static const double lbPerKg = 2.20462;
  static const double inchesPerCm = 0.393701;

  static double kgToLb(double kg) => kg * lbPerKg;

  static double lbToKg(double lb) => lb / lbPerKg;

  static double cmToInches(double cm) => cm * inchesPerCm;

  static double inchesToCm(double inches) => inches / inchesPerCm;

  /// Weight value without its unit, e.g. `70` metric, `154` imperial.
  static String weightValue(num kg, AppUnits units) {
    return units.isImperial
        ? kgToLb(kg.toDouble()).round().toString()
        : kg.round().toString();
  }

  static String weightUnit(AppUnits units) =>
      units.isImperial ? 'lb' : 'kg';

  /// Weight with unit and one decimal for deltas, e.g. `2.0 kg`,
  /// `4.4 lb`. Used by the goal card where tenths matter.
  static String weightDelta(double kg, AppUnits units) {
    final double value = units.isImperial ? kgToLb(kg) : kg;
    return '${value.toStringAsFixed(1)} ${weightUnit(units)}';
  }

  /// Height display: `175` metric (unit shown separately), `5'9"`
  /// imperial (unit baked in, inches rounded to the nearest inch).
  static String heightValue(double cm, AppUnits units) {
    if (!units.isImperial) {
      return cm.round().toString();
    }
    final int totalInches = cmToInches(cm).round();
    final int feet = totalInches ~/ 12;
    final int inches = totalInches % 12;
    return '$feet\'$inches"';
  }

  /// Waist display with unit, e.g. `80 cm`, `31.5 in`.
  static String waistValue(double cm, AppUnits units) {
    if (!units.isImperial) {
      return '${cm.round()} cm';
    }
    return '${cmToInches(cm).toStringAsFixed(1)} in';
  }

  /// Ideal-weight range without unit, e.g. `56.7 – 76.3` metric,
  /// `125 – 168` imperial (whole pounds; tenths of a pound imply a
  /// precision the estimate does not have).
  static String weightRange(double minKg, double maxKg, AppUnits units) {
    if (!units.isImperial) {
      return '${minKg.toStringAsFixed(1)} – ${maxKg.toStringAsFixed(1)}';
    }
    return '${kgToLb(minKg).round()} – ${kgToLb(maxKg).round()}';
  }
}
