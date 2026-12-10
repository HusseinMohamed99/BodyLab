part of './../../core/helpers/export_manager/export_manager.dart';

class SelectGenderWidget extends StatelessWidget {
  const SelectGenderWidget({
    super.key,
    required this.isSelected,
    required this.image,
    required this.title,
    required this.onTap,
  });

  final bool isSelected;
  final String image;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: context.strings.selectGender(title),
      child: GestureDetector(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.lg.h,
            horizontal: AppSpacing.md.w,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? ColorManager.limeColor.withValues(alpha: 0.12)
                : ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.xl.r),
            border: Border.all(
              color: isSelected
                  ? ColorManager.limeColor
                  : ColorManager.cardBorderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Image.asset(image, width: 76.w, height: 76.h),
              SizedBox(height: AppSpacing.sm.h),
              Text(
                title,
                style: AppTextStyles.title(
                  context,
                  color: isSelected
                      ? ColorManager.limeColor
                      : ColorManager.whiteColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
