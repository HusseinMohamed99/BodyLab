part of './../core/helpers/export_manager/export_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Future<bool> _shouldShowOnboardingFuture;

  @override
  void initState() {
    super.initState();
    _shouldShowOnboardingFuture = OnboardingPreferences.shouldShowOnboarding();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    final CurvedAnimation enterCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(enterCurve);
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(enterCurve);

    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed && mounted) {
        unawaited(_navigateNext());
      }
    });

    _controller.forward();
  }

  Future<void> _navigateNext() async {
    final bool showOnboarding = await _shouldShowOnboardingFuture;
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) =>
            showOnboarding ? const OnboardingScreen() : const BodyScreen(),
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.backgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: const CustomPaint(
              size: Size(120, 120),
              painter: _NeonLabMarkPainter(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeonLabMarkPainter extends CustomPainter {
  const _NeonLabMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double scale = size.shortestSide * 0.46;
    final double radius = 0.72 * scale;
    final double strokeWidth = 0.23 * scale;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    const double startAngle = 140 * pi / 180;
    const double trackSweep = 260 * pi / 180;
    const double activeSweep = 195 * pi / 180;
    const double needleAngle = 335 * pi / 180;

    final Paint trackPaint = Paint()
      ..color = ColorManager.cardBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final Paint activePaint = Paint()
      ..color = ColorManager.limeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, startAngle, trackSweep, false, trackPaint);
    canvas.drawArc(arcRect, startAngle, activeSweep, false, activePaint);

    final Paint needlePaint = Paint()
      ..color = ColorManager.limeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.124 * scale
      ..strokeCap = StrokeCap.round;

    final Offset needleTip = Offset(
      center.dx + 0.46 * scale * cos(needleAngle),
      center.dy + 0.46 * scale * sin(needleAngle),
    );
    canvas.drawLine(center, needleTip, needlePaint);

    final Paint hubPaint = Paint()..color = ColorManager.limeColor;
    canvas.drawCircle(center, 0.155 * scale, hubPaint);

    final Paint pinPaint = Paint()..color = ColorManager.backgroundColor;
    canvas.drawCircle(center, 0.055 * scale, pinPaint);
  }

  @override
  bool shouldRepaint(covariant _NeonLabMarkPainter oldDelegate) => false;
}
