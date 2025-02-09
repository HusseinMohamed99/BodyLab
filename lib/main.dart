import 'package:bmi_calculator/bmi_calculator_app.dart';
import 'package:bmi_calculator/core/helpers/constant/constant.dart';
import 'package:bmi_calculator/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  SentryWidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ScreenUtil.ensureScreenSize();
  await dotenv.load(fileName: ".env");

  if (kReleaseMode) {
    await SentryFlutter.init(
      (options) {
        options.dsn = dotenv.env['SentryDNS'];

        options.tracesSampleRate = 0.01;
      },
      appRunner: () => runApp(const SentryWidget(child: BmiCalculatorApp())),
    );
  } else {
    runApp(const BmiCalculatorApp());
  }

  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  appVersion = packageInfo.version;
}
