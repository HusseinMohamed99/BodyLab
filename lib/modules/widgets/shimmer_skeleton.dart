part of './../../core/helpers/export_manager/export_manager.dart';

/// Shimmer skeleton placeholders shown while real data is loading.
///
/// Shapes mirror the real layouts (cards, rows, tiles) so the swap to
/// content does not jump. Colors stay inside the Neon Lab palette: card
/// base with a border/muted highlight sweep.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadius.lg,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorManager.cardColor,
      highlightColor: ColorManager.cardBorderColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: ColorManager.cardColor,
          borderRadius: BorderRadius.circular(radius.r),
          border: Border.all(color: ColorManager.cardBorderColor),
        ),
      ),
    );
  }
}

/// Skeleton for the Check tab while saved inputs load.
class CheckSkeleton extends StatelessWidget {
  const CheckSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.sm.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SkeletonBox(width: 220.w, height: 34.h, radius: AppRadius.sm),
          SizedBox(height: AppSpacing.sm.h),
          SkeletonBox(width: 280.w, height: 18.h, radius: AppRadius.sm),
          SizedBox(height: AppSpacing.xl.h),
          SkeletonBox(height: 120.h, radius: AppRadius.xl),
          SizedBox(height: AppSpacing.md.h),
          SkeletonBox(height: 180.h, radius: AppRadius.xl),
          SizedBox(height: AppSpacing.md.h),
          Row(
            children: <Widget>[
              Expanded(child: SkeletonBox(height: 150.h)),
              SizedBox(width: AppSpacing.md.w),
              Expanded(child: SkeletonBox(height: 150.h)),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          SkeletonBox(height: 130.h, radius: AppRadius.xl),
          SizedBox(height: AppSpacing.xl.h),
          SkeletonBox(height: 56.h, radius: AppRadius.lg),
        ],
      ),
    );
  }
}

/// Skeleton for the History tab while saved checks load.
class HistorySkeleton extends StatelessWidget {
  const HistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      itemCount: 5,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return SkeletonBox(height: 190.h, radius: AppRadius.xl);
        }
        return SkeletonBox(height: 92.h, radius: AppRadius.lg);
      },
    );
  }
}

/// Skeleton reveal for the result screen while a check is calculating.
class ResultSkeleton extends StatelessWidget {
  const ResultSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.sm.h,
      ),
      child: Column(
        children: <Widget>[
          Shimmer.fromColors(
            baseColor: ColorManager.cardColor,
            highlightColor: ColorManager.cardBorderColor,
            child: Container(
              width: 220.r,
              height: 220.r,
              decoration: const BoxDecoration(
                color: ColorManager.cardColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          SkeletonBox(height: 110.h, radius: AppRadius.xl),
          SizedBox(height: AppSpacing.xl.h),
          Row(
            children: <Widget>[
              Expanded(child: SkeletonBox(height: 130.h)),
              SizedBox(width: AppSpacing.md.w),
              Expanded(child: SkeletonBox(height: 130.h)),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          Row(
            children: <Widget>[
              Expanded(child: SkeletonBox(height: 130.h)),
              SizedBox(width: AppSpacing.md.w),
              Expanded(child: SkeletonBox(height: 130.h)),
            ],
          ),
          SizedBox(height: AppSpacing.xl.h),
          SkeletonBox(height: 96.h, radius: AppRadius.lg),
        ],
      ),
    );
  }
}
