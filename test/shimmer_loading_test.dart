import 'package:bodylab/core/helpers/export_manager/export_manager.dart';
import 'package:bodylab/cubit/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (BuildContext context, Widget? _) {
      return MaterialApp(
        theme: ThemeData(
          scaffoldBackgroundColor: ColorManager.backgroundColor,
        ),
        home: Scaffold(body: child),
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('BodyCubit starts not ready and becomes ready after loading',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final BodyCubit cubit = BodyCubit();
    addTearDown(cubit.close);

    expect(cubit.state.isReady, isFalse);
    expect(cubit.state.isCalculating, isFalse);

    await cubit.stream.firstWhere((BodyState s) => s.isReady);
    expect(cubit.state.isReady, isTrue);
  });

  test('calculate toggles isCalculating and ends with a result', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final BodyCubit cubit = BodyCubit();
    addTearDown(cubit.close);
    await cubit.stream.firstWhere((BodyState s) => s.isReady);

    final Future<void> done = cubit.calculate();
    expect(cubit.state.isCalculating, isTrue);
    await done;
    expect(cubit.state.isCalculating, isFalse);
    expect(cubit.state.result, isNotNull);
  });

  testWidgets('Skeleton placeholders render shimmer shapes',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(const CheckSkeleton()));
    await tester.pump();
    expect(find.byType(Shimmer), findsWidgets);

    await tester.pumpWidget(_wrap(const HistorySkeleton()));
    await tester.pump();
    expect(find.byType(Shimmer), findsWidgets);

    await tester.pumpWidget(_wrap(const ResultSkeleton()));
    await tester.pump();
    expect(find.byType(Shimmer), findsWidgets);
  });
}
