part of './../../core/helpers/export_manager/export_manager.dart';

class ResultSectionTitle extends StatelessWidget {
  const ResultSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: ColorManager.limeColor,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: buildTextStyle(
            fontSize: 18,
            context: context,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: ColorManager.cardColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: ColorManager.cardBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26.sp),
            SizedBox(height: 10.h),
            Text(
              label,
              style: buildTextStyle(
                fontSize: 13,
                context: context,
                color: ColorManager.mutedColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              value,
              style: buildTextStyle(
                fontSize: 20,
                context: context,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              unit,
              style: buildTextStyle(
                fontSize: 12,
                context: context,
                color: ColorManager.mutedColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
