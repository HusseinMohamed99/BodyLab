part of './../../core/helpers/export_manager/export_manager.dart';

/// Donut chart of the daily macro split (30% protein / 40% carbs /
/// 30% fat of TDEE) with gram labels in the legend.
class MacrosDonut extends StatelessWidget {
  const MacrosDonut({super.key, required this.result});

  final BodyResult result;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.strings.macrosSemantics(
        result.proteinGrams,
        result.carbsGrams,
        result.fatGrams,
        result.tdee,
      ),
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          decoration: BoxDecoration(
            color: ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            border: Border.all(color: ColorManager.cardBorderColor),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 132.r,
                height: 132.r,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    CustomPaint(
                      size: Size(132.r, 132.r),
                      painter: const _MacrosDonutPainter(),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '${result.tdee}',
                            style: AppTextStyles.title(context),
                          ),
                          Text(
                            context.strings.kcalPerDay,
                            style: AppTextStyles.caption(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xl.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _MacroLegendRow(
                      label: context.strings.protein,
                      grams: result.proteinGrams,
                      percent: 30,
                      color: ColorManager.pinkColor,
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    _MacroLegendRow(
                      label: context.strings.carbs,
                      grams: result.carbsGrams,
                      percent: 40,
                      color: ColorManager.cyanColor,
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    _MacroLegendRow(
                      label: context.strings.fat,
                      grams: result.fatGrams,
                      percent: 30,
                      color: ColorManager.orangeColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroLegendRow extends StatelessWidget {
  const _MacroLegendRow({
    required this.label,
    required this.grams,
    required this.percent,
    required this.color,
  });

  final String label;
  final int grams;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 12.r,
          height: 12.r,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(width: AppSpacing.sm.w),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body(context, fontWeight: FontWeight.w600),
          ),
        ),
        Text('$grams g', style: AppTextStyles.title(context)),
        SizedBox(width: AppSpacing.sm.w),
        Text('$percent%', style: AppTextStyles.caption(context)),
      ],
    );
  }
}

class _MacrosDonutPainter extends CustomPainter {
  const _MacrosDonutPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 9;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    // Protein 30% / carbs 40% / fat 30%, small gaps between segments.
    const List<(double, Color)> segments = <(double, Color)>[
      (0.30, ColorManager.pinkColor),
      (0.40, ColorManager.cyanColor),
      (0.30, ColorManager.orangeColor),
    ];
    const double gap = 0.035;
    double start = -pi / 2;
    for (final (double fraction, Color color) in segments) {
      final Paint paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16;
      canvas.drawArc(
        rect,
        start + gap / 2,
        2 * pi * fraction - gap,
        false,
        paint,
      );
      start += 2 * pi * fraction;
    }
  }

  @override
  bool shouldRepaint(_MacrosDonutPainter oldDelegate) => false;
}
