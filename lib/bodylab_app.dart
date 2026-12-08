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
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: MaterialApp(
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
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}
