part of './../../core/helpers/export_manager/export_manager.dart';

class CustomButtonCalculatorWidget extends StatelessWidget {
  const CustomButtonCalculatorWidget({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = isLoading || onPressed == null;
    final Color contentColor = isDisabled
        ? ColorManager.disabledTextColor
        : ColorManager.blackColor;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        height: 60.h,
        decoration: BoxDecoration(
          color: isDisabled ? ColorManager.disabledColor : null,
          gradient: isDisabled
              ? null
              : const LinearGradient(
                  colors: <Color>[
                    ColorManager.limeColor,
                    ColorManager.cyanColor,
                  ],
                ),
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          boxShadow: isDisabled
              ? const <BoxShadow>[]
              : <BoxShadow>[
                  BoxShadow(
                    color: ColorManager.limeColor.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Semantics(
            button: true,
            enabled: !isDisabled,
            label: isLoading
                ? context.strings.calculatingReport
                : context.strings.calculateMyBody,
            child: InkWell(
              onTap: isDisabled ? null : onPressed,
              borderRadius: BorderRadius.circular(AppRadius.lg.r),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (isLoading) ...<Widget>[
                      SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: contentColor,
                        ),
                      ),
                      SizedBox(width: AppSpacing.md.w),
                    ],
                    Text(
                      isLoading
                          ? context.strings.calculatingButton
                          : context.strings.calculateButton,
                      style: AppTextStyles.title(
                        context,
                        color: contentColor,
                      ).copyWith(letterSpacing: 1),
                    ),
                    if (!isLoading) ...<Widget>[
                      SizedBox(width: AppSpacing.sm.w),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        color: contentColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
