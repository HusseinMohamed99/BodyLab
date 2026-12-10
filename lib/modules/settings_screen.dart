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
  static const String appVersion = '2.5.1';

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
                  ResultSectionTitle(title: context.strings.reminders),
                  SizedBox(height: AppSpacing.md.h),
                  const _SettingsCard(children: <Widget>[_RemindersSection()]),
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
                        icon: Icons.file_download_rounded,
                        iconColor: ColorManager.limeColor,
                        title: context.strings.importBackup,
                        subtitle: context.strings.importBackupSubtitle,
                        onTap: () => unawaited(_importBackup(context)),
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
    unawaited(
      shareTextSafely(
        context,
        BackupHelper.buildJson(state, DateTime.now()),
        subject: context.strings.backupSubject,
      ),
    );
  }

  Future<void> _importBackup(BuildContext context) async {
    final FilePickerResult? picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['json'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty || !context.mounted) {
      return;
    }
    final List<int>? bytes = picked.files.first.bytes;
    final BackupData? data = bytes == null
        ? null
        : BackupHelper.tryParse(utf8.decode(bytes, allowMalformed: true));
    if (data == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.strings.backupInvalid)));
      }
      return;
    }
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: ColorManager.dialogSurfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl.r),
          side: const BorderSide(color: ColorManager.cardBorderColor),
        ),
        title: Text(
          context.strings.importBackupQuestion,
          style: AppTextStyles.title(dialogContext),
        ),
        content: Text(
          context.strings.importBackupBody,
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
              context.strings.importAction,
              style: AppTextStyles.body(
                dialogContext,
                color: ColorManager.limeColor,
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
    await BodyCubit.get(context).restoreBackup(data);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.backupImported)));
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

/// Daily water + weekly weight reminder toggles with time pickers.
///
/// Local notifications only (see ReminderService): enabling asks for
/// the notification permission first and stays off when denied.
class _RemindersSection extends StatefulWidget {
  const _RemindersSection();

  @override
  State<_RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends State<_RemindersSection> {
  ReminderSettings _settings = const ReminderSettings();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      ReminderService.load().then((ReminderSettings settings) {
        if (mounted) {
          setState(() {
            _settings = settings;
            _loaded = true;
          });
        }
      }),
    );
  }

  Future<void> _update(ReminderSettings next) async {
    final bool turningOn =
        (next.waterEnabled && !_settings.waterEnabled) ||
        (next.weightEnabled && !_settings.weightEnabled);
    if (turningOn) {
      final bool granted = await ReminderService.scheduler.requestPermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.strings.reminderPermissionDenied)),
          );
        }
        return;
      }
    }
    setState(() => _settings = next);
    await ReminderService.saveAndApply(next);
  }

  Future<void> _pickTime({
    required int hour,
    required int minute,
    required void Function(int hour, int minute) onPicked,
  }) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      onPicked(picked.hour, picked.minute);
    }
  }

  String _timeLabel(int hour, int minute) {
    final String hh = hour.toString().padLeft(2, '0');
    final String mm = minute.toString().padLeft(2, '0');
    return context.strings.reminderAt('$hh:$mm');
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: <Widget>[
        _reminderRow(
          icon: Icons.water_drop_rounded,
          iconColor: ColorManager.cyanColor,
          title: context.strings.waterReminder,
          subtitle: _timeLabel(_settings.waterHour, _settings.waterMinute),
          enabled: _settings.waterEnabled,
          onToggle: (bool value) =>
              unawaited(_update(_settings.copyWith(waterEnabled: value))),
          onTimeTap: () => unawaited(
            _pickTime(
              hour: _settings.waterHour,
              minute: _settings.waterMinute,
              onPicked: (int hour, int minute) => unawaited(
                _update(
                  _settings.copyWith(waterHour: hour, waterMinute: minute),
                ),
              ),
            ),
          ),
        ),
        const _SettingsDivider(),
        _reminderRow(
          icon: Icons.monitor_weight_rounded,
          iconColor: ColorManager.limeColor,
          title: context.strings.weightReminder,
          subtitle: _timeLabel(_settings.weightHour, _settings.weightMinute),
          enabled: _settings.weightEnabled,
          onToggle: (bool value) =>
              unawaited(_update(_settings.copyWith(weightEnabled: value))),
          onTimeTap: () => unawaited(
            _pickTime(
              hour: _settings.weightHour,
              minute: _settings.weightMinute,
              onPicked: (int hour, int minute) => unawaited(
                _update(
                  _settings.copyWith(weightHour: hour, weightMinute: minute),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg.w,
            0,
            AppSpacing.lg.w,
            AppSpacing.lg.w,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.strings.remindersLocalOnly,
              style: AppTextStyles.caption(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _reminderRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required VoidCallback onTimeTap,
  }) {
    return Padding(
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                Semantics(
                  button: true,
                  label: context.strings.changeTime,
                  child: InkWell(
                    onTap: onTimeTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        subtitle,
                        style: AppTextStyles.caption(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onToggle,
            thumbColor: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) => states.contains(WidgetState.selected)
                  ? ColorManager.limeColor
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
