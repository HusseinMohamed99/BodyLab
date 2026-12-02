part of './../core/helpers/export_manager/export_manager.dart';

class BodyResultScreen extends StatelessWidget {
  const BodyResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BodyCubit, BodyState>(
      builder: (context, state) {
        final BodyResult? result = state.result;
        if (result == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                'Your Result',
                style: buildTextStyle(fontSize: 20, context: context),
              ),
            ),
            body: const Center(
              child: Text('No result yet — calculate first.'),
            ),
          );
        }
        final BodyCubit cubit = BodyCubit.get(context);
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Your Result',
              style: buildTextStyle(fontSize: 20, context: context),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Column(
              children: [
                BodyGauge(
                  bmi: result.bmi,
                  categoryColor: result.categoryColor,
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: result.categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(
                      color: result.categoryColor,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    result.category,
                    style: buildTextStyle(
                      fontSize: 20,
                      context: context,
                      color: result.categoryColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  result.interpretation,
                  textAlign: TextAlign.center,
                  style: buildTextStyle(
                    fontSize: 15,
                    context: context,
                    color: ColorManager.mutedColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 20.h),
                HealthScoreRing(score: result.healthScore),
                SizedBox(height: 20.h),
                const ResultSectionTitle(title: 'Your numbers'),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    StatTile(
                      label: 'BMR',
                      value: '${result.bmr}',
                      unit: 'kcal / day',
                      icon: Icons.local_fire_department_rounded,
                      color: ColorManager.pinkColor,
                    ),
                    SizedBox(width: 10.w),
                    StatTile(
                      label: 'Daily calories',
                      value: '${result.tdee}',
                      unit: 'kcal / day',
                      icon: Icons.restaurant_rounded,
                      color: ColorManager.limeColor,
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    StatTile(
                      label: 'Ideal weight',
                      value:
                          '${result.idealWeightMin.toStringAsFixed(1)} – ${result.idealWeightMax.toStringAsFixed(1)}',
                      unit: 'kg',
                      icon: Icons.monitor_weight_rounded,
                      color: ColorManager.cyanColor,
                    ),
                    SizedBox(width: 10.w),
                    StatTile(
                      label: 'Body fat',
                      value: '${result.bodyFat.toStringAsFixed(1)}%',
                      unit: 'estimate',
                      icon: Icons.pie_chart_rounded,
                      color: ColorManager.orangeColor,
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                const ResultSectionTitle(title: 'Calorie goals'),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    _GoalChip(
                      label: 'Lose',
                      value: '${result.tdee - 500}',
                    ),
                    SizedBox(width: 10.w),
                    _GoalChip(
                      label: 'Maintain',
                      value: '${result.tdee}',
                      highlighted: true,
                    ),
                    SizedBox(width: 10.w),
                    _GoalChip(
                      label: 'Gain',
                      value: '${result.tdee + 500}',
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                const ResultSectionTitle(title: 'What to do next'),
                SizedBox(height: 10.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: ColorManager.cardColor,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(color: ColorManager.cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: result.tips
                        .map(
                          (tip) => Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 20.sp,
                                  color: result.categoryColor,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: buildTextStyle(
                                      fontSize: 14,
                                      context: context,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Estimates only — not medical advice.',
                  textAlign: TextAlign.center,
                  style: buildTextStyle(
                    fontSize: 12,
                    context: context,
                    color: ColorManager.mutedColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: ColorManager.limeColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                        ),
                        child: Text(
                          'Check again',
                          style: buildTextStyle(
                            fontSize: 16,
                            context: context,
                            color: ColorManager.limeColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.limeColor,
                          foregroundColor: ColorManager.blackColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                        ),
                        child: Text(
                          'My history',
                          style: buildTextStyle(
                            fontSize: 16,
                            context: context,
                            color: ColorManager.blackColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: highlighted
              ? ColorManager.limeColor
              : ColorManager.cardColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: highlighted
                ? ColorManager.limeColor
                : ColorManager.cardBorderColor,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: buildTextStyle(
                fontSize: 13,
                context: context,
                color: highlighted
                    ? ColorManager.blackColor
                    : ColorManager.mutedColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              value,
              style: buildTextStyle(
                fontSize: 18,
                context: context,
                color: highlighted
                    ? ColorManager.blackColor
                    : ColorManager.whiteColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'kcal',
              style: buildTextStyle(
                fontSize: 11,
                context: context,
                color: highlighted
                    ? ColorManager.blackColor
                    : ColorManager.mutedColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
