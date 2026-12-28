import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/app_settings_service.dart';
import '../../../services/floating_notification_service.dart';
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

  /// Creates the mutable state for [CurrentActivitySection].
  @override
  State<CurrentActivitySection> createState() => _CurrentActivitySectionState();
}

class _CurrentActivitySectionState extends State<CurrentActivitySection> {
  final Set<int> _updatingMediaIds = <int>{};
  List<MediaList>? _lastAnimeLists;
  List<MediaList>? _lastMangaLists;
  List<MediaListEntryWithMedia>? _lastEntriesOverride;
  TitleLanguage? _lastTitleLanguage;
  List<MediaListEntryWithMedia> _cachedEntries = const [];

  /// Subscribes to media list controllers and triggers initial list loading.
  @override
  void initState() {
    super.initState();
    if (widget.entriesOverride == null) {
      MediaListController.anime.addListener(_onListsChanged);
      MediaListController.manga.addListener(_onListsChanged);
      _ensureListsLoaded();
    }
  }

  /// Updates media list listeners when [entriesOverride] changes.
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

  /// Removes media list controller listeners.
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
    final titleLanguage = AppSettingsService.titleLanguage.value;
    if (widget.entriesOverride != null) {
      if (identical(_lastEntriesOverride, widget.entriesOverride) &&
          _lastTitleLanguage == titleLanguage) {
        return _cachedEntries;
      }
      _lastEntriesOverride = widget.entriesOverride;
      _lastAnimeLists = null;
      _lastMangaLists = null;
      _lastTitleLanguage = titleLanguage;
      _cachedEntries = _sortAndFilterEntries(widget.entriesOverride!);
      return _cachedEntries;
    }

    final animeLists = MediaListController.anime.lists;
    final mangaLists = MediaListController.manga.lists;
    if (_lastEntriesOverride == null &&
        identical(_lastAnimeLists, animeLists) &&
        identical(_lastMangaLists, mangaLists) &&
        _lastTitleLanguage == titleLanguage) {
      return _cachedEntries;
    }

    final raw = <MediaListEntryWithMedia>[];
    for (final list in animeLists) {
      if (list.isCustomList) continue;
      raw.addAll(list.entries);
    }
    for (final list in mangaLists) {
      if (list.isCustomList) continue;
      raw.addAll(list.entries);
    }
    _lastEntriesOverride = null;
    _lastAnimeLists = animeLists;
    _lastMangaLists = mangaLists;
    _lastTitleLanguage = titleLanguage;
    _cachedEntries = _sortAndFilterEntries(raw);
    return _cachedEntries;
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
        final updatedCmp = b.updatedAt.compareTo(a.updatedAt);
        if (updatedCmp != 0) return updatedCmp;
        final aIsRepeating = a.status == MediaListStatus.repeating;
        final bIsRepeating = b.status == MediaListStatus.repeating;
        if (aIsRepeating != bIsRepeating) {
          return aIsRepeating ? 1 : -1;
        }
        final scoreCmp = b.score.compareTo(a.score);
        if (scoreCmp != 0) return scoreCmp;
        final titleA = a.media.title.displayTitle.toLowerCase();
        final titleB = b.media.title.displayTitle.toLowerCase();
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
        final saved = await MediaListService.saveEntry(
          mediaId: mediaId,
          progress: updated.progress,
          status: updated.status,
          startDate: _parseFuzzyDate(updated.startedAt),
          finishDate: _parseFuzzyDate(updated.completedAt),
          progressVolumes: updated.progressVolumes,
          repeat: updated.repeat,
        );
        final reconciled = updated.copyWith(
          id: saved.id > 0 ? saved.id : updated.id,
          updatedAt: saved.updatedAt > 0
              ? saved.updatedAt
              : DateTime.now().millisecondsSinceEpoch ~/ 1000,
        );
        await MediaListController.forType(
          entry.media.type,
        ).updateEntry(mediaId, MediaOptionsResult(entry: reconciled));
      }
    } catch (e) {
      if (mounted) {
        AppNavigation.showToast(
          'Failed to update progress: $e',
          tone: FloatingToastTone.error,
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

  /// Builds the current activity carousel section.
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

    final cardSize = continueCardSize(context);
    final totalHeight = cardSize.height;
    final itemWidth = cardSize.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
          child: SectionTitle(title: 'Continue', bottomPadding: 12),
        ),
        SizedBox(
          height: totalHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: kPageHorizontalPadding,
            ),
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
                title: media.title.displayTitle,
                colorStr: media.coverImage.color,
                isFavourite: media.isFavourite,
                isAdult: media.isAdult,
                onTap: () => _handleOpenMedia(media.id),
                onLongPress: () => _handleLongPress(entry),
              ),
              Positioned(
                top: 6,
                left: 6,
                right: media.isFavourite ? 34 : 6,
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment.topLeft,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: fontMini(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: kContinueProgressGap),
        Container(
          constraints: BoxConstraints(
            minHeight: continueProgressBarHeight(context),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: hoverBgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    progressText,
                    maxLines: 1,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: fontMini(context),
                      fontWeight: FontWeight.w600,
                    ),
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
                      horizontal: 6,
                      vertical: 2,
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
    final cardSize = continueCardSize(context);
    final totalHeight = cardSize.height;
    final itemWidth = cardSize.width;

    return SkeletonShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              kPageHorizontalPadding,
              0,
              kPageHorizontalPadding,
              12,
            ),
            child: SkeletonBox(width: 140, height: 20),
          ),
          SizedBox(
            height: totalHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: kPageHorizontalPadding,
              ),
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
