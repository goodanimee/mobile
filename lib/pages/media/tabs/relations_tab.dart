import 'dart:async';
import 'dart:math' as math;

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/app_settings_service.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/paged_list_controller.dart';
import '../../../utils/utils.dart';

/// Tab displaying related and recommended media
class MediaRelationsTab extends StatefulWidget {
  /// The ID of the media
  final int mediaId;

  /// Initial data for relations
  final MediaConnection? relationsData;

  /// Initial data for recommendations
  final RecommendationConnection? initialRecommendations;

  /// Whether the parent media entry is 18+ adult content.
  final bool isParentMediaAdult;

  /// Creates a relations tab
  const MediaRelationsTab({
    super.key,
    required this.mediaId,
    this.relationsData,
    this.initialRecommendations,
    this.isParentMediaAdult = false,
  });

  /// Creates the mutable state for [MediaRelationsTab].
  @override
  State<MediaRelationsTab> createState() => _MediaRelationsTabState();
}

class _MediaRelationsTabState extends State<MediaRelationsTab> {
  late final PagedListController<RecommendationEdge> _recommendationsController;

  @override
  void initState() {
    super.initState();
    AppSettingsService.displayAdultContent.addListener(
      _onDisplayAdultContentChanged,
    );
    _recommendationsController = PagedListController<RecommendationEdge>(
      initialItems: widget.initialRecommendations?.edges ?? const [],
      initialHasNextPage:
          widget.initialRecommendations?.pageInfo.hasNextPage ?? false,
      initialIsLoading: false,
    )..addListener(_onControllerChanged);
  }

  void _onDisplayAdultContentChanged() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppSettingsService.displayAdultContent.removeListener(
      _onDisplayAdultContentChanged,
    );
    _recommendationsController.removeListener(_onControllerChanged);
    _recommendationsController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreRecommendations() {
    return _recommendationsController.loadMore(
      fetch: (nextPage, _) async {
        final connection = await MediaService.getRecommendations(
          widget.mediaId,
          nextPage,
        );
        return PagedResult(
          items: connection.edges,
          currentPage: connection.pageInfo.currentPage > 0
              ? connection.pageInfo.currentPage
              : nextPage,
          hasNextPage: connection.pageInfo.hasNextPage,
        );
      },
    );
  }

  /// Builds the relations and recommendations tab.
  @override
  Widget build(BuildContext context) {
    final showAdult =
        AppSettingsService.displayAdultContent.value ||
        widget.isParentMediaAdult;
    final rawRelations = widget.relationsData?.edges ?? [];
    final relationEdges = showAdult
        ? rawRelations
        : rawRelations.where((edge) => edge.node?.isAdult != true).toList();
    final rawRecommendations = _recommendationsController.items;
    final recommendations = showAdult
        ? rawRecommendations
        : rawRecommendations
              .where((edge) => edge.node.mediaRecommendation?.isAdult != true)
              .toList();
    final hasRelations = relationEdges.isNotEmpty;
    final hasRecommendations = recommendations.isNotEmpty;

    if (!hasRelations && !hasRecommendations) {
      return Center(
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
              Text(
                'No relations or recommendations found',
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontMedium(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final availableWidth = math.max(
      0.0,
      screenWidth - kPageHorizontalPadding * 2,
    );
    final relationsCardWidth = relationCarouselCardWidth(
      context,
      availableWidth,
      hasMultiCols: relationEdges.length > 2,
    );
    final recommendationsCardWidth = relationCarouselCardWidth(
      context,
      availableWidth,
      hasMultiCols: recommendations.length > 2,
    );
    final rowHeight = horizontalMediaCardHeight(context);
    final carouselHeight = rowHeight * 2 + 12.0;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasRelations) ...[
          Section(
            title: 'Relations',
            topSpacing: 0,
            children: [
              TwoRowHorizontalCarousel<MediaEdge>(
                items: relationEdges,
                height: carouselHeight,
                cardWidth: relationsCardWidth,
                itemBuilder: (context, edge, index) {
                  final node = edge.node;
                  final title = node?.title;
                  final format = node?.format.replaceAll('_', ' ') ?? '';
                  final relation = StringUtils.capitalize(
                    edge.relationType.replaceAll('_', ' '),
                  );

                  return RelationCard(
                    imageUrl: node?.coverImage.preferredUrl ?? '',
                    title: title?.displayTitle ?? 'Unknown',
                    nativeTitle: title?.secondaryTitle,
                    subtitle: '$format \u00B7 $relation',
                    color: ColorUtils.tryFromHex(node?.coverImage.color),
                    trailing: const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: textHint,
                    ),
                    onTap: node != null
                        ? () => AppNavigation.toMedia(context, node.id)
                        : null,
                    onLongPress: node != null
                        ? () =>
                              unawaited(showMediaOptionsForMedia(context, node))
                        : null,
                  );
                },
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
              TwoRowHorizontalCarousel<RecommendationEdge>(
                items: recommendations,
                height: carouselHeight,
                cardWidth: recommendationsCardWidth,
                hasMore: _recommendationsController.hasNextPage,
                isLoadingMore: _recommendationsController.isLoadingMore,
                onLoadMore: _loadMoreRecommendations,
                itemBuilder: (context, edge, index) =>
                    _buildRecommendationCard(edge),
              ),
            ],
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      child: content,
    );
  }

  /// Builds an individual recommendation card
  Widget _buildRecommendationCard(RecommendationEdge edge) {
    final node = edge.node;
    final media = node.mediaRecommendation;
    final title = media?.title;

    final format = media?.format.replaceAll('_', ' ') ?? '';
    final rating = node.rating.toString();

    return RelationCard(
      imageUrl: media?.coverImage.preferredUrl ?? '',
      title: title?.displayTitle ?? 'Unknown',
      nativeTitle: title?.secondaryTitle,
      subtitle: '$format \u00B7 $rating',
      subtitleIcon: const Icon(
        LucideIcons.thumbsUp,
        size: 12,
        color: textSecondary,
      ),
      color: ColorUtils.tryFromHex(media?.coverImage.color),
      trailing: const Icon(LucideIcons.chevronRight, size: 16, color: textHint),
      onTap: media != null
          ? () => AppNavigation.toMedia(context, media.id)
          : null,
      onLongPress: media != null
          ? () => unawaited(showMediaOptionsForMedia(context, media))
          : null,
    );
  }
}
