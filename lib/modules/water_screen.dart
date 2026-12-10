part of './../core/helpers/export_manager/export_manager.dart';

/// Daily water tracker: goal from body weight (35 ml/kg), tap glasses
/// or use +/- to log intake. Intake persists per calendar day and a
/// new day starts from zero automatically.
class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      builder: (BuildContext context) => BlocBuilder<BodyCubit, BodyState>(
        builder: (BuildContext context, BodyState state) {
          final BodyCubit cubit = BodyCubit.get(context);
          final DateTime today = DateTime.now();
          final int goalMl = WaterMath.goalMl(state.weight);
          final int todayMl = WaterMath.mlOn(state.waterByDay, today);
          final int goalGlasses = WaterMath.goalGlasses(state.weight);
          final int filledGlasses = (todayMl / WaterMath.glassMl).round();
          final double progress = goalMl == 0
              ? 0
              : (todayMl / goalMl).clamp(0.0, 1.0).toDouble();
          final int percent = goalMl == 0
              ? 0
              : (todayMl * 100 / goalMl).round();
          final List<int> week = WaterMath.lastSevenDays(
            state.waterByDay,
            today,
          );

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Text(
                context.strings.waterTitle,
                style: AppTextStyles.title(context),
              ),
            ),
            body: !state.isReady
                ? const HistorySkeleton()
                : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg.w,
                      vertical: AppSpacing.sm.h,
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          context.strings.stayHydrated,
                          style: AppTextStyles.headline(context),
                        ),
                        SizedBox(height: AppSpacing.xs.h),
                        Text(
                          context.strings.waterGoalHint,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            context,
                            color: ColorManager.mutedColor,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl.h),
                        _WaterRing(
                          progress: progress,
                          todayMl: todayMl,
                          goalMl: goalMl,
                          percent: percent,
                        ),
                        SizedBox(height: AppSpacing.xl.h),
                        Wrap(
                          spacing: AppSpacing.sm.w,
                          runSpacing: AppSpacing.sm.h,
                          alignment: WrapAlignment.center,
                          children: List<Widget>.generate(goalGlasses, (
                            int index,
                          ) {
                            final bool filled = index < filledGlasses;
                            return Semantics(
                              button: true,
                              label: context.strings.setWaterGlasses(index + 1),
                              child: InkWell(
                                onTap: () {
                                  unawaited(HapticFeedback.selectionClick());
                                  unawaited(
                                    cubit.setWaterGlasses(
                                      filled && index == filledGlasses - 1
                                          ? index
                                          : index + 1,
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md.r,
                                ),
                                child: Container(
                                  width: 52.r,
                                  height: 64.r,
                                  decoration: BoxDecoration(
                                    color: filled
                                        ? ColorManager.cyanColor.withValues(
                                            alpha: 0.22,
                                          )
                                        : ColorManager.cardColor,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md.r,
                                    ),
                                    border: Border.all(
                                      color: filled
                                          ? ColorManager.cyanColor
                                          : ColorManager.cardBorderColor,
                                    ),
                                  ),
                                  child: Icon(
                                    filled
                                        ? Icons.water_drop_rounded
                                        : Icons.water_drop_outlined,
                                    color: filled
                                        ? ColorManager.cyanColor
                                        : ColorManager.mutedColor,
                                    size: 26.r,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: AppSpacing.md.h),
                        Text(
                          context.strings.glassesLine(
                            filledGlasses,
                            goalGlasses,
                            WaterMath.glassMl,
                          ),
                          style: AppTextStyles.caption(context),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            _WaterStepButton(
                              icon: Icons.remove_rounded,
                              label: context.strings.removeGlass,
                              onTap: () =>
                                  unawaited(cubit.addWater(-WaterMath.glassMl)),
                            ),
                            SizedBox(width: AppSpacing.xl.w),
                            _WaterStepButton(
                              icon: Icons.add_rounded,
                              label: context.strings.addGlass,
                              filled: true,
                              onTap: () =>
                                  unawaited(cubit.addWater(WaterMath.glassMl)),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xl.h),
                        ResultSectionTitle(title: context.strings.last7Days),
                        SizedBox(height: AppSpacing.md.h),
                        _WaterWeekStrip(daysMl: week, goalMl: goalMl),
                        SizedBox(height: AppSpacing.md.h),
                        _WaterStreakCard(
                          current: WaterStreak.current(
                            state.waterByDay,
                            goalMl,
                            today,
                          ),
                          best: WaterStreak.best(state.waterByDay, goalMl),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _WaterRing extends StatelessWidget {
  const _WaterRing({
    required this.progress,
    required this.todayMl,
    required this.goalMl,
    required this.percent,
  });

  final double progress;
  final int todayMl;
  final int goalMl;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.strings.waterRingSemantics(todayMl, goalMl, percent),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? child) {
            return SizedBox(
              width: 220.r,
              height: 220.r,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  CustomPaint(
                    size: Size(220.r, 220.r),
                    painter: _WaterRingPainter(progress: value),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.water_drop_rounded,
                          color: ColorManager.cyanColor,
                          size: 30.r,
                        ),
                        SizedBox(height: AppSpacing.xs.h),
                        Text(
                          context.strings.mlValue(todayMl),
                          style: AppTextStyles.headline(context),
                        ),
                        Text(
                          context.strings.ofGoalMl(goalMl, percent),
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WaterRingPainter extends CustomPainter {
  const _WaterRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 10;
    final Paint track = Paint()
      ..color = ColorManager.cardBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final Paint arc = Paint()
      ..color = ColorManager.cyanColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        arc,
      );
    }
  }

  @override
  bool shouldRepaint(_WaterRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _WaterStepButton extends StatelessWidget {
  const _WaterStepButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        borderRadius: BorderRadius.circular(AppRadius.pill.r),
        child: Container(
          width: 60.r,
          height: 60.r,
          decoration: BoxDecoration(
            color: filled ? ColorManager.cyanColor : ColorManager.cardColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: filled
                  ? ColorManager.cyanColor
                  : ColorManager.cardBorderColor,
            ),
          ),
          child: Icon(
            icon,
            color: filled ? ColorManager.blackColor : ColorManager.whiteColor,
            size: 28.r,
          ),
        ),
      ),
    );
  }
}

class _WaterWeekStrip extends StatelessWidget {
  const _WaterWeekStrip({required this.daysMl, required this.goalMl});

  final List<int> daysMl;
  final int goalMl;

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(daysMl.length, (int index) {
          final DateTime day = today.subtract(
            Duration(days: daysMl.length - 1 - index),
          );
          final double ratio = goalMl == 0
              ? 0
              : (daysMl[index] / goalMl).clamp(0.0, 1.0).toDouble();
          final bool isToday = index == daysMl.length - 1;
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  height: 72.h,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 18.w,
                      height: (8 + 64 * ratio).h,
                      decoration: BoxDecoration(
                        color: isToday
                            ? ColorManager.cyanColor
                            : ColorManager.cyanColor.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppRadius.sm.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.sm.h),
                Text(
                  context.strings.dayLetters[day.weekday - 1],
                  style: AppTextStyles.caption(
                    context,
                    color: isToday
                        ? ColorManager.cyanColor
                        : ColorManager.mutedColor,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Goal streaks under the week strip: current run of days hitting
/// the water goal (today unfinished does not break it) and the best
/// run in the stored history. See [WaterStreak].
class _WaterStreakCard extends StatelessWidget {
  const _WaterStreakCard({required this.current, required this.best});

  final int current;
  final int best;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.local_fire_department_rounded,
            color: current > 0
                ? ColorManager.orangeColor
                : ColorManager.mutedColor,
            size: 34.r,
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  current == 0
                      ? context.strings.noStreakYet
                      : context.strings.streakTitle(current),
                  style: AppTextStyles.title(context),
                ),
                Text(
                  current == 0
                      ? context.strings.streakHintEmpty
                      : context.strings.streakHint(current),
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Column(
            children: <Widget>[
              Text(
                '$best',
                style: AppTextStyles.title(
                  context,
                  color: ColorManager.orangeColor,
                ),
              ),
              Text(
                context.strings.bestStreak,
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
