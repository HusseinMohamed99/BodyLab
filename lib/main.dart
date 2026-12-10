import 'dart:async';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/reminder_service.dart';
import 'package:bodylab/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

const String _sentryDsn = String.fromEnvironment('SENTRY_DSN');

const Map<String, Object> _remoteConfigDefaults = <String, Object>{
  'force_update_enabled': false,
  'min_supported_version': '2.1.0',
  'latest_version': '2.5.1',
};

Future<void> _initRemoteConfig() async {
  try {
    if (Firebase.apps.isEmpty) {
      return;
    }
    final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 12),
      ),
    );
    await remoteConfig.setDefaults(_remoteConfigDefaults);
    // Fetch in the background so offline cold starts never block on network.
    unawaited(
      remoteConfig.fetchAndActivate().then<void>(
        (_) {},
        onError: (Object _) {},
      ),
    );
  } catch (_) {
    // Remote Config is optional — local defaults keep the app working offline.
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Dark Neon Lab system bars from the first frame (splash included):
  // light icons on the app background color. 0xFF0B0B14 is
  // ColorManager.backgroundColor, inlined to avoid importing the
  // export barrel into main.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0B0B14),
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF0B0B14),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase is not configured for this platform (e.g. web or
    // desktop) — BodyLab works fully offline, so keep going without it.
  }
  await LanguageController.load();
  unawaited(ReminderService.reapplySaved());
  await _initRemoteConfig();
  await ScreenUtil.ensureScreenSize();

  if (_sentryDsn.isEmpty) {
    runApp(const BodyLabApp());
    return;
  }

  bool appStarted = false;
  try {
    await SentryFlutter.init(
      (SentryFlutterOptions options) {
        options.dsn = _sentryDsn;
        options.sendDefaultPii = false;
      },
      appRunner: () {
        appStarted = true;
        runApp(const BodyLabApp());
      },
    );
  } catch (_) {
    // Sentry failure must never stop the app from starting.
    if (!appStarted) {
      runApp(const BodyLabApp());
    }
  }
}
