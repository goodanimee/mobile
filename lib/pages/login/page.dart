import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/floating_notification_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';

/// A page for user authentication via AniList
class LoginPage extends StatelessWidget {
  /// Creates a login page
  const LoginPage({super.key});

  /// Launches the AniList OAuth authorization page
  Future<void> _launchAnilistAuth() async {
    final Uri url = Uri.parse(
      'https://anilist.co/api/v2/oauth/authorize?client_id=${dotenv.env['ANILIST_CLIENT_ID']}&response_type=token',
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      AppNavigation.showToast(
        'Could not launch AniList login page.',
        tone: FloatingToastTone.error,
      );
    }
  }

  @override
  /// Builds the login page widget
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: OutlinedButton(
            onPressed: _launchAnilistAuth,
            style:
                OutlinedButton.styleFrom(
                  foregroundColor: textPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  side: const BorderSide(color: borderColor),
                ).copyWith(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return pressBgColor;
                    }
                    if (states.contains(WidgetState.hovered)) {
                      return hoverBgColor;
                    }
                    return bgColor.withValues(alpha: 0.8);
                  }),
                ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/anilist-svgrepo-com.svg',
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    textPrimary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Log in with AniList',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontMedium(context),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
