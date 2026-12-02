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
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: buildTextStyle(
              fontSize: 14,
              context: context,
              color: ColorManager.mutedColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: buildTextStyle(
                  fontSize: 40,
                  context: context,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                unit,
                style: buildTextStyle(
                  fontSize: 13,
                  context: context,
                  color: ColorManager.mutedColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _RoundButton(icon: Icons.remove, onTap: onDecrement),
              _RoundButton(icon: Icons.add, onTap: onIncrement),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30.r),
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: const BoxDecoration(
          color: ColorManager.limeColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: ColorManager.blackColor, size: 22.sp),
      ),
    );
  }
}
