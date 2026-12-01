import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../components/loading_indicator.dart';
import '../../../components/paged_scroll_listener.dart';
import '../../../components/relation_card.dart';
import '../../../components/section.dart';
import '../../../models/media_edge.dart';
import '../../../models/media_recommendation.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/utils.dart';

/// Tab displaying related and recommended media
class MediaRelationsTab extends StatefulWidget {
  /// The ID of the media
  final int mediaId;

  /// Initial data for relations
  final MediaConnection? relationsData;

  /// Initial data for recommendations
  final RecommendationConnection? initialRecommendations;

  /// Whether this tab is nested within another scroll view
  final bool isNested;

  /// Creates a relations tab
  const MediaRelationsTab({
    super.key,
    required this.mediaId,
    this.relationsData,
    this.initialRecommendations,
    this.isNested = false,
  });

  @override
  State<MediaRelationsTab> createState() => _MediaRelationsTabState();
}

class _MediaRelationsTabState extends State<MediaRelationsTab> {
  final List<RecommendationEdge> _recommendations = [];
  int _recommendationPage = 1;
  bool _hasNextRecommendationPage = false;
  bool _isFetchingMore = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialRecommendations != null) {
      _recommendations.addAll(widget.initialRecommendations!.edges);
      _hasNextRecommendationPage =
          widget.initialRecommendations!.pageInfo.hasNextPage;
    }
  }

  /// Loads more recommendations from the backend
  Future<void> _loadMoreRecommendations() async {
    if (_isFetchingMore || !_hasNextRecommendationPage) return;

    setState(() => _isFetchingMore = true);

    try {
      final connection = await MediaService.getRecommendations(
        widget.mediaId,
        _recommendationPage + 1,
      );

      if (mounted) {
        setState(() {
          _recommendations.addAll(connection.edges);
          _recommendationPage++;
          _hasNextRecommendationPage = connection.pageInfo.hasNextPage;
          _isFetchingMore = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMore = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (e) {
      if (mounted) setState(() => _isFetchingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final relationEdges = widget.relationsData?.edges ?? [];
    final hasRelations = relationEdges.isNotEmpty;
    final hasRecommendations = _recommendations.isNotEmpty;

    if (!hasRelations && !hasRecommendations) {
      final emptyContent = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.network,
                size: 48,
                color: textHint.withValues(alpha: 0.33),
              ),
              const SizedBox(height: 16),
              const Text(
                'No relations or recommendations found',
                style: TextStyle(color: textMuted, fontSize: 15),
              ),
            ],
          ),
        ),
      );

      if (widget.isNested) return emptyContent;
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: emptyContent,
      );
    }

    const cardWidth = 320.0;
    const carouselHeight = 245.0;
    const spacing = 12.0;
    final rowHeight = (carouselHeight - spacing) / 2;
    final childAspectRatio = rowHeight / cardWidth;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasRelations) ...[
          Section(
            title: 'Relations',
            topSpacing: 0,
            children: [
              SizedBox(
                height: carouselHeight,
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.horizontal,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: childAspectRatio,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                  ),
                  itemCount: relationEdges.length,
                  itemBuilder: (context, index) {
                    final edge = relationEdges[index];
                    final node = edge.node;
                    final title = node?.title;

                    final name = title != null && title.english.isNotEmpty
                        ? title.english
                        : title != null && title.romaji.isNotEmpty
                        ? title.romaji
                        : title != null && title.userPreferred.isNotEmpty
                        ? title.userPreferred
                        : 'Unknown';
                    final nativeName = title?.native ?? '';
                    final format = node?.format.replaceAll('_', ' ') ?? '';
                    final relation = StringUtils.capitalize(
                      edge.relationType.replaceAll('_', ' '),
                    );
                    final imageUrl = node?.coverImage.large ?? '';
                    final colorHex = node?.coverImage.color;
                    final color = ColorUtils.fromHex(
                      colorHex,
                      fallback: Colors.transparent,
                    );

                    return RelationCard(
                      imageUrl: imageUrl,
                      title: name,
                      nativeTitle: nativeName,
                      subtitle: '$format \u00B7 $relation',
                      color: color != Colors.transparent ? color : null,
                      trailing: Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: textHint,
                      ),
                      onTap: node != null
                          ? () => AppNavigation.toMedia(context, node.id)
                          : null,
                      onLongPress: node != null
                          ? () => unawaited(
                              showMediaOptionsForMedia(context, node),
                            )
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (hasRecommendations) ...[
          Section(
            title: 'Recommendations',
            topSpacing: hasRelations ? 8 : 0,
            children: [
              SizedBox(
                height: carouselHeight,
                child: PagedScrollListener(
                  onLoadMore: _loadMoreRecommendations,
                  hasMore: _hasNextRecommendationPage,
                  isLoading: _isFetchingMore,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount:
                        ((_recommendations.length / 2).ceil()) +
                        (_isFetchingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == (_recommendations.length / 2).ceil()) {
                        return const Padding(
                          padding: EdgeInsets.only(left: 16, right: 16),
                          child: Center(
                            child: AppLoadingIndicator(topPadding: 0),
                          ),
                        );
                      }

                      final firstIdx = index * 2;
                      final secondIdx = firstIdx + 1;

                      return Padding(
                        padding: EdgeInsets.only(
                          right:
                              index ==
                                  ((_recommendations.length / 2).ceil()) - 1
                              ? 0
                              : spacing,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: Column(
                            children: [
                              SizedBox(
                                height: rowHeight,
                                child: _buildRecommendationCard(firstIdx),
                              ),
                              if (secondIdx < _recommendations.length) ...[
                                SizedBox(height: spacing),
                                SizedBox(
                                  height: rowHeight,
                                  child: _buildRecommendationCard(secondIdx),
                                ),
                              ] else ...[
                                const Spacer(),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    if (widget.isNested) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: content,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: content,
    );
  }

  /// Builds an individual recommendation card
  Widget _buildRecommendationCard(int index) {
    if (index >= _recommendations.length) return const SizedBox.shrink();

    final edge = _recommendations[index];
    final node = edge.node;
    final media = node.mediaRecommendation;
    final title = media?.title;

    final name = title != null && title.english.isNotEmpty
        ? title.english
        : title != null && title.romaji.isNotEmpty
        ? title.romaji
        : title != null && title.userPreferred.isNotEmpty
        ? title.userPreferred
        : 'Unknown';
    final nativeName = title?.native ?? '';
    final format = media?.format.replaceAll('_', ' ') ?? '';
    final rating = node.rating.toString();
    final imageUrl = media?.coverImage.large ?? '';
    final colorHex = media?.coverImage.color;
    final color = ColorUtils.fromHex(colorHex, fallback: Colors.transparent);

    return RelationCard(
      imageUrl: imageUrl,
      title: name,
      nativeTitle: nativeName,
      subtitle: '$format \u00B7 $rating',
      subtitleIcon: Icon(LucideIcons.thumbsUp, size: 12, color: textSecondary),
      color: color != Colors.transparent ? color : null,
      trailing: Icon(LucideIcons.chevronRight, size: 16, color: textHint),
      onTap: media != null
          ? () => AppNavigation.toMedia(context, media.id)
          : null,
      onLongPress: media != null
          ? () => unawaited(showMediaOptionsForMedia(context, media))
          : null,
    );
  }
}
