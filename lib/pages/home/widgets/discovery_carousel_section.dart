import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';

/// Horizontal discovery carousel for `MediaMin` items or `AiringScheduleItem` broadcasts.
class DiscoveryCarouselSection extends StatelessWidget {
  /// Section header title.
  final String title;

  /// Standard media items when built with the default constructor.
  final List<MediaMin> items;

  /// Airing schedule items when built with [DiscoveryCarouselSection.airing].
  final List<AiringScheduleItem> airingItems;

  /// Whether this section renders airing schedule items with countdown badges.
  final bool isAiringMode;

  /// Optional reference epoch timestamp in seconds for countdown calculation.
  final int? nowEpochSeconds;

  /// Optional override callback when a card is tapped.
  final void Function(int mediaId)? onOpenMedia;

  /// Optional override callback when a card is long-pressed.
  final void Function(MediaMin media)? onLongPressMedia;

  /// Whether more items can be loaded when scrolling near the horizontal end.
  final bool hasMore;

  /// Whether an additional page is currently being fetched.
  final bool isLoadingMore;

  /// Callback invoked when the user scrolls near the end of the carousel.
  final VoidCallback? onLoadMore;

  /// Optional trailing widget rendered beside the section title.
  final Widget? titleTrailing;

  /// Creates a standard media carousel section.
  const DiscoveryCarouselSection({
    super.key,
    required this.title,
    required this.items,
    this.onOpenMedia,
    this.onLongPressMedia,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.titleTrailing,
  }) : airingItems = const <AiringScheduleItem>[],
       isAiringMode = false,
       nowEpochSeconds = null;

  /// Creates an airing schedule carousel section with episode countdown badges.
  const DiscoveryCarouselSection.airing({
    super.key,
    required this.title,
    required List<AiringScheduleItem> items,
    this.nowEpochSeconds,
    this.onOpenMedia,
    this.onLongPressMedia,
    this.titleTrailing,
  }) : items = const <MediaMin>[],
       airingItems = items,
       isAiringMode = true,
       hasMore = false,
       isLoadingMore = false,
       onLoadMore = null;

  void _handleTap(BuildContext context, int mediaId) {
    if (onOpenMedia != null) {
      onOpenMedia!(mediaId);
      return;
    }
    unawaited(AppNavigation.toMedia(context, mediaId));
  }

  void _handleLongPress(BuildContext context, MediaMin media) {
    if (onLongPressMedia != null) {
      onLongPressMedia!(media);
      return;
    }
    unawaited(showMediaOptionsForMedia(context, media));
  }

  static String _formatCountdown(AiringScheduleItem item, int? nowEpoch) {
    final remaining = nowEpoch != null
        ? (item.airingAt - nowEpoch)
        : item.timeUntilAiring;
    if (remaining <= 0) {
      return 'Now';
    }
    final days = remaining ~/ 86400;
    final hours = (remaining % 86400) ~/ 3600;
    final minutes = (remaining % 3600) ~/ 60;
    if (days > 0) {
      return hours > 0 ? '${days}d ${hours}h' : '${days}d';
    }
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    return '${minutes > 0 ? minutes : 1}m';
  }

  @override
  Widget build(BuildContext context) {
    final baseCount = isAiringMode ? airingItems.length : items.length;
    if (baseCount == 0) {
      return const SizedBox.shrink();
    }

    final showLoaderTile = !isAiringMode && isLoadingMore;
    final totalCount = baseCount + (showLoaderTile ? 1 : 0);
    final cardWidth = getResponsiveSize(context, 126);
    final cardHeight = getResponsiveSize(context, 184);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titleTrailing != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                SectionTitle(title: title, bottomPadding: 0),
                const SizedBox(width: 10),
                titleTrailing!,
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(title: title, bottomPadding: 12),
          ),
        SizedBox(
          height: cardHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification ||
                  notification is OverscrollNotification) {
                if (hasMore &&
                    !isLoadingMore &&
                    onLoadMore != null &&
                    notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent - 320) {
                  onLoadMore!();
                }
              }
              return false;
            },
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: totalCount,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                if (isAiringMode) {
                  final airingItem = airingItems[index];
                  final media = airingItem.media;
                  final countdown = _formatCountdown(
                    airingItem,
                    nowEpochSeconds,
                  );
                  return SizedBox(
                    width: cardWidth,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MediaCard(
                          imageUrl: media.coverImage.large,
                          title: media.title.userPreferred,
                          colorStr: media.coverImage.color,
                          isFavourite: media.isFavourite,
                          isAdult: media.isAdult,
                          favouriteBadge: const FavouriteBadge(
                            hasBackground: true,
                          ),
                          adultBadge: const AdultBadge(),
                          onTap: () => _handleTap(context, media.id),
                          onLongPress: () => _handleLongPress(context, media),
                        ),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: surfaceBackgroundDeep,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: paletteBlue),
                              ),
                              child: Text(
                                'Ep ${airingItem.episode} - $countdown',
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: fontMini(context),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (index >= items.length) {
                  return SizedBox(
                    width: cardWidth,
                    child: Container(
                      decoration: BoxDecoration(
                        color: surfaceBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: paletteBlue,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final media = items[index];
                return SizedBox(
                  width: cardWidth,
                  child: MediaCard(
                    imageUrl: media.coverImage.large,
                    title: media.title.userPreferred,
                    colorStr: media.coverImage.color,
                    isFavourite: media.isFavourite,
                    isAdult: media.isAdult,
                    favouriteBadge: const FavouriteBadge(hasBackground: true),
                    adultBadge: const AdultBadge(),
                    onTap: () => _handleTap(context, media.id),
                    onLongPress: () => _handleLongPress(context, media),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
