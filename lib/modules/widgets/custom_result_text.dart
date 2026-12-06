part of './../../core/helpers/export_manager/export_manager.dart';

class ResultSectionTitle extends StatelessWidget {
  const ResultSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 4.w,
          height: 18.h,
          decoration: BoxDecoration(
            color: ColorManager.limeColor,
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
        ),
        SizedBox(width: AppSpacing.sm.w),
        Text(
          title,
          style: AppTextStyles.title(context),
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
        padding: EdgeInsets.all(AppSpacing.lg.w),
        decoration: BoxDecoration(
          color: ColorManager.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          border: Border.all(color: ColorManager.cardBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.sm.r),
              ),
              child: Icon(icon, color: color, size: 20.r),
            ),
            SizedBox(height: AppSpacing.md.h),
            Text(
              label,
              style: AppTextStyles.caption(context),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              value,
              style: AppTextStyles.title(context),
            ),
            Text(
              unit,
              style: AppTextStyles.caption(context),
            ),
          ],
        ),
      ),
    );
  }
}
