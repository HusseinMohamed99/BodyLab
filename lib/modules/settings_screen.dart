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
    return LanguageScope(
      builder: (BuildContext context) => BlocBuilder<BodyCubit, BodyState>(
        builder: (BuildContext context, BodyState state) {
          final BodyCubit cubit = BodyCubit.get(context);
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: context.strings.back,
                icon: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_forward_ios_rounded
                      : Icons.arrow_back_ios_new_rounded,
                  color: ColorManager.whiteColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                context.strings.settings,
                style: AppTextStyles.title(context),
              ),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg.w,
                vertical: AppSpacing.sm.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ResultSectionTitle(title: context.strings.languageTitle),
                  SizedBox(height: AppSpacing.md.h),
                  const _SettingsCard(children: <Widget>[_LanguageRow()]),
                  SizedBox(height: AppSpacing.xl.h),
                  ResultSectionTitle(title: context.strings.units),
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
                  ResultSectionTitle(title: context.strings.yourData),
                  SizedBox(height: AppSpacing.md.h),
                  _SettingsCard(
                    children: <Widget>[
                      _SettingsTile(
                        icon: Icons.ios_share_rounded,
                        iconColor: ColorManager.cyanColor,
                        title: context.strings.exportBackup,
                        subtitle: context.strings.exportBackupSubtitle,
                        onTap: () => _exportBackup(context, state),
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        icon: Icons.delete_forever_rounded,
                        iconColor: ColorManager.errorColor,
                        title: context.strings.clearAllData,
                        subtitle: context.strings.clearAllDataSubtitle,
                        titleColor: ColorManager.errorColor,
                        onTap: () => _confirmClearAll(context),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl.h),
                  ResultSectionTitle(title: context.strings.about),
                  SizedBox(height: AppSpacing.md.h),
                  _SettingsCard(
                    children: <Widget>[
                      _SettingsTile(
                        icon: Icons.monitor_heart_rounded,
                        iconColor: ColorManager.limeColor,
                        title: 'BodyLab',
                        subtitle: context.strings.versionLine(appVersion),
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        icon: Icons.privacy_tip_rounded,
                        iconColor: ColorManager.cyanColor,
                        title: context.strings.privacyPolicy,
                        subtitle: context.strings.tapToCopyLink,
                        onTap: () => _copyLink(
                          context,
                          privacyPolicyUrl,
                          context.strings.privacyLinkCopied,
                        ),
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        icon: Icons.support_agent_rounded,
                        iconColor: ColorManager.pinkColor,
                        title: context.strings.support,
                        subtitle: context.strings.tapToCopyLink,
                        onTap: () => _copyLink(
                          context,
                          supportUrl,
                          context.strings.supportLinkCopied,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  Text(
                    context.strings.settingsFooter,
                    style: AppTextStyles.caption(context),
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _exportBackup(BuildContext context, BodyState state) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    unawaited(
      Share.share(
        BackupHelper.buildJson(state, DateTime.now()),
        subject: context.strings.backupSubject,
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
          context.strings.clearAllQuestion,
          style: AppTextStyles.title(dialogContext),
        ),
        content: Text(
          context.strings.clearAllBody,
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
              context.strings.clearAll,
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
    ).showSnackBar(SnackBar(content: Text(context.strings.allDataCleared)));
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
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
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
                  context.strings.unitSystem,
                  style: AppTextStyles.body(
                    context,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  units.isImperial
                      ? context.strings.poundsInches
                      : context.strings.kilogramsCentimeters,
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
          ? context.strings.useMetricUnits
          : context.strings.useImperialUnits,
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

/// Arabic/English choice. Switching rebuilds the whole app in the
/// new language and direction (see [LanguageController]).
class _LanguageRow extends StatelessWidget {
  const _LanguageRow();

  @override
  Widget build(BuildContext context) {
    final AppLanguage language = LanguageController.current;
    return Padding(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.language_rounded,
            color: ColorManager.cyanColor,
            size: 24.r,
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.strings.languageTitle,
                  style: AppTextStyles.body(
                    context,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  context.strings.languageName,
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
                _option(context, language, AppLanguage.ar, 'العربية'),
                _option(context, language, AppLanguage.en, 'English'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context,
    AppLanguage current,
    AppLanguage option,
    String label,
  ) {
    final bool selected = current == option;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: () => unawaited(LanguageController.setLanguage(option)),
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
