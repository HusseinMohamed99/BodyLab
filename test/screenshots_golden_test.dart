// Landing-page screenshot generator (not a regression test).
//
// Renders the real app screens with seeded, realistic data at phone
// size (390x844 logical @3x = 1170x2532 px) and writes PNGs straight
// into docs/screenshots/ via golden files. Skipped unless run with:
//
//   flutter test test/screenshots_golden_test.dart \
//     --dart-define=GENERATE_SCREENSHOTS=true --update-goldens
//
// so CI never depends on golden rendering. Fonts are loaded from the
// bundled Space Grotesk, the system Noto Sans Arabic (the app's
// declared Arabic fallback), Roboto and MaterialIcons so text and
// icons render as they do on a device instead of test-font boxes.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const bool _generate = bool.fromEnvironment('GENERATE_SCREENSHOTS');

Future<void> _loadFont(String family, List<String> paths) async {
  final FontLoader loader = FontLoader(family);
  for (final String path in paths) {
    final File file = File(path);
    if (!file.existsSync()) {
      continue;
    }
    final Uint8List bytes = await file.readAsBytes();
    loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFont('SpaceGrotesk', <String>[
    'assets/fonts/SpaceGrotesk-Regular.ttf',
    'assets/fonts/SpaceGrotesk-Medium.ttf',
    'assets/fonts/SpaceGrotesk-Bold.ttf',
  ]);
  await _loadFont('Noto Sans Arabic', <String>[
    '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
  ]);
  final String flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/workspace/toolchain/flutter';
  final String materialFonts =
      '$flutterRoot/bin/cache/artifacts/material_fonts';
  await _loadFont('Roboto', <String>[
    '$materialFonts/Roboto-Regular.ttf',
    '$materialFonts/Roboto-Medium.ttf',
    '$materialFonts/Roboto-Bold.ttf',
  ]);
  await _loadFont('MaterialIcons', <String>[
    '$materialFonts/MaterialIcons-Regular.otf',
  ]);
}

BodyResult _check({
  required double bmi,
  required int weightKg,
  required DateTime date,
  double? bmiDelta,
}) {
  final int tdee = 2594;
  return BodyResult(
    bmi: bmi,
    bmr: 1674,
    tdee: tdee,
    idealWeightMin: 56.7,
    idealWeightMax: 76.3,
    bodyFat: 16.5,
    healthScore: 100,
    category: 'Normal',
    categoryColor: ColorManager.greenColor,
    interpretation: 'Right in the healthy zone. Nice work.',
    tips: const <String>[
      'Keep moving 150 minutes a week.',
      'Protect your sleep — 7 to 9 hours.',
    ],
    date: date,
    waterLiters: 2.5,
    proteinGrams: 195,
    carbsGrams: 259,
    fatGrams: 86,
    whtr: 0.46,
    bmiDelta: bmiDelta,
    targetWeight: 68,
    kgToGoal: (weightKg - 68).toDouble(),
    weightKg: weightKg,
    waistCm: 80,
    isMale: true,
  );
}

Map<String, Object> _seededPrefs({required bool onboardingSeen}) {
  final DateTime now = DateTime.now();
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));
  String dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  final List<BodyResult> history = <BodyResult>[
    _check(bmi: 22.9, weightKg: 70, date: daysAgo(1), bmiDelta: -0.4),
    _check(bmi: 23.3, weightKg: 71, date: daysAgo(15), bmiDelta: -0.4),
    _check(bmi: 23.7, weightKg: 73, date: daysAgo(29), bmiDelta: -0.4),
    _check(bmi: 24.1, weightKg: 74, date: daysAgo(43)),
  ];

  // Goal is 70 kg x 35 ml = 2450 ml. Five goal days in a row ending
  // yesterday, today partly done: a live 5-day streak.
  final Map<String, int> water = <String, int>{
    dayKey(daysAgo(0)): 1750,
    dayKey(daysAgo(1)): 2500,
    dayKey(daysAgo(2)): 2625,
    dayKey(daysAgo(3)): 2500,
    dayKey(daysAgo(4)): 2750,
    dayKey(daysAgo(5)): 2500,
    dayKey(daysAgo(6)): 1500,
  };

  final List<Map<String, dynamic>> weightLog = <Map<String, dynamic>>[
    for (final (int days, double kg) in <(int, double)>[
      (0, 70.2),
      (3, 70.6),
      (7, 71.1),
      (14, 71.8),
      (21, 72.4),
      (28, 73.0),
    ])
      <String, dynamic>{
        'date': daysAgo(days).toIso8601String(),
        'weightKg': kg,
      },
  ];

  return <String, Object>{
    'bodylab_onboarding_seen_v1': onboardingSeen,
    'bodylab_language_v1': 'en',
    'bodylab_inputs_v1': jsonEncode(<String, dynamic>{
      'isMale': true,
      'age': 28,
      'weight': 70,
      'height': 175.0,
      'activity': 2,
      'targetWeight': 68,
      'waist': 80.0,
    }),
    'bodylab_history_v1': jsonEncode(
      history.map((BodyResult r) => r.toJson()).toList(),
    ),
    'bodylab_water_v1': jsonEncode(water),
    'bodylab_weight_log_v1': jsonEncode(weightLog),
  };
}

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/screenshots/$name'),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets(
    'generate landing screenshots (English flow)',
    (WidgetTester tester) async {
      _phoneSize(tester);
      LanguageController.notifier.value = AppLanguage.en;
      SharedPreferences.setMockInitialValues(
        _seededPrefs(onboardingSeen: true),
      );
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();

      // Check tab.
      await _shot(tester, '01-check.png');

      // Result screen (gauge + BMI scale), then scrolled to numbers.
      await tester.ensureVisible(find.text('CALCULATE MY BODY'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CALCULATE MY BODY'));
      await tester.pumpAndSettle();
      await _shot(tester, '02-result.png');

      await tester.scrollUntilVisible(
        find.text('Your macros'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await _shot(tester, '03-result-numbers.png');

      // Back to shell, Water tab with streak.
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Water'));
      await tester.pumpAndSettle();
      await _shot(tester, '07-water.png');

      // History tab with stats, trend and weight log.
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await _shot(tester, '04-history.png');

      // Settings from the Check tab.
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();
      await _shot(tester, '08-settings.png');
    },
    skip: !_generate,
  );

  testWidgets(
    'generate landing screenshot (Arabic Check)',
    (WidgetTester tester) async {
      _phoneSize(tester);
      LanguageController.notifier.value = AppLanguage.ar;
      addTearDown(
        () => LanguageController.notifier.value = AppLanguage.en,
      );
      SharedPreferences.setMockInitialValues(
        _seededPrefs(onboardingSeen: true),
      );
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();
      await _shot(tester, '06-check-ar.png');
    },
    skip: !_generate,
  );

  testWidgets(
    'generate landing screenshot (onboarding)',
    (WidgetTester tester) async {
      _phoneSize(tester);
      LanguageController.notifier.value = AppLanguage.en;
      SharedPreferences.setMockInitialValues(
        _seededPrefs(onboardingSeen: false),
      );
      await tester.pumpWidget(const BodyLabApp());
      await tester.pumpAndSettle();
      await _shot(tester, '05-onboarding.png');
    },
    skip: !_generate,
  );
}
