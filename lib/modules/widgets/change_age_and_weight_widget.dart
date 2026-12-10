part of './../../core/helpers/export_manager/export_manager.dart';

class ChangeAgeAndWeightWidget extends StatelessWidget {
  const ChangeAgeAndWeightWidget({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String title;
  final String value;
  final String unit;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        children: [
          Text(title, style: AppTextStyles.overline(context)),
          SizedBox(height: AppSpacing.xs.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: buildTextStyle(
                    fontSize: 40,
                    context: context,
                    fontWeight: FontWeight.w700,
                    fontFamily: displayFontFamily,
                    height: 1.1,
                  ),
                ),
                SizedBox(width: AppSpacing.xs.w),
                Text(unit, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _RoundButton(
                icon: Icons.remove,
                semanticLabel: context.strings.decrease(title),
                onTap: onDecrement,
              ),
              _RoundButton(
                icon: Icons.add,
                semanticLabel: context.strings.increase(title),
                onTap: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        borderRadius: BorderRadius.circular(AppRadius.pill.r),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              width: 44.r,
              height: 44.r,
              decoration: const BoxDecoration(
                color: ColorManager.limeColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: ColorManager.blackColor, size: 22.sp),
            ),
          ),
        ),
      ),
    );
  }
}
