part of './../../core/helpers/export_manager/export_manager.dart';

class CustomHeightWidget extends StatelessWidget {
  const CustomHeightWidget({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    final double height = cubit.state.height;
    final AppUnits units = cubit.state.units;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.xl.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.strings.height,
                style: AppTextStyles.overline(context),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md.w,
                  vertical: AppSpacing.xs.h,
                ),
                decoration: BoxDecoration(
                  color: ColorManager.cyanColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.lg.r),
                ),
                child: Text(
                  units.isImperial ? 'ft/in' : 'cm',
                  style: AppTextStyles.caption(
                    context,
                    color: ColorManager.cyanColor,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                AppUnitsFormatter.heightValue(height, units),
                style: AppTextStyles.displayLarge(context),
              ),
              SizedBox(width: AppSpacing.xs.w),
              Text(
                units.isImperial ? '' : 'cm',
                style: AppTextStyles.body(
                  context,
                  color: ColorManager.mutedColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Semantics(
            label: units.isImperial
                ? context.strings.heightSemantics(
                    AppUnitsFormatter.heightValue(height, units),
                  )
                : context.strings.heightCmSemantics(height.round()),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: ColorManager.limeColor,
                inactiveTrackColor: ColorManager.cardBorderColor,
                thumbColor: ColorManager.limeColor,
                overlayColor: ColorManager.limeColor.withValues(alpha: 0.2),
                trackHeight: 6.h,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 14.r),
              ),
              child: Slider(
                value: height,
                min: 120,
                max: 220,
                divisions: 100,
                onChanged: cubit.setHeight,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppUnitsFormatter.heightValue(120, units),
                style: AppTextStyles.caption(context),
              ),
              Text(
                AppUnitsFormatter.heightValue(220, units),
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
