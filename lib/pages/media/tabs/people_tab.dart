import 'dart:async';
import 'dart:math' as math;

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/paged_list_controller.dart';

/// Tab combining characters and production staff carousels
class MediaPeopleTab extends StatefulWidget {
  /// The ID of the media
  final int mediaId;

  /// Initial characters data
  final CharacterConnection? initialCharacters;

  /// Initial staff data
  final StaffConnection? initialStaff;

  /// Creates a people tab
  const MediaPeopleTab({
    super.key,
    required this.mediaId,
    this.initialCharacters,
    this.initialStaff,
  });

  /// Creates the mutable state for [MediaPeopleTab].
  @override
  State<MediaPeopleTab> createState() => _MediaPeopleTabState();
}

class _MediaPeopleTabState extends State<MediaPeopleTab> {
  late final PagedListController<CharacterEdge> _charactersController;
  late final PagedListController<StaffEdge> _staffController;

  @override
  void initState() {
    super.initState();
    _charactersController = PagedListController<CharacterEdge>(
      initialItems: widget.initialCharacters?.edges ?? const [],
      initialHasNextPage:
          widget.initialCharacters?.pageInfo.hasNextPage ?? false,
      initialIsLoading: widget.initialCharacters == null,
    )..addListener(_onControllerChanged);

    _staffController = PagedListController<StaffEdge>(
      initialItems: widget.initialStaff?.edges ?? const [],
      initialHasNextPage: widget.initialStaff?.pageInfo.hasNextPage ?? false,
      initialIsLoading: widget.initialStaff == null,
    )..addListener(_onControllerChanged);

    if (widget.initialCharacters == null) {
      unawaited(_fetchCharacters());
    }
    if (widget.initialStaff == null) {
      unawaited(_fetchStaff());
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _charactersController.removeListener(_onControllerChanged);
    _staffController.removeListener(_onControllerChanged);
    _charactersController.dispose();
    _staffController.dispose();
    super.dispose();
  }

  Future<void> _fetchCharacters() {
    return _charactersController.loadFirstPage(
      retryOnRateLimit: false,
      fetch: (_) async {
        final connection = await MediaService.getCharacters(widget.mediaId, 1);
        return PagedResult(
          items: connection.edges,
          currentPage: 1,
          hasNextPage: connection.pageInfo.hasNextPage,
        );
      },
    );
  }

  Future<void> _loadMoreCharacters() {
    return _charactersController.loadMore(
      fetch: (nextPage, _) async {
        final connection = await MediaService.getCharacters(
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

  Future<void> _fetchStaff() {
    return _staffController.loadFirstPage(
      retryOnRateLimit: false,
      fetch: (_) async {
        final connection = await MediaService.getStaff(widget.mediaId, 1);
        return PagedResult(
          items: connection.edges,
          currentPage: 1,
          hasNextPage: connection.pageInfo.hasNextPage,
        );
      },
    );
  }

  Future<void> _loadMoreStaff() {
    return _staffController.loadMore(
      fetch: (nextPage, _) async {
        final connection = await MediaService.getStaff(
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

  /// Builds the media people tab.
  @override
  Widget build(BuildContext context) {
    final characters = _charactersController.items;
    final staff = _staffController.items;
    final hasCharacters = characters.isNotEmpty;
    final hasStaff = staff.isNotEmpty;
    final isFetchingAny =
        _charactersController.isLoading ||
        _charactersController.isLoadingMore ||
        _staffController.isLoading ||
        _staffController.isLoadingMore;

    if (!hasCharacters && !hasStaff && !isFetchingAny) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.users,
                size: 48,
                color: textHint.withValues(alpha: 0.33),
              ),
              const SizedBox(height: 16),
              Text(
                'No characters or staff found',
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
    final charactersCardWidth = entityCarouselCardWidth(
      context,
      availableWidth,
      hasMultiCols: characters.length > 2,
    );
    final staffCardWidth = entityCarouselCardWidth(
      context,
      availableWidth,
      hasMultiCols: staff.length > 2,
    );
    final rowHeight = EntityCard.preferredHeight(context);
    final carouselHeight = rowHeight * 2 + 12.0;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasCharacters) ...[
          Section(
            title: 'Characters & Cast',
            topSpacing: 0,
            children: [
              TwoRowHorizontalCarousel<CharacterEdge>(
                items: characters,
                height: carouselHeight,
                cardWidth: charactersCardWidth,
                hasMore: _charactersController.hasNextPage,
                isLoadingMore: _charactersController.isLoadingMore,
                onLoadMore: _loadMoreCharacters,
                itemBuilder: (context, edge, index) {
                  final node = edge.node;
                  final displayName = node?.name?.displayName ?? edge.name;
                  final secondaryName = node?.name?.secondaryName;
                  final role = edge.role;
                  final charImageUrl = node?.image?.large ?? '';

                  return EntityCard(
                    imageUrl: charImageUrl,
                    name: displayName,
                    nativeName: secondaryName,
                    subtitle: role,
                    onTap: node != null
                        ? () => AppNavigation.toCharacter(
                            context,
                            character: node,
                          )
                        : null,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (hasStaff) ...[
          Section(
            title: 'Production Staff',
            topSpacing: hasCharacters ? 8 : 0,
            children: [
              TwoRowHorizontalCarousel<StaffEdge>(
                items: staff,
                height: carouselHeight,
                cardWidth: staffCardWidth,
                hasMore: _staffController.hasNextPage,
                isLoadingMore: _staffController.isLoadingMore,
                onLoadMore: _loadMoreStaff,
                itemBuilder: (context, edge, index) {
                  final node = edge.node;
                  final displayName = node?.name?.displayName ?? '';
                  final secondaryName = node?.name?.secondaryName;
                  final role = edge.role.isNotEmpty
                      ? edge.role
                      : 'Unknown Role';
                  final imageUrl = node?.image?.large ?? '';

                  return EntityCard(
                    imageUrl: imageUrl,
                    name: displayName,
                    nativeName: secondaryName,
                    subtitle: role,
                    onTap: node != null
                        ? () => AppNavigation.toStaff(context, node)
                        : null,
                  );
                },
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
}
