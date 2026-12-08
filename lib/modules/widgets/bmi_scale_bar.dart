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
    return Container(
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
            'WHERE YOU SIT',
            style: AppTextStyles.overline(context),
          ),
          SizedBox(height: AppSpacing.md.h),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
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
                            _zone(width, 14, 18.5, ColorManager.cyanColor),
                            _zone(width, 18.5, 25, ColorManager.greenColor),
                            _zone(width, 25, 30, ColorManager.orangeColor),
                            _zone(width, 30, 40, ColorManager.redColor),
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
                                color: ColorManager.backgroundColor,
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
              Text('Under', style: AppTextStyles.caption(context)),
              Text('Normal', style: AppTextStyles.caption(context)),
              Text('Over', style: AppTextStyles.caption(context)),
              Text('Obese', style: AppTextStyles.caption(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _zone(double totalWidth, double from, double to, Color color) =>
      SizedBox(
        width: totalWidth * (_fraction(to) - _fraction(from)),
        height: 12.h,
        child: ColoredBox(color: color.withValues(alpha: 0.75)),
      );
}
