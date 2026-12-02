part of './../export_manager/export_manager.dart';

TextStyle buildTextStyle({
  required double fontSize,
  required BuildContext context,
  double? letterSpacing,
  Color? color,
  FontWeight? fontWeight,
}) {
  return TextStyle(
    color: color ?? Colors.white,
    fontSize: getResponsiveFontSize(context, fontSize: fontSize.sp),
    fontWeight: fontWeight ?? FontWeight.w600,
    letterSpacing: letterSpacing,
  );
}
