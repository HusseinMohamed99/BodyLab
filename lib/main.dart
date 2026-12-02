import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/constant/constant.dart';
import 'package:bodylab/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ScreenUtil.ensureScreenSize();

  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  appName = 'BodyLab';
  appPackageName = packageInfo.packageName;
  appVersion = packageInfo.version;
  appBuildNumber = packageInfo.buildNumber;

  runApp(const BodyLabApp());
}
