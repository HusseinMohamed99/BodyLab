part of './../core/helpers/export_manager/export_manager.dart';

class BodyScreen extends StatelessWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BodyCubit(),
      child: BlocBuilder<BodyCubit, BodyState>(
        builder: (context, state) {
          final BodyCubit cubit = BodyCubit.get(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(
                'BodyLab',
                style: buildTextStyle(
                  fontSize: 22,
                  context: context,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: const HistoryScreen(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.history_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Know your body.',
                    style: buildTextStyle(
                      fontSize: 30,
                      context: context,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'BMI, calories, ideal weight and more — in one tap.',
                    style: buildTextStyle(
                      fontSize: 14,
                      context: context,
                      color: ColorManager.mutedColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  CustomGenderWidget(cubit: cubit),
                  SizedBox(height: 12.h),
                  CustomHeightWidget(cubit: cubit),
                  SizedBox(height: 12.h),
                  CustomAgeAndWeightWidget(cubit: cubit),
                  SizedBox(height: 12.h),
                  ActivitySelector(cubit: cubit),
                  SizedBox(height: 12.h),
                  ChangeAgeAndWeightWidget(
                    title: 'TARGET WEIGHT',
                    value: state.targetWeight == null
                        ? '—'
                        : '${state.targetWeight}',
                    unit: 'kg',
                    onIncrement: cubit.incrementTarget,
                    onDecrement: cubit.decrementTarget,
                  ),
                  if (state.targetWeight != null)
                    TextButton(
                      onPressed: cubit.clearTarget,
                      child: Text(
                        'Clear goal',
                        style: buildTextStyle(
                          fontSize: 13,
                          context: context,
                          color: ColorManager.mutedColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  SizedBox(height: 12.h),
                  WaistCard(cubit: cubit),
                  SizedBox(height: 20.h),
                  CustomButtonCalculatorWidget(
                    onPressed: () async {
                      await cubit.calculate();
                      if (!context.mounted) {
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: cubit,
                            child: const BodyResultScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                  if (appVersion.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Center(
                      child: Text(
                        'BodyLab v$appVersion ($appBuildNumber)',
                        style: buildTextStyle(
                          fontSize: 11,
                          context: context,
                          color: ColorManager.mutedColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
