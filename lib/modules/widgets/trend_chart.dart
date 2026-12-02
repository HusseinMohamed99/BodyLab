part of './../../core/helpers/export_manager/export_manager.dart';

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.history});

  /// Newest first, as stored in the state.
  final List<BodyResult> history;

  @override
  Widget build(BuildContext context) {
    final List<double> values =
        history.map((e) => e.bmi).toList().reversed.toList();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BMI trend',
            style: buildTextStyle(
              fontSize: 16,
              context: context,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '${values.length} checks · healthy zone 18.5 – 24.9',
            style: buildTextStyle(
              fontSize: 12,
              context: context,
              color: ColorManager.mutedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 140.h,
            width: double.infinity,
            child: CustomPaint(
              painter: _TrendChartPainter(values: values),
            ),
          ),
        ],
      ),
    );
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
      Paint()..color = ColorManager.greenColor.withValues(alpha: 0.12),
    );
    final Paint linePaint = Paint()
      ..color = ColorManager.greenColor.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, bandTop), Offset(size.width, bandTop), linePaint);
    canvas.drawLine(
        Offset(0, bandBottom), Offset(size.width, bandBottom), linePaint);

    if (values.isEmpty) {
      return;
    }
    final double stepX =
        values.length == 1 ? 0 : size.width / (values.length - 1);
    final List<Offset> points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final double x = values.length == 1
          ? size.width / 2
          : i * stepX;
      points.add(Offset(x, _y(values[i], size.height)));
    }
    if (points.length > 1) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final Offset p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = ColorManager.limeColor
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final Offset p in points) {
      canvas.drawCircle(
        p,
        4,
        Paint()..color = ColorManager.limeColor,
      );
    }
    canvas.drawCircle(
      points.last,
      6,
      Paint()
        ..color = ColorManager.limeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) =>
      oldDelegate.values != values;
}
