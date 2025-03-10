import 'package:bmi_calculator/bmi_calculator_app.dart';
import 'package:bmi_calculator/core/helpers/constant/constant.dart';
import 'package:bmi_calculator/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ScreenUtil.ensureScreenSize();

  runApp(const BmiCalculatorApp());

  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  appVersion = packageInfo.version;
}
