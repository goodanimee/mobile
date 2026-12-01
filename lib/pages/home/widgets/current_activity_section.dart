import 'dart:async';

import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/badges.dart';
import '../../../components/media_card.dart';
import '../../../components/section_title.dart';
import '../../../components/skeleton.dart';
import '../../../services/media_list_controller.dart';
import '../../../services/media_list_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/media_list_mutations.dart';

/// Horizontal carousel of the user's currently watching/reading and repeating entries.
class CurrentActivitySection extends StatefulWidget {
  /// Optional override list of entries used primarily for widget tests.
  final List<MediaListEntryWithMedia>? entriesOverride;

  /// Optional override callback for the `+1` quick-increment button.
  final Future<void> Function(MediaListEntryWithMedia entry)?
  onIncrementOverride;

  /// Optional override callback when a media card is tapped.
  final void Function(int mediaId)? onOpenMedia;

  /// Creates a current activity carousel section.
  const CurrentActivitySection({
    super.key,
    this.entriesOverride,
    this.onIncrementOverride,
    this.onOpenMedia,
  });

  @override
  State<CurrentActivitySection> createState() => _CurrentActivitySectionState();
}

class _CurrentActivitySectionState extends State<CurrentActivitySection> {
  final Set<int> _updatingMediaIds = <int>{};

  @override
  void initState() {
    super.initState();
    if (widget.entriesOverride == null) {
      MediaListController.anime.addListener(_onListsChanged);
      MediaListController.manga.addListener(_onListsChanged);
      _ensureListsLoaded();
    }
  }

