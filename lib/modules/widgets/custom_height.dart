part of './../../core/helpers/export_manager/export_manager.dart';

class CustomHeightWidget extends StatelessWidget {
  const CustomHeightWidget({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    final double height = cubit.state.height;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'HEIGHT',
                style: buildTextStyle(
                  fontSize: 14,
                  context: context,
                  color: ColorManager.mutedColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: ColorManager.cyanColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'cm',
                  style: buildTextStyle(
                    fontSize: 12,
                    context: context,
                    color: ColorManager.cyanColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                height.round().toString(),
                style: buildTextStyle(
                  fontSize: 52,
                  context: context,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'cm',
                style: buildTextStyle(
                  fontSize: 16,
                  context: context,
                  color: ColorManager.mutedColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SliderTheme(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '120',
                style: buildTextStyle(
                  fontSize: 12,
                  context: context,
                  color: ColorManager.mutedColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '220',
                style: buildTextStyle(
                  fontSize: 12,
                  context: context,
                  color: ColorManager.mutedColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
