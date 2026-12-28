import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../theme/theme.dart';

/// A sticky app bar header widget for the media details page
class StickyHeader extends StatelessWidget {
  /// The media object
  final Media media;

  /// Whether the sticky bar should be fully visible
  final bool showStickyBar;

  /// Whether this media is marked as favourite
  final bool isFavourite;

  /// Whether the favourite toggle is currently loading
  final bool isFavouriteLoading;

  /// Callback when navigating back
  final VoidCallback onBack;

  /// Callback when toggling favourite status
  final VoidCallback onToggleFavourite;

  /// Creates a sticky header widget
  const StickyHeader({
    super.key,
    required this.media,
    required this.showStickyBar,
    required this.isFavourite,
    required this.isFavouriteLoading,
    required this.onBack,
    required this.onToggleFavourite,
  });

  /// Builds the sticky header overlay for the media details page.
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final titleText = media.title.displayTitle;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: kAnimFast,
          height: topPadding + 56,
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: showStickyBar ? bgColor : transparentColor,
            border: Border(
              bottom: BorderSide(
                color: showStickyBar ? cardBorderColor : transparentColor,
              ),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: onBack,
                    child: MatteGlassSurface(
                      shape: BoxShape.circle,
                      padding: const EdgeInsets.all(8),
                      enabled: !showStickyBar,
                      showShadow: false,
                      child: const Icon(
                        LucideIcons.arrowLeft,
                        color: textPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                left: 72,
                right: 120,
                child: AnimatedOpacity(
                  opacity: showStickyBar ? 1.0 : 0.0,
                  duration: kAnimFast,
                  child: Center(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            titleText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: getResponsiveSize(context, 17),
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FavouriteIconButton(
                        isFavourite: isFavourite,
                        isLoading: isFavouriteLoading,
                        onTap: onToggleFavourite,
                        loadingColor: textSecondary,
                        loadingPadding: const EdgeInsets.all(2.0),
                        wrapper: (_, child) => MatteGlassSurface(
                          shape: BoxShape.circle,
                          padding: const EdgeInsets.all(8),
                          enabled: !showStickyBar,
                          showShadow: false,
                          child: child,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          final url = media.siteUrl;
                          if (url.isNotEmpty) {
                            SharePlus.instance.share(ShareParams(text: url));
                          }
                        },
                        child: MatteGlassSurface(
                          shape: BoxShape.circle,
                          padding: const EdgeInsets.all(8),
                          enabled: !showStickyBar,
                          showShadow: false,
                          child: Icon(
                            LucideIcons.share2,
                            color: textPrimary,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
