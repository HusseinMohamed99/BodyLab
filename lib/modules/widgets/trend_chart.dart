part of './../../core/helpers/export_manager/export_manager.dart';

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.history});

  /// Newest first, as stored in the state.
  final List<BodyResult> history;

  @override
  Widget build(BuildContext context) {
    final List<BodyResult> chronological = history.reversed.toList();
    final List<double> values = chronological
        .map((BodyResult e) => e.bmi)
        .toList();
    final String startDate = chronological.isEmpty
        ? ''
        : _formatShortDate(chronological.first.date);
    final String endDate = chronological.isEmpty
        ? ''
        : _formatShortDate(chronological.last.date);

    return Semantics(
      container: true,
      label: context.strings.trendSemantics(
        values.length,
        values.isEmpty ? '' : values.first.toStringAsFixed(1),
        values.isEmpty ? '' : values.last.toStringAsFixed(1),
      ),
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSpacing.lg.w),
          decoration: BoxDecoration(
            color: ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.xl.r),
            border: Border.all(color: ColorManager.cardBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.strings.bmiTrend,
                    style: AppTextStyles.title(context),
                  ),
                  Text(
                    context.strings.checksCount(values.length),
                    style: AppTextStyles.caption(
                      context,
                      color: ColorManager.limeColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                context.strings.healthyZone,
                style: AppTextStyles.caption(context),
              ),
              SizedBox(height: AppSpacing.md.h),
              SizedBox(
                height: 140.h,
                width: double.infinity,
                child: CustomPaint(painter: _TrendChartPainter(values: values)),
              ),
              if (chronological.isNotEmpty) ...<Widget>[
                SizedBox(height: AppSpacing.sm.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(startDate, style: AppTextStyles.caption(context)),
                    Text(
                      context.strings.latestDate(endDate),
                      style: AppTextStyles.caption(
                        context,
                        color: ColorManager.limeColor,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatShortDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }
}

class _TrendChartPainter extends CustomPainter {
  const _TrendChartPainter({required this.values});

  final List<double> values;

  static const double _minY = 14;
  static const double _maxY = 36;

  double _y(double bmi, double height) {
    final double clamped = bmi.clamp(_minY, _maxY).toDouble();
    return height - ((clamped - _minY) / (_maxY - _minY)) * height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Healthy band: BMI 18.5 – 24.9.
    final double bandTop = _y(24.9, size.height);
    final double bandBottom = _y(18.5, size.height);
    canvas.drawRect(
      Rect.fromLTRB(0, bandTop, size.width, bandBottom),
      Paint()..color = ColorManager.successColor.withValues(alpha: 0.12),
    );
    final Paint linePaint = Paint()
      ..color = ColorManager.successColor.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, bandTop), Offset(size.width, bandTop), linePaint);
    canvas.drawLine(
      Offset(0, bandBottom),
      Offset(size.width, bandBottom),
      linePaint,
    );

    if (values.isEmpty) {
      return;
    }

    const double padX = 8;
    final double usableWidth = max(0, size.width - padX * 2);
    final double stepX = values.length == 1
        ? 0
        : usableWidth / (values.length - 1);
    final List<Offset> points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final double x = values.length == 1 ? size.width / 2 : padX + i * stepX;
      points.add(Offset(x, _y(values[i], size.height)));
    }

    if (points.length > 1) {
      final Path linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (final Offset p in points.skip(1)) {
        linePath.lineTo(p.dx, p.dy);
      }

      final Path fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              ColorManager.limeColor.withValues(alpha: 0.16),
              ColorManager.limeColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      );

      canvas.drawPath(
        linePath,
        Paint()
          ..color = ColorManager.limeColor
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawCircle(
        points[i],
        3.5,
        Paint()..color = ColorManager.limeColor.withValues(alpha: 0.75),
      );
    }

    // Highlight the latest check with a glowing outer ring + dot.
    final Offset latest = points.last;
    canvas.drawCircle(
      latest,
      9,
      Paint()..color = ColorManager.limeColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(latest, 5, Paint()..color = ColorManager.limeColor);
    canvas.drawCircle(latest, 2, Paint()..color = ColorManager.backgroundColor);
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) =>
      oldDelegate.values != values;
}
