part of './../../core/helpers/export_manager/export_manager.dart';

/// Horizontal BMI scale with the four WHO category zones and a marker
/// at the user's BMI. The scale spans BMI 14 to 40; values outside
/// that range pin to the ends.
class BmiScaleBar extends StatelessWidget {
  const BmiScaleBar({super.key, required this.bmi});

  final double bmi;

  static const double _minBmi = 14;
  static const double _maxBmi = 40;

  double _fraction(double value) =>
      ((value - _minBmi) / (_maxBmi - _minBmi)).clamp(0.0, 1.0).toDouble();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.strings.bmiScaleSemantics(bmi.toStringAsFixed(1)),
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSpacing.lg.w),
          decoration: BoxDecoration(
            color: ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            border: Border.all(color: ColorManager.cardBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.strings.whereYouSit,
                style: AppTextStyles.overline(context),
              ),
              SizedBox(height: AppSpacing.md.h),
              // Numeric axis: keep the zones in BMI order even in RTL.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: <Widget>[
                    LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final double width = constraints.maxWidth;
                            final double markerX = _fraction(bmi) * width;
                            return SizedBox(
                              height: 44.h,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: <Widget>[
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: 16.h,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill.r,
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          _zone(45, ColorManager.cyanColor),
                                          _zone(65, ColorManager.greenColor),
                                          _zone(50, ColorManager.orangeColor),
                                          _zone(100, ColorManager.redColor),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: (markerX - 11.r)
                                        .clamp(0.0, width - 22.r)
                                        .toDouble(),
                                    top: 0,
                                    child: Column(
                                      children: <Widget>[
                                        Container(
                                          width: 22.r,
                                          height: 22.r,
                                          decoration: BoxDecoration(
                                            color: ColorManager.whiteColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color:
                                                  ColorManager.backgroundColor,
                                              width: 3,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 3.w,
                                          height: 14.h,
                                          child: const ColoredBox(
                                            color: ColorManager.whiteColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          context.strings.scaleUnder,
                          style: AppTextStyles.caption(context),
                        ),
                        Text(
                          context.strings.scaleNormal,
                          style: AppTextStyles.caption(context),
                        ),
                        Text(
                          context.strings.scaleOver,
                          style: AppTextStyles.caption(context),
                        ),
                        Text(
                          context.strings.scaleObese,
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One category zone; [flex] is the zone width in BMI x10 units
  /// (under 4.5, normal 6.5, over 5, obese 10 on the 14-40 scale).
  Widget _zone(int flex, Color color) => Expanded(
    flex: flex,
    child: SizedBox(
      height: 12.h,
      child: ColoredBox(color: color.withValues(alpha: 0.75)),
    ),
  );
}
