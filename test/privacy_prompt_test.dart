import 'package:bodylab/bodylab_app.dart';
import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall call) async => null,
        );
  });
  testWidgets('Privacy prompt shows once, agree persists and never returns', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      OnboardingPreferences.seenKey: true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Your privacy first'), findsOneWidget);
    expect(find.text('Read policy'), findsOneWidget);
    expect(find.text('Agree'), findsOneWidget);

    // Reading the policy copies the link and keeps the prompt open.
    await tester.tap(find.text('Read policy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your privacy first'), findsOneWidget);
    expect(
      find.text('Privacy policy link copied', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();
    expect(find.text('Your privacy first'), findsNothing);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(PrivacyPreferences.seenKey), isTrue);

    // Relaunch: prompt must not return.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();
    expect(find.text('Your privacy first'), findsNothing);
    expect(find.text('Know your body.'), findsOneWidget);
  });

  testWidgets('Privacy prompt does not show when already agreed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      OnboardingPreferences.seenKey: true,
      PrivacyPreferences.seenKey: true,
    });
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Your privacy first'), findsNothing);
    expect(find.text('Know your body.'), findsOneWidget);
  });

  testWidgets('Privacy prompt renders in Arabic', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      OnboardingPreferences.seenKey: true,
      'bodylab_language_v1': 'ar',
    });
    LanguageController.notifier.value = AppLanguage.ar;
    addTearDown(() => LanguageController.notifier.value = AppLanguage.en);
    await tester.pumpWidget(const BodyLabApp());
    await tester.pumpAndSettle();

    expect(find.text('خصوصيتك أولًا'), findsOneWidget);
    expect(find.text('قراءة السياسة'), findsOneWidget);
    expect(find.text('أوافق'), findsOneWidget);
  });
}
