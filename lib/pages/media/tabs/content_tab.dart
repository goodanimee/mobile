import 'package:cached_network_image/cached_network_image.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../theme/theme.dart';

/// A tab displaying trailers and streaming episodes for a media item
class MediaContentTab extends StatelessWidget {
  static final RegExp _episodeNumberPattern = RegExp(r'Episode\s+(\d+)');

  /// The media data
  final Media media;

  /// Creates a media tab
  const MediaContentTab({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final trailer = media.trailer;
    final hasYoutubeTrailer =
        trailer != null &&
        trailer.site.toLowerCase() == 'youtube' &&
        trailer.id.isNotEmpty;

    String trailerThumbnail = trailer?.thumbnail ?? '';
    if (trailerThumbnail.isEmpty && hasYoutubeTrailer) {
      final id = trailer.id;
      trailerThumbnail = 'https://img.youtube.com/vi/$id/hqdefault.jpg';
    }

    final captionFontSize = fontCaption(context);
    final scaledCaption = MediaQuery.textScalerOf(
      context,
    ).scale(captionFontSize);
    final episodeRailHeight = 112.5 + 8 + (scaledCaption * 1.4 * 2) + 8;

    final rawEpisodes = media.streamingEpisodes;

    int getEpNum(StreamingEpisode ep) {
      final title = ep.title;
      final match = _episodeNumberPattern.firstMatch(title);
      if (match != null) {
        return int.tryParse(match.group(1)!) ?? 0;
      }
      return 0;
    }

    final allEpisodes = List<StreamingEpisode>.from(rawEpisodes)
      ..sort((a, b) => getEpNum(a).compareTo(getEpNum(b)));

    final mediaListEntry = media.mediaListEntry;
    final progress = mediaListEntry?.progress ?? 0;
    final epCount = media.episodes;

    final watchedEpisodes = <StreamingEpisode>[];
    final continueWatching = <StreamingEpisode>[];

    for (final ep in allEpisodes) {
      final epNum = getEpNum(ep);
      if (epNum > 0 && epNum <= progress) {
        watchedEpisodes.add(ep);
      } else {
        continueWatching.add(ep);
      }
    }

    watchedEpisodes.sort((a, b) => getEpNum(b).compareTo(getEpNum(a)));
    continueWatching.sort((a, b) => getEpNum(a).compareTo(getEpNum(b)));

    final bool showSplitView =
        progress > 0 && progress < epCount && continueWatching.isNotEmpty;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasYoutubeTrailer) ...[
          const SectionTitle(title: 'Trailer', bottomPadding: 12),
          GestureDetector(
            onTap: () async {
              final url = 'https://www.youtube.com/watch?v=${trailer.id}';
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: trailerThumbnail,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      memCacheWidth:
                          (MediaQuery.sizeOf(context).width *
                                  MediaQuery.devicePixelRatioOf(context))
                              .round()
                              .clamp(1, 1200),
                      placeholder: (context, url) =>
                          Container(color: textPrimary.withValues(alpha: 0.05)),
                      errorWidget: (context, url, error) => Container(
                        color: textPrimary.withValues(alpha: 0.05),
                        child: Icon(
                          LucideIcons.circleAlert,
                          color: textPrimary.withValues(alpha: 0.24),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 68,
                    height: 48,
                    decoration: BoxDecoration(
                      color: brandYouTube.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor.withValues(alpha: 0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      LucideIcons.play,
                      color: textPrimary,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (showSplitView) ...[
          const SectionTitle(title: 'Continue Watching', bottomPadding: 12),
          SizedBox(
            height: episodeRailHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: continueWatching.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _buildEpisodeCard(
                context,
                continueWatching[index],
                index,
                isWatched: false,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (watchedEpisodes.isNotEmpty) ...[
            const SectionTitle(title: 'Watched Episodes', bottomPadding: 12),
            SizedBox(
              height: episodeRailHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: watchedEpisodes.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) => _buildEpisodeCard(
                  context,
                  watchedEpisodes[index],
                  index,
                  isWatched: true,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ] else if (allEpisodes.isNotEmpty) ...[
          const SectionTitle(title: 'All Episodes', bottomPadding: 12),
          SizedBox(
            height: episodeRailHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: allEpisodes.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _buildEpisodeCard(
                context,
                allEpisodes[index],
                index,
                isWatched: false,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (!hasYoutubeTrailer && allEpisodes.isEmpty)
          const AppErrorView(message: 'No content available'),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 24),
      child: content,
    );
  }

  Widget _buildEpisodeCard(
    BuildContext context,
    StreamingEpisode ep,
    int index, {
    required bool isWatched,
  }) {
    final epTitle = ep.title.isNotEmpty ? ep.title : 'Episode ${index + 1}';
    final epThumb = ep.thumbnail;
    final epUrl = ep.url;

    return GestureDetector(
      onTap: () async {
        if (epUrl.isNotEmpty) {
          final uri = Uri.tryParse(epUrl);
          if (uri != null &&
              (uri.scheme == 'http' || uri.scheme == 'https') &&
              await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      },
      child: SizedBox(
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AppNetworkImage(
                    imageUrl: epThumb,
                    borderRadius: BorderRadius.circular(12),
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: brandCrunchyroll.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(
                      isWatched ? LucideIcons.rotateCcw : LucideIcons.play,
                      color: textPrimary,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              epTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textPrimary,
                fontSize: fontCaption(context),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
