part of './../../core/helpers/export_manager/export_manager.dart';

class ActivitySelector extends StatelessWidget {
  const ActivitySelector({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACTIVITY LEVEL',
            style: buildTextStyle(
              fontSize: 14,
              context: context,
              color: ColorManager.mutedColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: ActivityLevel.values.map((level) {
              final bool selected = cubit.state.activity == level;
              return ChoiceChip(
                label: Text(level.label),
                selected: selected,
                onSelected: (_) => cubit.setActivity(level),
                selectedColor: ColorManager.limeColor,
                backgroundColor: ColorManager.backgroundColor,
                labelStyle: buildTextStyle(
                  fontSize: 13,
                  context: context,
                  color: selected
                      ? ColorManager.blackColor
                      : ColorManager.whiteColor,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide(
                  color: selected
                      ? ColorManager.limeColor
                      : ColorManager.cardBorderColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                showCheckmark: false,
              );
            }).toList(),
          ),
          SizedBox(height: 8.h),
          Text(
            cubit.state.activity.description,
            style: buildTextStyle(
              fontSize: 13,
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
