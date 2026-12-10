part of './../core/helpers/export_manager/export_manager.dart';

/// Settings, pushed from the gear icon on the Check tab (the 3-tab
/// shell stays as it is): unit preference, backup export, clear all
/// data, and About links.
///
/// No url_launcher dependency, so About links copy to the clipboard
/// with a confirmation instead of opening a browser.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Keep in sync with `version:` in pubspec.yaml.
  static const String appVersion = '2.3.0';

  static const String privacyPolicyUrl =
      'https://github.com/HusseinMohamed99/BodyLab/blob/main/'
      'privacy_policy.md';
  static const String supportUrl =
      'https://github.com/HusseinMohamed99/BodyLab/issues';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BodyCubit, BodyState>(
      builder: (BuildContext context, BodyState state) {
        final BodyCubit cubit = BodyCubit.get(context);
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: ColorManager.whiteColor,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('Settings', style: AppTextStyles.title(context)),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg.w,
              vertical: AppSpacing.sm.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const ResultSectionTitle(title: 'Units'),
                SizedBox(height: AppSpacing.md.h),
                _SettingsCard(
                  children: <Widget>[
                    _UnitsRow(
                      units: state.units,
                      onChanged: (AppUnits units) =>
                          unawaited(cubit.setUnits(units)),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl.h),
                const ResultSectionTitle(title: 'Your data'),
                SizedBox(height: AppSpacing.md.h),
                _SettingsCard(
                  children: <Widget>[
                    _SettingsTile(
                      icon: Icons.ios_share_rounded,
                      iconColor: ColorManager.cyanColor,
                      title: 'Export backup',
                      subtitle:
                          'Share a JSON backup of your inputs, checks, '
                          'water and weight log.',
                      onTap: () => _exportBackup(context, state),
                    ),
                    const _SettingsDivider(),
                    _SettingsTile(
                      icon: Icons.delete_forever_rounded,
                      iconColor: ColorManager.errorColor,
                      title: 'Clear all data',
                      subtitle:
                          'Delete inputs, checks, water and weight log '
                          'from this device.',
                      titleColor: ColorManager.errorColor,
                      onTap: () => _confirmClearAll(context),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl.h),
                const ResultSectionTitle(title: 'About'),
                SizedBox(height: AppSpacing.md.h),
                _SettingsCard(
                  children: <Widget>[
                    const _SettingsTile(
                      icon: Icons.monitor_heart_rounded,
                      iconColor: ColorManager.limeColor,
                      title: 'BodyLab',
                      subtitle: 'Version $appVersion · Know your body.',
                    ),
                    const _SettingsDivider(),
                    _SettingsTile(
                      icon: Icons.privacy_tip_rounded,
                      iconColor: ColorManager.cyanColor,
                      title: 'Privacy policy',
                      subtitle: 'Tap to copy the link.',
                      onTap: () => _copyLink(
                        context,
                        privacyPolicyUrl,
                        'Privacy policy link copied',
                      ),
                    ),
                    const _SettingsDivider(),
                    _SettingsTile(
                      icon: Icons.support_agent_rounded,
                      iconColor: ColorManager.pinkColor,
                      title: 'Support',
                      subtitle: 'Tap to copy the link.',
                      onTap: () =>
                          _copyLink(context, supportUrl, 'Support link copied'),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.lg.h),
                Text(
                  'Estimates only — not medical advice. Your data stays '
                  'on this device unless you export it.',
                  style: AppTextStyles.caption(context),
                ),
                SizedBox(height: AppSpacing.lg.h),
              ],
            ),
          ),
        );
      },
    );
  }

  void _exportBackup(BuildContext context, BodyState state) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    unawaited(
      Share.share(
        BackupHelper.buildJson(state, DateTime.now()),
        subject: 'BodyLab backup (JSON)',
        sharePositionOrigin: box == null
            ? Rect.zero
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  Future<void> _copyLink(
    BuildContext context,
    String url,
    String message,
  ) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: ColorManager.dialogSurfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl.r),
          side: const BorderSide(color: ColorManager.cardBorderColor),
        ),
        title: Text(
          'Clear all data?',
          style: AppTextStyles.title(dialogContext),
        ),
        content: Text(
          'This deletes your inputs, saved checks, water intake and '
          'weight log from this device. You cannot undo it. Export a '
          'backup first if you want to keep a copy.',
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
              'Cancel',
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
              'Clear all',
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
    await BodyCubit.get(context).clearAllData();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('All data cleared')));
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorManager.cardBorderColor),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      color: ColorManager.dividerColor,
      indent: 16,
      endIndent: 16,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.titleColor,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color? titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Row(
            children: <Widget>[
              Icon(icon, color: iconColor, size: 24.r),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTextStyles.body(
                        context,
                        color: titleColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(subtitle, style: AppTextStyles.caption(context)),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  color: ColorManager.mutedColor,
                  size: 22.r,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Metric/imperial choice, same preference as the Check header pill.
class _UnitsRow extends StatelessWidget {
  const _UnitsRow({required this.units, required this.onChanged});

  final AppUnits units;
  final ValueChanged<AppUnits> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.straighten_rounded,
            color: ColorManager.limeColor,
            size: 24.r,
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Unit system',
                  style: AppTextStyles.body(
                    context,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  units.isImperial
                      ? 'Pounds and inches (lb / in)'
                      : 'Kilograms and centimeters (kg / cm)',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: ColorManager.surfaceElevatedColor,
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
          ),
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
            color: selected ? ColorManager.limeColor : Colors.transparent,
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
