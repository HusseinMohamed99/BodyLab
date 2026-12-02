part of './../../core/helpers/export_manager/export_manager.dart';

class WaistCard extends StatelessWidget {
  const WaistCard({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    final double waist = cubit.state.waist;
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
              Expanded(
                child: Text(
                  'WAIST (OPTIONAL)',
                  overflow: TextOverflow.ellipsis,
                  style: buildTextStyle(
                    fontSize: 14,
                    context: context,
                    color: ColorManager.mutedColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
              Text(
                waist == 0 ? 'Not set' : '${waist.round()} cm',
                style: buildTextStyle(
                  fontSize: 16,
                  context: context,
                  color: waist == 0
                      ? ColorManager.mutedColor
                      : ColorManager.limeColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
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
              value: waist,
              max: 150,
              divisions: 150,
              onChanged: cubit.setWaist,
            ),
          ),
          Text(
            'Used for your waist-to-height ratio. Slide to 0 to skip it.',
            style: buildTextStyle(
              fontSize: 12,
              context: context,
              color: ColorManager.mutedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
