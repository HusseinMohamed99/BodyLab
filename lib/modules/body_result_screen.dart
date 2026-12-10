part of './../core/helpers/export_manager/export_manager.dart';

class BodyResultScreen extends StatelessWidget {
  const BodyResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      builder: (BuildContext context) => BlocBuilder<BodyCubit, BodyState>(
        builder: (BuildContext context, BodyState state) {
          if (state.isCalculating) {
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  tooltip: context.strings.back,
                  icon: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.arrow_forward_ios_rounded
                        : Icons.arrow_back_ios_new_rounded,
                    color: ColorManager.whiteColor,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  context.strings.yourResult,
                  style: AppTextStyles.title(context),
                ),
              ),
              body: const ResultSkeleton(),
            );
          }
          final BodyResult? result = state.result;
          if (result == null) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  context.strings.yourResult,
                  style: AppTextStyles.title(context),
                ),
              ),
              body: Center(
                child: Text(
                  context.strings.noResultYet,
                  style: AppTextStyles.body(
                    context,
                    color: ColorManager.mutedColor,
                  ),
                ),
              ),
            );
          }

          final String idealWeightRange = AppUnitsFormatter.weightRange(
            result.idealWeightMin,
            result.idealWeightMax,
            state.units,
          );
          final String whtrUnit = result.whtr == null
              ? context.strings.setWaistOnInput
              : context.strings.whtrCategory(
                  result.whtrCategory ?? _whtrLabel(result.whtr!),
                );

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: context.strings.back,
                icon: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_forward_ios_rounded
                      : Icons.arrow_back_ios_new_rounded,
                  color: ColorManager.whiteColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                context.strings.yourResult,
                style: AppTextStyles.title(context),
              ),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg.w,
                vertical: AppSpacing.sm.h,
              ),
              child: Column(
                children: <Widget>[
                  BodyGauge(
                    bmi: result.bmi,
                    categoryColor: result.categoryColor,
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  _CategoryHeader(result: result),
                  SizedBox(height: AppSpacing.lg.h),
                  BmiScaleBar(bmi: result.bmi),
                  SizedBox(height: AppSpacing.xl.h),
                  HealthScoreRing(score: result.healthScore),
                  if (result.targetWeight != null &&
                      result.kgToGoal != null) ...<Widget>[
                    SizedBox(height: AppSpacing.lg.h),
                    _GoalProgressCard(
                      result: result,
                      history: state.history,
                      units: state.units,
                    ),
                  ],
                  SizedBox(height: AppSpacing.xl.h),
                  ResultSectionTitle(title: context.strings.yourNumbers),
                  SizedBox(height: AppSpacing.md.h),
                  Row(
                    children: <Widget>[
                      StatTile(
                        label: context.strings.bmr,
                        value: '${result.bmr}',
                        unit: context.strings.kcalPerDay,
                        icon: Icons.local_fire_department_rounded,
                        color: ColorManager.pinkColor,
                      ),
                      SizedBox(width: AppSpacing.md.w),
                      StatTile(
                        label: context.strings.dailyCalories,
                        value: '${result.tdee}',
                        unit: context.strings.kcalPerDay,
                        icon: Icons.restaurant_rounded,
                        color: ColorManager.limeColor,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Row(
                    children: <Widget>[
                      StatTile(
                        label: context.strings.idealWeight,
                        value: idealWeightRange,
                        unit: AppUnitsFormatter.weightUnit(state.units),
                        icon: Icons.monitor_weight_rounded,
                        color: ColorManager.cyanColor,
                      ),
                      SizedBox(width: AppSpacing.md.w),
                      StatTile(
                        label: context.strings.bodyFat,
                        value: '${result.bodyFat.toStringAsFixed(1)}%',
                        unit: context.strings.bodyFatCategory(
                          result.bodyFatCategory,
                        ),
                        icon: Icons.pie_chart_rounded,
                        color: ColorManager.orangeColor,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Row(
                    children: <Widget>[
                      StatTile(
                        label: context.strings.water,
                        value: result.waterLiters.toStringAsFixed(1),
                        unit: context.strings.litersPerDay,
                        icon: Icons.water_drop_rounded,
                        color: ColorManager.cyanColor,
                      ),
                      SizedBox(width: AppSpacing.md.w),
                      StatTile(
                        label: context.strings.waistToHeight,
                        value: result.whtr == null
                            ? '—'
                            : result.whtr!.toStringAsFixed(2),
                        unit: whtrUnit,
                        icon: Icons.straighten_rounded,
                        color: ColorManager.orangeColor,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl.h),
                  ResultSectionTitle(title: context.strings.calorieGoals),
                  SizedBox(height: AppSpacing.md.h),
                  Row(
                    children: <Widget>[
                      _CalorieGoalCard(
                        label: context.strings.lose,
                        calories: result.loseCalories,
                        color: ColorManager.cyanColor,
                      ),
                      SizedBox(width: AppSpacing.md.w),
                      _CalorieGoalCard(
                        label: context.strings.maintain,
                        calories: result.maintainCalories,
                        color: ColorManager.limeColor,
                      ),
                      SizedBox(width: AppSpacing.md.w),
                      _CalorieGoalCard(
                        label: context.strings.gain,
                        calories: result.gainCalories,
                        color: ColorManager.pinkColor,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl.h),
                  ResultSectionTitle(title: context.strings.yourMacros),
                  SizedBox(height: AppSpacing.md.h),
                  MacrosDonut(result: result),
                  SizedBox(height: AppSpacing.xl.h),
                  ResultSectionTitle(title: context.strings.whatToDoNext),
                  SizedBox(height: AppSpacing.md.h),
                  _TipsChecklistCard(
                    tips: result.tips,
                    accentColor: result.categoryColor,
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  Text(
                    context.strings.estimatesOnly,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption(context),
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  SizedBox(
                    width: double.infinity,
                    child: Semantics(
                      button: true,
                      label: context.strings.shareMyResult,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // iPad needs an anchor rect or Share crashes with a
                          // UIPopoverPresentationController exception.
                          final RenderBox? box =
                              context.findRenderObject() as RenderBox?;
                          Share.share(
                            _shareText(result),
                            sharePositionOrigin: box == null
                                ? Rect.zero
                                : box.localToGlobal(Offset.zero) & box.size,
                          );
                        },
                        icon: const Icon(
                          Icons.share_rounded,
                          color: ColorManager.limeColor,
                        ),
                        label: Text(
                          context.strings.shareMyResult,
                          style: AppTextStyles.title(
                            context,
                            color: ColorManager.limeColor,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          side: const BorderSide(color: ColorManager.limeColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.md.h,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: context.strings.checkAgain,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              side: const BorderSide(
                                color: ColorManager.cardBorderColor,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md.r,
                                ),
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.md.h,
                              ),
                            ),
                            child: Text(
                              context.strings.checkAgain,
                              style: AppTextStyles.title(
                                context,
                                color: ColorManager.whiteColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.md.w),
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: context.strings.myHistory,
                          child: ElevatedButton(
                            onPressed: () {
                              HomeShell.selectTab(2);
                              Navigator.of(context).popUntil(
                                (Route<dynamic> route) => route.isFirst,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              backgroundColor: ColorManager.limeColor,
                              foregroundColor: ColorManager.blackColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md.r,
                                ),
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.md.h,
                              ),
                            ),
                            child: Text(
                              context.strings.myHistory,
                              style: AppTextStyles.title(
                                context,
                                color: ColorManager.blackColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.result});

  final BodyResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl.w,
              vertical: AppSpacing.sm.h,
            ),
            decoration: BoxDecoration(
              color: result.categoryColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.pill.r),
              border: Border.all(color: result.categoryColor, width: 1.5),
            ),
            child: Text(
              context.strings.category(result.category),
              style: AppTextStyles.title(context, color: result.categoryColor),
            ),
          ),
          SizedBox(height: AppSpacing.md.h),
          Text(
            context.strings.interpretation(result.interpretation),
            textAlign: TextAlign.center,
            style: AppTextStyles.body(context, color: ColorManager.mutedColor),
          ),
          if (result.bmiDelta != null) ...<Widget>[
            SizedBox(height: AppSpacing.md.h),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md.w,
                vertical: AppSpacing.xs.h,
              ),
              decoration: BoxDecoration(
                color: ColorManager.surfaceSubtleColor,
                borderRadius: BorderRadius.circular(AppRadius.pill.r),
                border: Border.all(color: ColorManager.cardBorderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    result.bmiDelta! >= 0
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 15.sp,
                    color: ColorManager.limeColor,
                  ),
                  SizedBox(width: AppSpacing.xs.w),
                  Text(
                    context.strings.sinceLastCheck(
                      result.bmiDelta!.abs().toStringAsFixed(1),
                    ),
                    style: AppTextStyles.caption(
                      context,
                      color: ColorManager.mutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One calorie-goal card (lose / maintain / gain) in the Calorie
/// goals row. Values come from [BodyResult] getters so the 1200
/// kcal floor on the lose goal is applied in one place.
class _CalorieGoalCard extends StatelessWidget {
  const _CalorieGoalCard({
    required this.label,
    required this.calories,
    required this.color,
  });

  final String label;
  final int calories;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm.w,
          vertical: AppSpacing.md.h,
        ),
        decoration: BoxDecoration(
          color: ColorManager.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          border: Border.all(color: ColorManager.cardBorderColor),
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.caption(
                context,
              ).copyWith(color: color, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSpacing.xs.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$calories', style: AppTextStyles.title(context)),
            ),
            Text(context.strings.kcal, style: AppTextStyles.caption(context)),
          ],
        ),
      ),
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  const _GoalProgressCard({
    required this.result,
    required this.history,
    required this.units,
  });

  final BodyResult result;
  final List<BodyResult> history;
  final AppUnits units;

  double? _computeStoredProgress() {
    final int? target = result.targetWeight;
    final double? currentDiff = result.kgToGoal;
    if (target == null || currentDiff == null) {
      return null;
    }
    final List<BodyResult> matchingChecks = history
        .where(
          (BodyResult entry) =>
              entry.targetWeight == target && entry.kgToGoal != null,
        )
        .toList();
    if (matchingChecks.length < 2) {
      return null;
    }
    final double startAbs = matchingChecks.last.kgToGoal!.abs();
    final double currentAbs = currentDiff.abs();
    if (currentAbs < 0.05) {
      return 1.0;
    }
    if (startAbs < 0.05) {
      return null;
    }
    return ((startAbs - currentAbs) / startAbs).clamp(0.0, 1.0);
  }

  /// Weeks to target at a steady 500 kcal/day deficit or surplus,
  /// using roughly 7700 kcal per kg of body weight.
  int _etaWeeks(double kgToGoal) {
    final double weeks = kgToGoal.abs() * 7700 / (500 * 7);
    return weeks.ceil().clamp(1, 520).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final double diff = result.kgToGoal!;
    final String line = diff.abs() < 0.05
        ? context.strings.atYourGoal
        : diff > 0
        ? context.strings.toLose(AppUnitsFormatter.weightDelta(diff, units))
        : context.strings.toGain(
            AppUnitsFormatter.weightDelta(diff.abs(), units),
          );
    final double? progress = _computeStoredProgress();
    final String goalText =
        '${AppUnitsFormatter.weightValue(result.targetWeight!, units)} '
        '${AppUnitsFormatter.weightUnit(units)}';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.limeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        border: Border.all(color: ColorManager.limeColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.flag_rounded,
                size: 26.sp,
                color: ColorManager.limeColor,
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.strings.yourGoal(goalText),
                      style: AppTextStyles.title(context),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      line,
                      style: AppTextStyles.body(
                        context,
                        color: ColorManager.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (progress != null) ...<Widget>[
            SizedBox(height: AppSpacing.md.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill.r),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8.h,
                backgroundColor: ColorManager.cardBorderColor,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  ColorManager.limeColor,
                ),
              ),
            ),
          ],
          if (diff.abs() >= 0.05) ...<Widget>[
            SizedBox(height: AppSpacing.md.h),
            Text(
              context.strings.etaWeeks(_etaWeeks(diff)),
              style: AppTextStyles.caption(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _TipsChecklistCard extends StatelessWidget {
  const _TipsChecklistCard({required this.tips, required this.accentColor});

  final List<String> tips;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List<Widget>.generate(tips.length, (int index) {
          final bool isLast = index == tips.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.check_circle_rounded,
                  size: 20.sp,
                  color: accentColor,
                ),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: Text(
                    context.strings.tip(tips[index]),
                    style: AppTextStyles.body(context),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

String _whtrLabel(double whtr) {
  if (whtr < 0.5) {
    return 'healthy';
  }
  if (whtr <= 0.6) {
    return 'watch it';
  }
  return 'high';
}

String _shareText(BodyResult result) {
  return AppStrings.current.shareReport(
    bmi: result.bmi.toStringAsFixed(1),
    category: result.category,
    bmr: result.bmr,
    tdee: result.tdee,
    idealMin: result.idealWeightMin.toStringAsFixed(1),
    idealMax: result.idealWeightMax.toStringAsFixed(1),
    bodyFat: result.bodyFat.toStringAsFixed(1),
    healthScore: result.healthScore,
  );
}
