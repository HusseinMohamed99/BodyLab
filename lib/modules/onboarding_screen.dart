part of './../core/helpers/export_manager/export_manager.dart';

class OnboardingPreferences {
  static const String seenKey = 'bodylab_onboarding_seen_v1';
  static const String _inputsKey = 'bodylab_inputs_v1';
  static const String _historyKey = 'bodylab_history_v1';

  /// Returns true only on a true first run (flag not set and no existing
  /// saved inputs or history).
  static Future<bool> shouldShowOnboarding() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(seenKey) ?? false) {
        return false;
      }
      if (prefs.containsKey(_inputsKey) || prefs.containsKey(_historyKey)) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Marks onboarding as seen so subsequent cold starts go straight to home.
  static Future<void> markSeen() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(seenKey, true);
    } catch (_) {
      // Best-effort persistence — never block navigation to the app.
    }
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingPageData> _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      overline: 'ONE-TAP REPORT',
      title: 'Know your body',
      description:
          'Get your BMI, daily calories, ideal weight range, and body fat '
          'estimate in one tap.',
      icon: Icons.speed_rounded,
      accentColor: ColorManager.limeColor,
    ),
    _OnboardingPageData(
      overline: 'OFFLINE-FIRST',
      title: 'Your numbers, your device',
      description:
          'Everything is calculated and stored only on this device. No '
          'account needed and no data uploaded.',
      icon: Icons.shield_outlined,
      accentColor: ColorManager.cyanColor,
    ),
    _OnboardingPageData(
      overline: 'PROGRESS TRACKING',
      title: 'Set a goal',
      description:
          'Set a target weight and track how your BMI and check-ins move '
          'over time.',
      icon: Icons.flag_outlined,
      accentColor: ColorManager.pinkColor,
    ),
    _OnboardingPageData(
      overline: 'HOW IT WORKS',
      title: 'How it works',
      description:
          'Enter your gender, height, age, weight, and activity level — tap '
          'once to get your full report.',
      icon: Icons.tune_rounded,
      accentColor: ColorManager.limeColor,
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isCompleting = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting) {
      return;
    }
    _isCompleting = true;
    await OnboardingPreferences.markSeen();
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
            const HomeShell(),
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

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      unawaited(
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        ),
      );
    } else {
      unawaited(_completeOnboarding());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: ColorManager.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl.w,
            vertical: AppSpacing.lg.h,
          ),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'BodyLab',
                    style: AppTextStyles.title(
                      context,
                      color: ColorManager.limeColor,
                    ),
                  ),
                  if (!isLastPage)
                    Semantics(
                      button: true,
                      label: 'Skip onboarding',
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: _completeOnboarding,
                        child: Text(
                          'Skip',
                          style: AppTextStyles.body(
                            context,
                            color: ColorManager.mutedColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (int index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (BuildContext context, int index) {
                    return _OnboardingPage(data: _pages[index]);
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(_pages.length, (int index) {
                  final bool isActive = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
                    height: 8.h,
                    width: isActive ? 24.w : 8.w,
                    decoration: BoxDecoration(
                      color: isActive
                          ? ColorManager.limeColor
                          : ColorManager.cardBorderColor,
                      borderRadius: BorderRadius.circular(AppRadius.pill.r),
                    ),
                  );
                }),
              ),
              SizedBox(height: AppSpacing.xxl.h),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: Semantics(
                    button: true,
                    label: isLastPage ? 'Get started' : 'Next page',
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: ColorManager.limeColor,
                        foregroundColor: ColorManager.blackColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: isLastPage ? _completeOnboarding : _nextPage,
                      child: Text(
                        isLastPage ? 'Get started' : 'Next',
                        style: AppTextStyles.title(
                          context,
                          color: ColorManager.blackColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.overline,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String overline;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 96.r,
                  height: 96.r,
                  decoration: BoxDecoration(
                    color: ColorManager.cardColor,
                    borderRadius: BorderRadius.circular(AppRadius.xl.r),
                    border: Border.all(
                      color: data.accentColor.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: data.accentColor.withValues(alpha: 0.14),
                        blurRadius: 28,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    size: 44.r,
                    color: data.accentColor,
                  ),
                ),
                SizedBox(height: AppSpacing.xxl.h),
                Text(
                  data.overline,
                  style: AppTextStyles.overline(
                    context,
                    color: data.accentColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.md.h),
                Text(
                  data.title,
                  style: AppTextStyles.headline(context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSpacing.lg.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                  child: Text(
                    data.description,
                    style: AppTextStyles.body(
                      context,
                      color: ColorManager.mutedColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
