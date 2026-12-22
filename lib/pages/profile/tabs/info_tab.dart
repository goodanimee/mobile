import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/html/html.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/utils.dart';

/// Info tab displaying list shortcuts and the user's Markdown bio.
class ProfileInfoTab extends StatelessWidget {
  /// User profile data to display.
  final UserProfile profile;

  /// Callback triggered when the Anime List shortcut card is tapped.
  final VoidCallback onOpenAnimeList;

  /// Callback triggered when the Manga List shortcut card is tapped.
  final VoidCallback onOpenMangaList;

  /// Callback invoked with the saved bio on self-profile; hides edit when null.
  final ValueChanged<String>? onBioUpdated;

  /// Creates a profile info tab.
  const ProfileInfoTab({
    super.key,
    required this.profile,
    required this.onOpenAnimeList,
    required this.onOpenMangaList,
    this.onBioUpdated,
  });

  Future<void> _openBioEditor(BuildContext context) async {
    final updated = await AppNavigation.toBioEditor(
      context,
      initialBio: profile.about,
      userId: profile.id,
      username: profile.name,
    );
    if (!context.mounted) return;
    if (updated != null) {
      onBioUpdated?.call(updated);
    }
  }

  /// Builds the profile info tab content.
  @override
  Widget build(BuildContext context) {
    final hasBio = profile.about.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _ListShortcutCard(
                  icon: LucideIcons.tv,
                  label: 'Anime List',
                  count: profile.animeCount,
                  onTap: onOpenAnimeList,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ListShortcutCard(
                  icon: LucideIcons.library,
                  label: 'Manga List',
                  count: profile.mangaCount,
                  onTap: onOpenMangaList,
                ),
              ),
            ],
          ),
          Section(
            title: 'About',
            topSpacing: 20,
            trailing: onBioUpdated != null
                ? IconButton(
                    icon: Icon(
                      LucideIcons.pencil,
                      size: scaledIconSize(context, 18),
                      color: textMuted,
                    ),
                    tooltip: 'Edit Bio',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () => _openBioEditor(context),
                  )
                : null,
            children: [
              if (hasBio)
                HtmlDescription(markdown: profile.about)
              else
                Text(
                  'No bio available.',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontParagraph(context),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ListShortcutCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  const _ListShortcutCard({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final formattedCount = StringUtils.formatCompactNumber(count);
    final unit = StringUtils.pluralize(count, 'entry', 'entries');

    return Material(
      color: hoverBgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: paletteBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: borderColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: fontCaption(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$formattedCount $unit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: fontSmall(context),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, size: 16, color: textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
