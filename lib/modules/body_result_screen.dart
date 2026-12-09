part of './../core/helpers/export_manager/export_manager.dart';

class BodyResultScreen extends StatelessWidget {
  const BodyResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BodyCubit, BodyState>(
      builder: (BuildContext context, BodyState state) {
        if (state.isCalculating) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Back',
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: ColorManager.whiteColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Your Result',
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
                'Your Result',
                style: AppTextStyles.title(context),
              ),
            ),
            body: Center(
              child: Text(
                'No result yet — calculate first.',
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
            ? 'set waist on input'
            : (result.whtrCategory ?? _whtrLabel(result.whtr!));

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: ColorManager.whiteColor,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Your Result',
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
                const ResultSectionTitle(title: 'Your numbers'),
                SizedBox(height: AppSpacing.md.h),
                Row(
                  children: <Widget>[
                    StatTile(
                      label: 'BMR',
                      value: '${result.bmr}',
                      unit: 'kcal / day',
                      icon: Icons.local_fire_department_rounded,
                      color: ColorManager.pinkColor,
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    StatTile(
                      label: 'Daily calories',
                      value: '${result.tdee}',
                      unit: 'kcal / day',
                      icon: Icons.restaurant_rounded,
                      color: ColorManager.limeColor,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md.h),
                Row(
                  children: <Widget>[
                    StatTile(
                      label: 'Ideal weight',
                      value: idealWeightRange,
                      unit: AppUnitsFormatter.weightUnit(state.units),
                      icon: Icons.monitor_weight_rounded,
                      color: ColorManager.cyanColor,
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    StatTile(
                      label: 'Body fat',
                      value: '${result.bodyFat.toStringAsFixed(1)}%',
                      unit: result.bodyFatCategory ?? 'estimate',
                      icon: Icons.pie_chart_rounded,
                      color: ColorManager.orangeColor,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md.h),
                Row(
                  children: <Widget>[
                    StatTile(
                      label: 'Water',
                      value: result.waterLiters.toStringAsFixed(1),
                      unit: 'liters / day',
                      icon: Icons.water_drop_rounded,
                      color: ColorManager.cyanColor,
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    StatTile(
                      label: 'Waist-to-height',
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
                const ResultSectionTitle(title: 'Calorie goals'),
                SizedBox(height: AppSpacing.md.h),
                _SegmentedMetricRow(
                  segments: <_MetricSegmentData>[
                    _MetricSegmentData(
                      label: 'Lose',
                      value: '${result.loseCalories}',
                      unit: 'kcal',
                    ),
                    _MetricSegmentData(
                      label: 'Maintain',
                      value: '${result.maintainCalories}',
                      unit: 'kcal',
                      highlighted: true,
                    ),
                    _MetricSegmentData(
                      label: 'Gain',
                      value: '${result.gainCalories}',
                      unit: 'kcal',
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl.h),
                const ResultSectionTitle(title: 'Your macros'),
                SizedBox(height: AppSpacing.md.h),
                _SegmentedMetricRow(
                  segments: <_MetricSegmentData>[
                    _MetricSegmentData(
                      label: 'Protein',
                      value: '${result.proteinGrams}',
                      unit: 'g',
                      accentColor: ColorManager.pinkColor,
                    ),
                    _MetricSegmentData(
                      label: 'Carbs',
                      value: '${result.carbsGrams}',
                      unit: 'g',
                      accentColor: ColorManager.cyanColor,
                    ),
                    _MetricSegmentData(
                      label: 'Fat',
                      value: '${result.fatGrams}',
                      unit: 'g',
                      accentColor: ColorManager.orangeColor,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl.h),
                const ResultSectionTitle(title: 'What to do next'),
                SizedBox(height: AppSpacing.md.h),
                _TipsChecklistCard(
                  tips: result.tips,
                  accentColor: result.categoryColor,
                ),
                SizedBox(height: AppSpacing.lg.h),
                Text(
                  'Estimates only — not medical advice.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption(context),
                ),
                SizedBox(height: AppSpacing.lg.h),
                SizedBox(
                  width: double.infinity,
                  child: Semantics(
                    button: true,
                    label: 'Share my result',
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
                        'Share my result',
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
                        label: 'Check again',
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
                            'Check again',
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
                        label: 'My history',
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
                            'My history',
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
              result.category,
              style: AppTextStyles.title(
                context,
                color: result.categoryColor,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.md.h),
          Text(
            result.interpretation,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(
              context,
              color: ColorManager.mutedColor,
            ),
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
                    '${result.bmiDelta!.abs().toStringAsFixed(1)}'
                    ' since last check',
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

class _MetricSegmentData {
  const _MetricSegmentData({
    required this.label,
    required this.value,
    required this.unit,
    this.highlighted = false,
    this.accentColor,
  });

  final String label;
  final String value;
  final String unit;
  final bool highlighted;
  final Color? accentColor;
}

class _SegmentedMetricRow extends StatelessWidget {
  const _SegmentedMetricRow({required this.segments});

  final List<_MetricSegmentData> segments;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          children: List<Widget>.generate(segments.length * 2 - 1, (int i) {
            if (i.isOdd) {
              return const VerticalDivider(
                width: 1,
                thickness: 1,
                color: ColorManager.dividerColor,
              );
            }
            final _MetricSegmentData segment = segments[i ~/ 2];
            final bool highlighted = segment.highlighted;
            return Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: AppSpacing.lg.h,
                  horizontal: AppSpacing.sm.w,
                ),
                color: highlighted
                    ? ColorManager.limeColor
                    : Colors.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (segment.accentColor != null) ...<Widget>[
                      Container(
                        width: 20.w,
                        height: 3.h,
                        decoration: BoxDecoration(
                          color: segment.accentColor,
                          borderRadius: BorderRadius.circular(AppRadius.sm.r),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs.h),
                    ],
                    Text(
                      segment.label,
                      style: AppTextStyles.caption(
                        context,
                        color: highlighted
                            ? ColorManager.blackColor
                            : ColorManager.mutedColor,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      segment.value,
                      style: AppTextStyles.title(
                        context,
                        color: highlighted
                            ? ColorManager.blackColor
                            : ColorManager.whiteColor,
                      ),
                    ),
                    Text(
                      segment.unit,
                      style: AppTextStyles.caption(
                        context,
                        color: highlighted
                            ? ColorManager.blackColor
                            : ColorManager.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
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
        ? 'You are at your goal.'
        : diff > 0
            ? '${AppUnitsFormatter.weightDelta(diff, units)} to lose'
            : '${AppUnitsFormatter.weightDelta(diff.abs(), units)} '
                'to gain';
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
                      'Your goal: $goalText',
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
              'About ${_etaWeeks(diff)} weeks at this pace '
              '(500 kcal a day).',
              style: AppTextStyles.caption(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _TipsChecklistCard extends StatelessWidget {
  const _TipsChecklistCard({
    required this.tips,
    required this.accentColor,
  });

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
                    tips[index],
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
  final StringBuffer buffer = StringBuffer()
    ..writeln('My BodyLab report:')
    ..writeln('BMI: ${result.bmi.toStringAsFixed(1)} (${result.category})')
    ..writeln('BMR: ${result.bmr} kcal/day')
    ..writeln('Daily calories: ${result.tdee} kcal')
    ..writeln(
      'Ideal weight: ${result.idealWeightMin.toStringAsFixed(1)} - '
      '${result.idealWeightMax.toStringAsFixed(1)} kg',
    )
    ..writeln('Body fat: ~${result.bodyFat.toStringAsFixed(1)}%')
    ..writeln('Health score: ${result.healthScore}/100')
    ..write('Calculated with BodyLab');
  return buffer.toString();
}
