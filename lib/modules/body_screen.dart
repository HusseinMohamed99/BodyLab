part of './../core/helpers/export_manager/export_manager.dart';

class BodyScreen extends StatefulWidget {
  const BodyScreen({super.key});

  @override
  State<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends State<BodyScreen> {
  bool _isCalculating = false;

  Future<void> _onCalculate(BodyCubit cubit) async {
    if (_isCalculating) {
      return;
    }
    setState(() {
      _isCalculating = true;
    });
    try {
      // Push first so the result screen can show its shimmer skeleton
      // reveal while the calculation and save complete.
      final Future<void> route = Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider<BodyCubit>.value(
            value: cubit,
            child: const BodyResultScreen(),
          ),
        ),
      );
      await cubit.calculate();
      await route;
    } finally {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BodyCubit, BodyState>(
      builder: (BuildContext context, BodyState state) {
        final BodyCubit cubit = BodyCubit.get(context);
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              'BodyLab',
              style: AppTextStyles.title(
                context,
                color: ColorManager.limeColor,
              ).copyWith(letterSpacing: 3),
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(
                  Icons.settings_rounded,
                  color: ColorManager.whiteColor,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider<BodyCubit>.value(
                        value: cubit,
                        child: const SettingsScreen(),
                      ),
                    ),
                  );
                },
              ),
              _UnitsToggle(
                units: state.units,
                onChanged: (AppUnits units) =>
                    unawaited(cubit.setUnits(units)),
              ),
              SizedBox(width: AppSpacing.md.w),
            ],
          ),
          body: !state.isReady
              ? const CheckSkeleton()
              : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg.w,
                vertical: AppSpacing.sm.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Know your body.',
                    style: AppTextStyles.headline(context),
                  ),
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    'BMI, calories, ideal weight and more — in one tap.',
                    style: AppTextStyles.body(
                      context,
                      color: ColorManager.mutedColor,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl.h),
                  Text(
                    'PROFILE',
                    style: AppTextStyles.overline(context),
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  CustomGenderWidget(cubit: cubit),
                  SizedBox(height: AppSpacing.xl.h),
                  Text(
                    'BODY METRICS',
                    style: AppTextStyles.overline(context),
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  CustomHeightWidget(cubit: cubit),
                  SizedBox(height: AppSpacing.md.h),
                  CustomAgeAndWeightWidget(cubit: cubit),
                  SizedBox(height: AppSpacing.md.h),
                  WaistCard(cubit: cubit),
                  SizedBox(height: AppSpacing.xl.h),
                  Text(
                    'ACTIVITY & GOALS',
                    style: AppTextStyles.overline(context),
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  ActivitySelector(cubit: cubit),
                  SizedBox(height: AppSpacing.md.h),
                  ChangeAgeAndWeightWidget(
                    title: 'TARGET WEIGHT',
                    value: state.targetWeight == null
                        ? '—'
                        : AppUnitsFormatter.weightValue(
                            state.targetWeight!,
                            state.units,
                          ),
                    unit: AppUnitsFormatter.weightUnit(state.units),
                    onIncrement: cubit.incrementTarget,
                    onDecrement: cubit.decrementTarget,
                  ),
                  if (state.targetWeight != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        button: true,
                        label: 'Clear target weight goal',
                        child: TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: cubit.clearTarget,
                          child: Text(
                            'Clear goal',
                            style: AppTextStyles.caption(
                              context,
                              color: ColorManager.mutedColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: AppSpacing.xl.h),
                  CustomButtonCalculatorWidget(
                    isLoading: _isCalculating,
                    onPressed: () => _onCalculate(cubit),
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                ],
              ),
            ),
        );
      },
    );
  }
}


/// Metric/imperial switch in the Check header. Display-only: state
/// and formulas stay metric, conversion happens when rendering.
class _UnitsToggle extends StatelessWidget {
  const _UnitsToggle({required this.units, required this.onChanged});

  final AppUnits units;
  final ValueChanged<AppUnits> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.pill.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _option(context, AppUnits.metric, 'kg'),
          _option(context, AppUnits.imperial, 'lb'),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, AppUnits option, String label) {
    final bool selected = units == option;
    return Semantics(
      button: true,
      selected: selected,
      label: option == AppUnits.metric
          ? 'Use metric units'
          : 'Use imperial units',
      child: InkWell(
        onTap: () => onChanged(option),
        borderRadius: BorderRadius.circular(AppRadius.pill.r),
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 40),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? ColorManager.limeColor
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill.r),
          ),
          child: Text(
            label,
            style: AppTextStyles.caption(
              context,
              color: selected
                  ? ColorManager.blackColor
                  : ColorManager.mutedColor,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
