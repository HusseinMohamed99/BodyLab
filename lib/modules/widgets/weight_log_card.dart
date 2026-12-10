part of './../../core/helpers/export_manager/export_manager.dart';

/// Quick weight log at the top of the History tab: latest weight,
/// change since the first entry, progress toward the target weight
/// when one is set, a mini bar chart, and the most recent entries.
///
/// Logging is one tap away ("Log weight") and never touches the
/// check history or saved inputs — it has its own prefs key.
class WeightLogCard extends StatelessWidget {
  const WeightLogCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BodyCubit, BodyState>(
      builder: (BuildContext context, BodyState state) {
        final List<WeightLogEntry> log = state.weightLog;
        final AppUnits units = state.units;
        final double? change = WeightLogMath.changeSinceFirst(log);
        final int? target = state.targetWeight;
        final double? progress = target == null
            ? null
            : WeightLogMath.progressToTarget(log, target);
        final double? toGo = target == null
            ? null
            : WeightLogMath.kgToTarget(log, target);

        return Container(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          decoration: BoxDecoration(
            color: ColorManager.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            border: Border.all(color: ColorManager.cardBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.monitor_weight_rounded,
                    color: ColorManager.limeColor,
                    size: 22.r,
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: Text(
                      context.strings.weightLog,
                      style: AppTextStyles.title(context),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: context.strings.logYourWeight,
                    child: ElevatedButton.icon(
                      onPressed: () => _showLogDialog(context, state),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        context.strings.logWeight,
                        style: AppTextStyles.caption(
                          context,
                          color: ColorManager.blackColor,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: ColorManager.limeColor,
                        foregroundColor: ColorManager.blackColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill.r),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md.h),
              if (log.isEmpty)
                Text(
                  context.strings.noWeightsYet,
                  style: AppTextStyles.body(
                    context,
                    color: ColorManager.mutedColor,
                  ),
                )
              else ...<Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      AppUnitsFormatter.weightDelta(log.first.weightKg, units),
                      style: AppTextStyles.headline(
                        context,
                        color: ColorManager.limeColor,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    if (change != null)
                      Text(
                        context.strings.sinceFirstLog(
                          '${change > 0 ? '+' : ''}'
                          '${AppUnitsFormatter.weightDelta(change, units)}',
                        ),
                        style: AppTextStyles.caption(context),
                      ),
                  ],
                ),
                if (target != null && toGo != null) ...<Widget>[
                  SizedBox(height: AppSpacing.sm.h),
                  Text(
                    toGo.abs() < 0.05
                        ? context.strings.targetReached
                        : toGo > 0
                        ? context.strings.weightToGo(
                            AppUnitsFormatter.weightDelta(toGo.abs(), units),
                            '${AppUnitsFormatter.weightValue(target, units)} '
                            '${AppUnitsFormatter.weightUnit(units)}',
                          )
                        : context.strings.weightPastTarget(
                            AppUnitsFormatter.weightDelta(toGo.abs(), units),
                            '${AppUnitsFormatter.weightValue(target, units)} '
                            '${AppUnitsFormatter.weightUnit(units)}',
                          ),
                    style: AppTextStyles.caption(context),
                  ),
                  if (progress != null) ...<Widget>[
                    SizedBox(height: AppSpacing.sm.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill.r),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8.h,
                        backgroundColor: ColorManager.cardBorderColor,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          ColorManager.limeColor,
                        ),
                      ),
                    ),
                  ],
                ],
                SizedBox(height: AppSpacing.md.h),
                _WeightBars(log: log),
                SizedBox(height: AppSpacing.md.h),
                for (final WeightLogEntry entry in log.take(5))
                  _WeightLogRow(entry: entry, units: units),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _showLogDialog(BuildContext context, BodyState state) async {
    final BodyCubit cubit = BodyCubit.get(context);
    final double initialKg = state.weightLog.isNotEmpty
        ? state.weightLog.first.weightKg
        : state.weight.toDouble();
    final ({double weightKg, DateTime date})? result =
        await showDialog<({double weightKg, DateTime date})>(
          context: context,
          builder: (BuildContext dialogContext) =>
              _LogWeightDialog(initialKg: initialKg, units: state.units),
        );
    if (result != null) {
      await cubit.logWeight(result.weightKg, date: result.date);
    }
  }
}

/// Mini bar chart of the most recent entries, oldest to newest.
class _WeightBars extends StatelessWidget {
  const _WeightBars({required this.log});

  final List<WeightLogEntry> log;

  @override
  Widget build(BuildContext context) {
    final List<WeightLogEntry> recent = log.take(14).toList().reversed.toList();
    double minKg = recent.first.weightKg;
    double maxKg = recent.first.weightKg;
    for (final WeightLogEntry entry in recent) {
      if (entry.weightKg < minKg) {
        minKg = entry.weightKg;
      }
      if (entry.weightKg > maxKg) {
        maxKg = entry.weightKg;
      }
    }
    final double range = maxKg - minKg;
    return SizedBox(
      height: 56.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (int i = 0; i < recent.length; i++) ...<Widget>[
            if (i > 0) SizedBox(width: AppSpacing.xs.w),
            Expanded(
              child: Container(
                height:
                    (14 +
                            42 *
                                (range == 0
                                    ? 0.5
                                    : (recent[i].weightKg - minKg) / range))
                        .h,
                decoration: BoxDecoration(
                  color: i == recent.length - 1
                      ? ColorManager.limeColor
                      : ColorManager.limeColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppRadius.sm.r),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeightLogRow extends StatelessWidget {
  const _WeightLogRow({required this.entry, required this.units});

  final WeightLogEntry entry;
  final AppUnits units;

  @override
  Widget build(BuildContext context) {
    final String day = entry.date.day.toString().padLeft(2, '0');
    final String month = entry.date.month.toString().padLeft(2, '0');
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
      child: Row(
        children: <Widget>[
          Text(
            '$day/$month/${entry.date.year}',
            style: AppTextStyles.caption(context),
          ),
          const Spacer(),
          Text(
            AppUnitsFormatter.weightDelta(entry.weightKg, units),
            style: AppTextStyles.body(context, fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: context.strings.deleteWeightEntry,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: ColorManager.mutedColor,
              size: 20.r,
            ),
            onPressed: () =>
                unawaited(BodyCubit.get(context).deleteWeightEntry(entry.date)),
          ),
        ],
      ),
    );
  }
}

/// Date + weight picker for one log entry. Steppers move in the
/// display unit (0.5 kg or 1 lb); the stored value stays metric.
class _LogWeightDialog extends StatefulWidget {
  const _LogWeightDialog({required this.initialKg, required this.units});

  final double initialKg;
  final AppUnits units;

  @override
  State<_LogWeightDialog> createState() => _LogWeightDialogState();
}

class _LogWeightDialogState extends State<_LogWeightDialog> {
  late double _weightKg;
  DateTime _date = DateTime.now();

  double get _stepKg =>
      widget.units.isImperial ? AppUnitsFormatter.lbToKg(1) : 0.5;

  @override
  void initState() {
    super.initState();
    _weightKg = widget.initialKg;
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _date = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String day = _date.day.toString().padLeft(2, '0');
    final String month = _date.month.toString().padLeft(2, '0');
    return AlertDialog(
      backgroundColor: ColorManager.dialogSurfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        side: const BorderSide(color: ColorManager.cardBorderColor),
      ),
      title: Text(
        context.strings.logWeight,
        style: AppTextStyles.title(context),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton(
                tooltip: context.strings.decreaseWeight,
                icon: const Icon(
                  Icons.remove_circle_outline_rounded,
                  color: ColorManager.whiteColor,
                ),
                onPressed: () {
                  setState(() {
                    _weightKg = (_weightKg - _stepKg).clamp(30, 250).toDouble();
                  });
                },
              ),
              SizedBox(
                width: 130.w,
                child: Text(
                  AppUnitsFormatter.weightDelta(_weightKg, widget.units),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headline(
                    context,
                    color: ColorManager.limeColor,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.strings.increaseWeight,
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: ColorManager.whiteColor,
                ),
                onPressed: () {
                  setState(() {
                    _weightKg = (_weightKg + _stepKg).clamp(30, 250).toDouble();
                  });
                },
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          Semantics(
            button: true,
            label: context.strings.chooseWeightDate,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _pickDate,
              icon: const Icon(
                Icons.calendar_month_rounded,
                color: ColorManager.cyanColor,
              ),
              label: Text(
                '$day/$month/${_date.year}',
                style: AppTextStyles.body(context),
              ),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.pop(context),
          child: Text(
            context.strings.cancel,
            style: AppTextStyles.body(
              context,
              color: ColorManager.mutedColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () =>
              Navigator.pop(context, (weightKg: _weightKg, date: _date)),
          child: Text(
            context.strings.save,
            style: AppTextStyles.body(
              context,
              color: ColorManager.limeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
