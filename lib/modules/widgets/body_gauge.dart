part of './../../core/helpers/export_manager/export_manager.dart';

class BodyGauge extends StatelessWidget {
  const BodyGauge({super.key, required this.bmi, required this.categoryColor});

  final double bmi;
  final Color categoryColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.strings.bmiGaugeSemantics(bmi.toStringAsFixed(1)),
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg.w,
            vertical: AppSpacing.md.h,
          ),
          decoration: BoxDecoration(
            color: ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.xl.r),
            border: Border.all(color: ColorManager.cardBorderColor),
          ),
          child: SizedBox(
            height: 248.h,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 10,
                    end: bmi.clamp(10, 40).toDouble(),
                  ),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double value, Widget? _) {
                    return CustomPaint(
                      size: Size(double.infinity, 248.h),
                      painter: _GaugePainter(
                        value: value,
                        categoryColor: categoryColor,
                      ),
                    );
                  },
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        bmi.toStringAsFixed(1),
                        style: AppTextStyles.displayLarge(context),
                      ),
                      SizedBox(height: AppSpacing.xs.h),
                      Text(
                        'BMI',
                        style: AppTextStyles.overline(
                          context,
                        ).copyWith(letterSpacing: 4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.value, required this.categoryColor});

  final double value;
  final Color categoryColor;

  double _angleFor(double bmiValue) {
    const double start = 150 * pi / 180;
    const double sweep = 240 * pi / 180;
    return start + (bmiValue - 10) / 30 * sweep;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height * 0.48);
    final double radius = min(size.width * 0.35, size.height * 0.43);
    const double startAngle = 150 * pi / 180;
    const double sweepAngle = 240 * pi / 180;

    final Paint trackPaint = Paint()
      ..color = ColorManager.surfaceSubtleColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    final List<(double, double, Color)> ranges = <(double, double, Color)>[
      (10, 18.5, ColorManager.infoColor),
      (18.5, 25, ColorManager.successColor),
      (25, 30, ColorManager.warningColor),
      (30, 40, ColorManager.errorColor),
    ];
    for (final (double, double, Color) range in ranges) {
      final double from = range.$1;
      final double to = range.$2;
      final Paint rangePaint = Paint()
        ..color = range.$3.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _angleFor(from),
        _angleFor(to) - _angleFor(from),
        false,
        rangePaint,
      );
    }

    final double needleAngle = _angleFor(value.clamp(10, 40).toDouble());
    final Offset needleEnd = Offset(
      center.dx + radius * 0.72 * cos(needleAngle),
      center.dy + radius * 0.72 * sin(needleAngle),
    );
    final Paint glowPaint = Paint()
      ..color = categoryColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, glowPaint);

    final Paint needlePaint = Paint()
      ..color = categoryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);
    canvas.drawCircle(center, 9, Paint()..color = categoryColor);
    canvas.drawCircle(center, 4, Paint()..color = ColorManager.backgroundColor);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.value != value || old.categoryColor != categoryColor;
}

class HealthScoreRing extends StatelessWidget {
  const HealthScoreRing({super.key, required this.score});

  final int score;

  Color get _color {
    if (score >= 80) {
      return ColorManager.successColor;
    }
    if (score >= 60) {
      return ColorManager.limeColor;
    }
    if (score >= 40) {
      return ColorManager.warningColor;
    }
    return ColorManager.errorColor;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.strings.healthScoreSemantics(score),
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSpacing.xl.w),
          decoration: BoxDecoration(
            color: ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.xl.r),
            border: Border.all(color: ColorManager.cardBorderColor),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 104.r,
                height: 104.r,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: score / 100),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double progress, Widget? _) {
                            return CustomPaint(
                              size: Size(104.r, 104.r),
                              painter: _RingPainter(
                                progress: progress,
                                color: _color,
                              ),
                            );
                          },
                    ),
                    Text(
                      '$score',
                      style: buildTextStyle(
                        fontSize: 32,
                        context: context,
                        fontWeight: FontWeight.w700,
                        fontFamily: displayFontFamily,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.lg.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.strings.healthScoreOverline,
                      style: AppTextStyles.overline(context),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      context.strings.healthScore,
                      style: AppTextStyles.title(context),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      context.strings.healthScoreDescription,
                      style: AppTextStyles.caption(context),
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

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 8;
    final Paint trackPaint = Paint()
      ..color = ColorManager.cardBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);
    final Paint progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}
