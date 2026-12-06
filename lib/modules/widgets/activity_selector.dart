part of './../../core/helpers/export_manager/export_manager.dart';

class ActivitySelector extends StatelessWidget {
  const ActivitySelector({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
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
          Text(
            'ACTIVITY LEVEL',
            style: AppTextStyles.overline(context),
          ),
          SizedBox(height: AppSpacing.md.h),
          Wrap(
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.sm.h,
            children: ActivityLevel.values.map((level) {
              final bool selected = cubit.state.activity == level;
              return Semantics(
                button: true,
                selected: selected,
                label: '${level.label}: ${level.description}',
                child: ChoiceChip(
                  label: Text(level.label),
                  selected: selected,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) {
                    unawaited(HapticFeedback.selectionClick());
                    cubit.setActivity(level);
                  },
                  selectedColor: ColorManager.limeColor,
                  backgroundColor: ColorManager.surfaceSubtleColor,
                  labelStyle: AppTextStyles.body(
                    context,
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
                    borderRadius: BorderRadius.circular(AppRadius.lg.r),
                  ),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            cubit.state.activity.description,
            style: AppTextStyles.caption(context),
          ),
        ],
      ),
    );
  }
}
