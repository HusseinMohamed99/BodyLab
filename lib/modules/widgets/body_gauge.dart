part of './../../core/helpers/export_manager/export_manager.dart';

class BodyGauge extends StatelessWidget {
  const BodyGauge({
    super.key,
    required this.bmi,
    required this.categoryColor,
  });

  final double bmi;
  final Color categoryColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230.h,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 10, end: bmi.clamp(10, 40).toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return CustomPaint(
                size: Size(double.infinity, 230.h),
                painter: _GaugePainter(
                  value: value,
                  categoryColor: categoryColor,
                ),
              );
            },
          ),
          Align(
            alignment: const Alignment(0, 0.24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  bmi.toStringAsFixed(1),
                  style: buildTextStyle(
                    fontSize: 52,
                    context: context,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'BMI',
                  style: buildTextStyle(
                    fontSize: 14,
                    context: context,
                    color: ColorManager.mutedColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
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
    final Offset center = Offset(size.width / 2, size.height * 0.62);
    final double radius = size.width * 0.35;
    const double startAngle = 150 * pi / 180;
    const double sweepAngle = 240 * pi / 180;

    final Paint trackPaint = Paint()
      ..color = ColorManager.cardBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    final List<(double, double, Color)> ranges = <(double, double, Color)>[
      (10, 18.5, ColorManager.cyanColor),
      (18.5, 25, ColorManager.greenColor),
      (25, 30, ColorManager.orangeColor),
      (30, 40, ColorManager.redColor),
    ];
    for (final (double, double, Color) range in ranges) {
      final double from = range.$1;
      final double to = range.$2;
      final Paint rangePaint = Paint()
        ..color = range.$3
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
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
    final Paint needlePaint = Paint()
      ..color = categoryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);
    canvas.drawCircle(center, 9, Paint()..color = categoryColor);
    canvas.drawCircle(center, 4, Paint()..color = ColorManager.blackColor);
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
      return ColorManager.greenColor;
    }
    if (score >= 60) {
      return ColorManager.limeColor;
    }
    if (score >= 40) {
      return ColorManager.orangeColor;
    }
    return ColorManager.redColor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110.w,
            height: 110.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: score / 100),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, progress, _) {
                    return CustomPaint(
                      size: Size(110.w, 110.w),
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
                    fontSize: 34,
                    context: context,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health score',
                  style: buildTextStyle(
                    fontSize: 20,
                    context: context,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'An indicative score from your BMI — '
                  '100 means right in the healthy zone.',
                  style: buildTextStyle(
                    fontSize: 13,
                    context: context,
                    color: ColorManager.mutedColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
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
