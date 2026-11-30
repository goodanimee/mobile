import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../components/badges.dart';
import '../../../components/media_card.dart';
import '../../../components/section_title.dart';
import '../../../models/home_discovery.dart';
import '../../../models/media_min.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';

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

  /// Creates a standard media carousel section.
  const DiscoveryCarouselSection({
    super.key,
    required this.title,
    required this.items,
    this.onOpenMedia,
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
  }) : items = const <MediaMin>[],
       airingItems = items,
       isAiringMode = true;

  void _handleTap(BuildContext context, int mediaId) {
    if (onOpenMedia != null) {
      onOpenMedia!(mediaId);
      return;
    }
    unawaited(AppNavigation.toMedia(context, mediaId));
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
    final count = isAiringMode ? airingItems.length : items.length;
    if (count == 0) {
      return const SizedBox.shrink();
    }

    final cardWidth = getResponsiveSize(context, 126);
    final cardHeight = getResponsiveSize(context, 184);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(title: title, bottomPadding: 12),
        ),
        SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: count,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (isAiringMode) {
                final airingItem = airingItems[index];
                final media = airingItem.media;
                final countdown = _formatCountdown(airingItem, nowEpochSeconds);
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
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
