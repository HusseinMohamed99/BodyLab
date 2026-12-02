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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorManager.limeColor.withValues(alpha: 0.12)
              : ColorManager.cardColor,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isSelected
                ? ColorManager.limeColor
                : ColorManager.cardBorderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Image.asset(image, width: 84.w, height: 84.h),
            SizedBox(height: 8.h),
            Text(
              title,
              style: buildTextStyle(
                fontSize: 18,
                context: context,
                color: isSelected
                    ? ColorManager.limeColor
                    : ColorManager.whiteColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
