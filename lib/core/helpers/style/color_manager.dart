part of './../export_manager/export_manager.dart';

class ColorManager {
  // Backgrounds & surfaces
  static const Color backgroundColor = Color(0xFF0B0B14);
  static const Color surfaceSubtleColor = Color(0xFF12121E);
  static const Color cardColor = Color(0xFF171724);
  static const Color surfaceElevatedColor = Color(0xFF1E1E30);
  static const Color dialogSurfaceColor = Color(0xFF1C1C2E);
  static const Color cardBorderColor = Color(0xFF262640);
  static const Color dividerColor = Color(0xFF262640);

  // Interactive & disabled states
  static const Color disabledColor = Color(0xFF2C2C3E);
  static const Color disabledTextColor = Color(0xFF6B6B82);

  // Brand — neon lab
  static const Color limeColor = Color(0xFFC8F542);
  static const Color pinkColor = Color(0xFFFF5C8A);
  static const Color cyanColor = Color(0xFF4DE3FF);

  // Text
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color mutedColor = Color(0xFF9A9AB0);
  static const Color blackColor = Color(0xFF000000);

  // Categories
  static const Color blueColor = Color(0xFF4DE3FF);
  static const Color greenColor = Color(0xFF3DDC84);
  static const Color orangeColor = Color(0xFFFFB020);
  static const Color redColor = Color(0xFFFF4D5E);
  static const Color greyColor = Color(0xFF9E9E9E);

  // Semantic aliases matching the category colors
  static const Color successColor = greenColor;
  static const Color warningColor = orangeColor;
  static const Color errorColor = redColor;
  static const Color infoColor = cyanColor;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 30;
}
