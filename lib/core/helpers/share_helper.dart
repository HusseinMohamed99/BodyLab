part of './export_manager/export_manager.dart';

/// Shares [text] through the platform sheet and reports failure
/// instead of letting it vanish: a thrown share (no handler, plugin
/// error) shows a localized snackbar so the user knows to retry.
///
/// Keeps the iPad anchor rect pattern — without it Share crashes
/// with a UIPopoverPresentationController exception on iPad.
Future<void> shareTextSafely(
  BuildContext context,
  String text, {
  String? subject,
}) async {
  final RenderBox? box = context.findRenderObject() as RenderBox?;
  try {
    await Share.share(
      text,
      subject: subject,
      sharePositionOrigin: box == null
          ? Rect.zero
          : box.localToGlobal(Offset.zero) & box.size,
    );
  } catch (_) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.shareFailed)));
  }
}
