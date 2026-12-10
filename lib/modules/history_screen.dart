part of './../core/helpers/export_manager/export_manager.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmClearHistory(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: ColorManager.dialogSurfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl.r),
          side: const BorderSide(color: ColorManager.cardBorderColor),
        ),
        title: Text(
          context.strings.clearHistoryQuestion,
          style: AppTextStyles.title(dialogContext),
        ),
        content: Text(
          context.strings.clearHistoryBody,
          style: AppTextStyles.body(
            dialogContext,
            color: ColorManager.mutedColor,
          ),
        ),
        actions: <Widget>[
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              context.strings.cancel,
              style: AppTextStyles.body(
                dialogContext,
                color: ColorManager.mutedColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              context.strings.clear,
              style: AppTextStyles.body(
                dialogContext,
                color: ColorManager.errorColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) {
      return;
    }
    await BodyCubit.get(context).clearHistory();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.historyCleared)));
  }

  void _jumpToCheckTab(BuildContext context) {
    HomeShell.selectTab(0);
    if (Navigator.canPop(context)) {
      Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      builder: (BuildContext context) => BlocBuilder<BodyCubit, BodyState>(
        builder: (BuildContext context, BodyState state) {
          final List<BodyResult> history = state.history;
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: Navigator.canPop(context)
                  ? IconButton(
                      tooltip: context.strings.back,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: ColorManager.whiteColor,
                      ),
                      onPressed: () => Navigator.pop(context),
                    )
                  : null,
              title: Text(
                context.strings.myHistoryTitle,
                style: AppTextStyles.title(context),
              ),
              actions: <Widget>[
                if (history.isNotEmpty)
                  IconButton(
                    tooltip: context.strings.exportCsvTooltip,
                    onPressed: () => _exportCsv(context, history),
                    icon: const Icon(
                      Icons.ios_share_rounded,
                      color: ColorManager.whiteColor,
                    ),
                  ),
                if (history.isNotEmpty)
                  IconButton(
                    tooltip: context.strings.clearHistoryTooltip,
                    onPressed: () => _confirmClearHistory(context),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: ColorManager.whiteColor,
                    ),
                  ),
              ],
            ),
            body: !state.isReady
                ? const HistorySkeleton()
                : ListView.separated(
                    padding: EdgeInsets.all(AppSpacing.lg.w),
                    // Weight log first, then the check sections: stats,
                    // trend (2+ checks), and one tile per check — or the
                    // empty state when there are no checks yet.
                    itemCount: history.isEmpty
                        ? 2
                        : history.length + (history.length >= 2 ? 3 : 2),
                    separatorBuilder: (_, _) =>
                        SizedBox(height: AppSpacing.md.h),
                    itemBuilder: (BuildContext context, int index) {
                      if (index == 0) {
                        return const WeightLogCard();
                      }
                      if (history.isEmpty) {
                        return _HistoryEmptyState(
                          onStartCheck: () => _jumpToCheckTab(context),
                        );
                      }
                      if (index == 1) {
                        return _HistoryStatsHeader(history: history);
                      }
                      if (history.length >= 2 && index == 2) {
                        return TrendChart(history: history);
                      }
                      final int itemIndex = history.length >= 2
                          ? index - 3
                          : index - 2;
                      final BodyResult item = history[itemIndex];
                      return _HistoryCheckTile(
                        item: item,
                        formattedTime: _formatTime(item.date),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String hour = date.hour.toString().padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}

/// Stats summary shown above the trend chart: totals computed from
/// the saved checks only, via [HistoryStatsHelper].
class _HistoryStatsHeader extends StatelessWidget {
  const _HistoryStatsHeader({required this.history});

  final List<BodyResult> history;

  @override
  Widget build(BuildContext context) {
    final HistoryStats stats = HistoryStatsHelper.summarize(
      history,
      DateTime.now(),
    );
    final double? change = stats.bmiChangeSinceFirst;
    final String changeText = change == null
        ? '—'
        : '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}';
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Row(
        children: <Widget>[
          _stat(context, '${stats.totalChecks}', context.strings.statChecks),
          _stat(
            context,
            '${stats.bestHealthScore}',
            context.strings.statBestScore,
          ),
          _stat(context, changeText, context.strings.statBmiChange),
          _stat(
            context,
            '${stats.checksThisMonth}',
            context.strings.statThisMonth,
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    return Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: AppTextStyles.title(
                context,
              ).copyWith(color: ColorManager.limeColor),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(label, style: AppTextStyles.caption(context)),
          ],
        ),
      ),
    );
  }
}

class _HistoryEmptyState extends StatelessWidget {
  const _HistoryEmptyState({required this.onStartCheck});

  final VoidCallback onStartCheck;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : 0,
            ),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xxl.w),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 72.r,
                      height: 72.r,
                      decoration: BoxDecoration(
                        color: ColorManager.cardColor,
                        borderRadius: BorderRadius.circular(AppRadius.xl.r),
                        border: Border.all(color: ColorManager.cardBorderColor),
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        size: 36.r,
                        color: ColorManager.limeColor,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    Text(
                      context.strings.noChecksYet,
                      style: AppTextStyles.headline(context),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    Text(
                      context.strings.noChecksBody,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        context,
                        color: ColorManager.mutedColor,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl.h),
                    Semantics(
                      button: true,
                      label: context.strings.goToCheckSemantics,
                      child: ElevatedButton.icon(
                        onPressed: onStartCheck,
                        icon: const Icon(Icons.monitor_heart_rounded),
                        label: Text(
                          context.strings.goToCheck,
                          style: AppTextStyles.title(
                            context,
                            color: ColorManager.blackColor,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: ColorManager.limeColor,
                          foregroundColor: ColorManager.blackColor,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl.w,
                            vertical: AppSpacing.md.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md.r),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HistoryCheckTile extends StatelessWidget {
  const _HistoryCheckTile({required this.item, required this.formattedTime});

  final BodyResult item;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: item.categoryColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(
                color: item.categoryColor.withValues(alpha: 0.45),
              ),
            ),
            child: Center(
              child: Text(
                item.bmi.toStringAsFixed(1),
                style: AppTextStyles.title(context, color: item.categoryColor),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.strings.category(item.category),
                  style: AppTextStyles.title(
                    context,
                    color: item.categoryColor,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  context.strings.historyTileSubtitle(
                    item.tdee,
                    item.healthScore,
                  ),
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Text(formattedTime, style: AppTextStyles.caption(context)),
        ],
      ),
    );
  }
}

/// Shares the saved checks as CSV text. Uses the same iPad anchor
/// pattern as the result share so the popover never crashes.
void _exportCsv(BuildContext context, List<BodyResult> history) {
  unawaited(
    shareTextSafely(
      context,
      HistoryStatsHelper.toCsv(history),
      subject: context.strings.csvSubject,
    ),
  );
}
