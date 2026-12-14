import 'package:goodanime/models/common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/update_service.dart';
import '../../theme/theme.dart';
import '../../utils/semver.dart';

/// Minimal dialog prompting the user to download a new application release
class UpdateDialog extends StatelessWidget {
  /// Metadata for the available release
  final ReleaseInfo release;

  /// Creates an update prompt dialog
  const UpdateDialog({super.key, required this.release});

  /// Displays the update prompt dialog
  static Future<void> show(BuildContext context, ReleaseInfo release) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UpdateDialog(release: release),
    );
  }

  Future<void> _handleLater(BuildContext context) async {
    await UpdateService.skipRelease(release.tagName);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDownload(BuildContext context) async {
    final targetUrl = release.apkDownloadUrl ?? release.htmlUrl;
    final uri = Uri.tryParse(targetUrl);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  /// Builds the update dialog widget
  Widget build(BuildContext context) {
    final version = SemVer.parse(release.tagName).toString();

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: cardBorderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update Available',
              style: TextStyle(
                color: textPrimary,
                fontSize: fontTitle(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You can now update to version $version',
              style: TextStyle(
                color: textSecondary,
                fontSize: fontBody(context),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => _handleLater(context),
                  style:
                      OutlinedButton.styleFrom(
                        foregroundColor: textSecondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        side: const BorderSide(color: cardBorderColor),
                      ).copyWith(
                        backgroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.pressed)) {
                            return pressBgColor;
                          }
                          if (states.contains(WidgetState.hovered)) {
                            return hoverBgColor;
                          }
                          return Colors.transparent;
                        }),
                      ),
                  child: const Text(
                    'Later',
                    style: TextStyle(color: textSecondary, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _handleDownload(context),
                  style:
                      ElevatedButton.styleFrom(
                        foregroundColor: textPrimary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(color: borderColor),
                        ),
                      ).copyWith(
                        backgroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.pressed) ||
                              states.contains(WidgetState.hovered)) {
                            return paletteBlueDark;
                          }
                          return borderColor;
                        }),
                      ),
                  child: const Text(
                    'Download Now',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
