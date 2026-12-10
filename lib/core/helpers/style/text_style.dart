part of './../export_manager/export_manager.dart';

const String displayFontFamily = 'SpaceGrotesk';

TextStyle buildTextStyle({
  required double fontSize,
  required BuildContext context,
  double? letterSpacing,
  Color? color,
  FontWeight? fontWeight,
  String? fontFamily,
  double? height,
}) {
  final bool isArabic = LanguageController.current.isArabic;
  return TextStyle(
    color: color ?? ColorManager.whiteColor,
    fontSize: fontSize.sp,
    fontWeight: fontWeight ?? FontWeight.w600,
    // Letter spacing disconnects Arabic script; never apply it there.
    letterSpacing: isArabic ? null : letterSpacing,
    fontFamily: fontFamily,
    // Space Grotesk has no Arabic glyphs: fall back to the platform
    // Arabic font instead of tofu boxes.
    fontFamilyFallback: const <String>[
      'Noto Sans Arabic',
      'Roboto',
      'sans-serif',
    ],
    height: height,
  );
}

class AppTextStyles {
  /// Large display style for hero metrics such as the BMI number.
  static TextStyle displayLarge(BuildContext context, {Color? color}) {
    return buildTextStyle(
      context: context,
      fontSize: 48,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.0,
      color: color ?? ColorManager.whiteColor,
      fontFamily: displayFontFamily,
      height: 1.05,
    );
  }

  /// Screen and primary section headings (uses the display font).
  static TextStyle headline(BuildContext context, {Color? color}) {
    return buildTextStyle(
      context: context,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: color ?? ColorManager.whiteColor,
      fontFamily: displayFontFamily,
      height: 1.2,
    );
  }

  /// Card and subsection titles (uses the display font).
  static TextStyle title(BuildContext context, {Color? color}) {
    return buildTextStyle(
      context: context,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: color ?? ColorManager.whiteColor,
      fontFamily: displayFontFamily,
      height: 1.25,
    );
  }

  /// Standard body copy (system font).
  static TextStyle body(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
  }) {
    return buildTextStyle(
      context: context,
      fontSize: 14,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? ColorManager.whiteColor,
      height: 1.45,
    );
  }

  /// Secondary helper and metadata text (system font).
  static TextStyle caption(BuildContext context, {Color? color}) {
    return buildTextStyle(
      context: context,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: color ?? ColorManager.mutedColor,
      height: 1.35,
    );
  }

  /// Uppercase eyebrows, labels, and tag text (system font).
  static TextStyle overline(BuildContext context, {Color? color}) {
    return buildTextStyle(
      context: context,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: color ?? ColorManager.mutedColor,
      height: 1.2,
    );
  }
}