  @override
  void didUpdateWidget(CurrentActivitySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entriesOverride != null && widget.entriesOverride == null) {
      MediaListController.anime.addListener(_onListsChanged);
      MediaListController.manga.addListener(_onListsChanged);
      _ensureListsLoaded();
    } else if (oldWidget.entriesOverride == null &&
        widget.entriesOverride != null) {
      MediaListController.anime.removeListener(_onListsChanged);
      MediaListController.manga.removeListener(_onListsChanged);
    }
  }

  @override
  void dispose() {
    if (widget.entriesOverride == null) {
      MediaListController.anime.removeListener(_onListsChanged);
      MediaListController.manga.removeListener(_onListsChanged);
    }
    super.dispose();
  }

  void _onListsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _ensureListsLoaded() {
    final anime = MediaListController.anime;
    if (anime.lists.isEmpty || anime.needsRefresh) {
      unawaited(anime.fetchLists().catchError((_) {}));
    }
    final manga = MediaListController.manga;
    if (manga.lists.isEmpty || manga.needsRefresh) {
      unawaited(manga.fetchLists().catchError((_) {}));
    }
  }

  List<MediaListEntryWithMedia> _resolveEntries() {
    if (widget.entriesOverride != null) {
      return _sortAndFilterEntries(widget.entriesOverride!);
    }

    final raw = <MediaListEntryWithMedia>[];
    for (final list in MediaListController.anime.lists) {
      if (list.isCustomList) continue;
      raw.addAll(list.entries);
    }
    for (final list in MediaListController.manga.lists) {
      if (list.isCustomList) continue;
      raw.addAll(list.entries);
    }
    return _sortAndFilterEntries(raw);
  }

  List<MediaListEntryWithMedia> _sortAndFilterEntries(
    List<MediaListEntryWithMedia> source,
  ) {
    final byMediaId = <int, MediaListEntryWithMedia>{};
    for (final entry in source) {
      final status = entry.status;
      if (status != MediaListStatus.current &&
          status != MediaListStatus.repeating) {
        continue;
      }
      byMediaId[entry.media.id] = entry;
    }

    final merged = byMediaId.values.toList()
      ..sort((a, b) {
        final aIsRepeating = a.status == MediaListStatus.repeating;
        final bIsRepeating = b.status == MediaListStatus.repeating;
        if (aIsRepeating != bIsRepeating) {
          return aIsRepeating ? 1 : -1;
        }
        final scoreCmp = b.score.compareTo(a.score);
        if (scoreCmp != 0) return scoreCmp;
        final titleA = a.media.title.userPreferred.toLowerCase();
        final titleB = b.media.title.userPreferred.toLowerCase();
        return titleA.compareTo(titleB);
      });
    return merged;
  }

  DateTime? _parseFuzzyDate(FuzzyDate? fuzzyDate) {
    if (fuzzyDate == null) return null;
    final y = fuzzyDate.year;
    final m = fuzzyDate.month;
    final d = fuzzyDate.day;
    if (y != null && m != null && d != null && y > 0 && m > 0 && d > 0) {
      return DateTime(y, m, d);
    }
    return null;
  }

  Future<void> _handleIncrement(MediaListEntryWithMedia entry) async {
    final mediaId = entry.media.id;
    if (_updatingMediaIds.contains(mediaId)) return;

    setState(() {
      _updatingMediaIds.add(mediaId);
    });

    try {
      if (widget.onIncrementOverride != null) {
        await widget.onIncrementOverride!(entry);
      } else {
        final updated = entry.incrementProgress();
        await MediaListService.saveEntry(
          mediaId: mediaId,
          progress: updated.progress,
          status: updated.status,
          startDate: _parseFuzzyDate(updated.startedAt),
          finishDate: _parseFuzzyDate(updated.completedAt),
          progressVolumes: updated.progressVolumes,
          repeat: updated.repeat,
        );
        await MediaListController.forType(
          entry.media.type,
        ).updateEntry(mediaId, MediaOptionsResult(entry: updated));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update progress: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingMediaIds.remove(mediaId);
        });
      }
    }
  }

  Future<void> _handleLongPress(MediaListEntryWithMedia entry) async {
    final result = await showMediaOptions(context, entry);
    if (result != null && mounted) {
      await MediaListController.forType(
        entry.media.type,
      ).updateEntry(entry.media.id, result);
    }
  }

  void _handleOpenMedia(int mediaId) {
    if (widget.onOpenMedia != null) {
      widget.onOpenMedia!(mediaId);
      return;
    }
    unawaited(AppNavigation.toMedia(context, mediaId));
  }

  @override
  Widget build(BuildContext context) {
    final entries = _resolveEntries();
    final isInitialLoading =
        widget.entriesOverride == null &&
        entries.isEmpty &&
        (MediaListController.anime.isLoading ||
            MediaListController.manga.isLoading);

    if (isInitialLoading) {
      return _buildLoadingSkeleton(context);
    }

    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final totalHeight = getResponsiveSize(context, 224);
    final itemWidth = getResponsiveSize(context, 134);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(title: 'Current Activity', bottomPadding: 12),
        ),
        SizedBox(
          height: totalHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: entries.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return SizedBox(
                width: itemWidth,
                child: _buildActivityCard(context, entry),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard(
    BuildContext context,
    MediaListEntryWithMedia entry,
  ) {
    final media = entry.media;
    final isManga = media.type.toUpperCase() == 'MANGA';
    final isRepeating = entry.status == MediaListStatus.repeating;
    final badgeText = isRepeating
        ? (isManga ? 'REREAD' : 'REWATCH')
        : (isManga ? 'MANGA' : 'ANIME');
    final totalCount = isManga ? media.chapters : media.episodes;
    final maxText = totalCount > 0 ? '$totalCount' : '?';
    final unitPrefix = isManga ? 'Ch' : 'Ep';
    final progressText = '$unitPrefix ${entry.progress} / $maxText';
    final isUpdating = _updatingMediaIds.contains(media.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaCard(
                imageUrl: media.coverImage.large,
                title: media.title.userPreferred,
                colorStr: media.coverImage.color,
                isFavourite: media.isFavourite,
                isAdult: media.isAdult,
                favouriteBadge: const FavouriteBadge(hasBackground: true),
                adultBadge: const AdultBadge(),
                onTap: () => _handleOpenMedia(media.id),
                onLongPress: () => _handleLongPress(entry),
              ),
              Positioned(
                top: 6,
                left: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: surfaceBackgroundDeep,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: cardBorderColor),
                    ),
                    child: Text(
                      badgeText,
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
        ),
        const SizedBox(height: 6),
        Container(
          height: getResponsiveSize(context, 32),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: hoverBgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  progressText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: fontMini(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              MouseRegion(
                cursor: isUpdating
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: isUpdating ? null : () => _handleIncrement(entry),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: paletteBlue.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: paletteBlue),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.8,
                              color: textPrimary,
                            ),
                          )
                        : Text(
                            '+1',
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: fontMini(context),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    final totalHeight = getResponsiveSize(context, 224);
    final itemWidth = getResponsiveSize(context, 134);

    return SkeletonShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SkeletonBox(width: 140, height: 20),
          ),
          SizedBox(
            height: totalHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 4,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return SkeletonBox(
                  width: itemWidth,
                  height: totalHeight,
                  borderRadius: 12,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
