import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BodyLabApp extends StatelessWidget {
  const BodyLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        // Respect the system text size up to 1.3x: layouts are
        // verified at that scale in tests, and beyond it the fixed
        // ScreenUtil design sizes overflow the cards. The clamp
        // keeps large-text users served without breaking layout.
        final TextScaler systemScaler = MediaQuery.textScalerOf(context);
        final double clampedScale = systemScaler
            .scale(1)
            .clamp(1.0, 1.3)
            .toDouble();
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(clampedScale)),
          // Rebuilds the whole tree (pushed routes included) when the
          // language changes, and flips directionality for Arabic.
          child: ValueListenableBuilder<AppLanguage>(
            valueListenable: LanguageController.notifier,
            builder: (BuildContext context, AppLanguage language, _) {
              return MaterialApp(
                title: 'BodyLab',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  brightness: Brightness.dark,
                  scaffoldBackgroundColor: ColorManager.backgroundColor,
                  appBarTheme: AppBarTheme(
                    backgroundColor: ColorManager.backgroundColor,
                    centerTitle: true,
                    titleTextStyle: buildTextStyle(
                      context: context,
                      fontSize: 25,
                      letterSpacing: 3,
                    ),
                    systemOverlayStyle: const SystemUiOverlayStyle(
                      statusBarColor: ColorManager.backgroundColor,
                      statusBarIconBrightness: Brightness.light,
                      statusBarBrightness: Brightness.dark,
                      systemNavigationBarColor: ColorManager.backgroundColor,
                      systemNavigationBarIconBrightness: Brightness.light,
                    ),
                  ),
                ),
                builder: (BuildContext context, Widget? child) {
                  return Directionality(
                    textDirection: language.direction,
                    child: child ?? const SizedBox.shrink(),
                  );
                },
                home: const SplashScreen(),
              );
            },
          ),
        );
      },
    );
  }
}
