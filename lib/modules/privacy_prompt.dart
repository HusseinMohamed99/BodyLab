part of './../core/helpers/export_manager/export_manager.dart';

/// First-launch privacy prompt (Huawei AppGallery review requirement):
/// shown once when the home shell first appears, persisted under
/// [PrivacyPreferences.seenKey], and never again after the user agrees.
class PrivacyPreferences {
  static const String seenKey = 'bodylab_privacy_seen_v1';

  static Future<bool> hasSeen() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool(seenKey) ?? false;
    } catch (_) {
      // Best-effort: never block the app on a storage failure.
      return true;
    }
  }

  static Future<void> markSeen() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(seenKey, true);
    } catch (_) {
      // Best-effort persistence — never block using the app.
    }
  }
}

/// Shows the one-time privacy dialog if it has not been agreed to yet.
/// "Read policy" copies the policy link (no url_launcher dependency,
/// same pattern as Settings) and keeps the dialog open; "Agree"
/// persists the flag and dismisses it for good.
Future<void> maybeShowPrivacyPrompt(BuildContext context) async {
  if (await PrivacyPreferences.hasSeen() || !context.mounted) {
    return;
  }
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      final AppStrings strings = dialogContext.strings;
      return AlertDialog(
        backgroundColor: ColorManager.dialogSurfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl.r),
          side: const BorderSide(color: ColorManager.cardBorderColor),
        ),
        title: Text(
          strings.privacyPromptTitle,
          style: AppTextStyles.title(dialogContext),
        ),
        content: Text(
          strings.privacyPromptBody,
          style: AppTextStyles.body(
            dialogContext,
            color: ColorManager.mutedColor,
          ),
        ),
        actions: <Widget>[
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(text: SettingsScreen.privacyPolicyUrl),
              );
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text(strings.privacyLinkCopied)),
                );
              }
            },
            child: Text(
              strings.readPrivacyPolicy,
              style: AppTextStyles.body(
                dialogContext,
                color: ColorManager.cyanColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () async {
              await PrivacyPreferences.markSeen();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: Text(
              strings.agree,
              style: AppTextStyles.body(
                dialogContext,
                color: ColorManager.limeColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    },
  );
}
