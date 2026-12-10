part of './../../core/helpers/export_manager/export_manager.dart';

class WaistCard extends StatelessWidget {
  const WaistCard({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    final double waist = cubit.state.waist;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.strings.waistOptional,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.overline(context),
                ),
              ),
              Text(
                waist == 0
                    ? context.strings.notSet
                    : AppUnitsFormatter.waistValue(waist, units),
                style: AppTextStyles.title(
                  context,
                  color: waist == 0
                      ? ColorManager.mutedColor
                      : ColorManager.limeColor,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.h),
          Semantics(
            label: waist == 0
                ? context.strings.waistNotSetSemantics
                : context.strings.waistSemantics(
                    AppUnitsFormatter.waistValue(waist, units),
                  ),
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
                value: waist,
                max: 150,
                divisions: 150,
                onChanged: cubit.setWaist,
              ),
            ),
          ),
          Text(
            context.strings.waistHint,
            style: AppTextStyles.caption(context),
          ),
        ],
      ),
    );
  }
}
