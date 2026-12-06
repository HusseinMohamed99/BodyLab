part of './../core/helpers/export_manager/export_manager.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BodyCubit, BodyState>(
      builder: (context, state) {
        final List<BodyResult> history = state.history;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: Text(
              'My History',
              style: buildTextStyle(fontSize: 20, context: context),
            ),
            actions: [
              if (history.isNotEmpty)
                IconButton(
                  onPressed: () async {
                    final bool? confirm = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: ColorManager.cardColor,
                        title: Text(
                          'Clear history?',
                          style: buildTextStyle(
                            fontSize: 18,
                            context: dialogContext,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        content: Text(
                          'This deletes all saved checks. You cannot undo it.',
                          style: buildTextStyle(
                            fontSize: 14,
                            context: dialogContext,
                            color: ColorManager.mutedColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: Text(
                              'Cancel',
                              style: buildTextStyle(
                                fontSize: 14,
                                context: dialogContext,
                                color: ColorManager.mutedColor,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, true),
                            child: Text(
                              'Clear',
                              style: buildTextStyle(
                                fontSize: 14,
                                context: dialogContext,
                                color: ColorManager.redColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (confirm != true) {
                      return;
                    }
                    if (!context.mounted) {
                      return;
                    }
                    await BodyCubit.get(context).clearHistory();
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          body: history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 64.sp,
                        color: ColorManager.mutedColor,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'No checks yet',
                        style: buildTextStyle(
                          fontSize: 18,
                          context: context,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Calculate your body once and it will show up here.',
                        textAlign: TextAlign.center,
                        style: buildTextStyle(
                          fontSize: 14,
                          context: context,
                          color: ColorManager.mutedColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    if (history.length >= 2)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                        child: TrendChart(history: history),
                      ),
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.all(16.w),
                  itemCount: history.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final BodyResult item = history[index];
                    return Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: ColorManager.cardColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: ColorManager.cardBorderColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56.w,
                            height: 56.w,
                            decoration: BoxDecoration(
                              color: item.categoryColor.withValues(
                                alpha: 0.15,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                item.bmi.toStringAsFixed(1),
                                style: buildTextStyle(
                                  fontSize: 16,
                                  context: context,
                                  color: item.categoryColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.category,
                                  style: buildTextStyle(
                                    fontSize: 16,
                                    context: context,
                                    color: item.categoryColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  '${item.tdee} kcal / day  ·  '
                                  '${item.healthScore}/100 score',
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
                          Text(
                            _formatTime(item.date),
                            style: buildTextStyle(
                              fontSize: 12,
                              context: context,
                              color: ColorManager.mutedColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                      ),
                    ),
                  ],
                ),
        );
      },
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
