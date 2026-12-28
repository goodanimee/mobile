import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/floating_notification_service.dart';
import '../../services/media_list_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/app_options.dart';
import '../../utils/media_list_mutations.dart';
import '../../utils/utils.dart';
import 'relation_card.dart';

/// Builds a badge showing repeat count
Widget _buildRepeatBadge(int repeat) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: const BoxDecoration(
      color: surfaceBackground,
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(LucideIcons.rotateCcw, size: 14, color: textSecondary),
        const SizedBox(width: 4),
        Text(
          repeat.toString(),
          style: const TextStyle(
            color: textPrimary,
            fontSize: fontSizeSmall,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// Builds a badge showing progress and status
Widget _buildProgressBadge(
  MediaListStatus? status,
  int progress,
  dynamic maximum,
  String type,
) {
  const badgeDecoration = BoxDecoration(
    color: surfaceBackground,
    borderRadius: BorderRadius.all(Radius.circular(6)),
  );
  const badgePadding = EdgeInsets.symmetric(horizontal: 6, vertical: 2);
  const labelStyle = TextStyle(
    color: textPrimary,
    fontSize: fontSizeSmall,
    fontWeight: FontWeight.w600,
  );

  if (status == MediaListStatus.planning) {
    return Container(
      padding: badgePadding,
      decoration: badgeDecoration,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.timer, size: 14, color: textSecondary),
          const SizedBox(width: 4),
          Text(
            type == 'ANIME'
                ? '$maximum ${maximum is int ? StringUtils.pluralize(maximum, 'ep', 'eps') : 'eps'}'
                : '$maximum ${maximum is int ? StringUtils.pluralize(maximum, 'ch', 'chs') : 'chs'}',
            style: labelStyle,
          ),
        ],
      ),
    );
  }

  final icon = switch (status) {
    MediaListStatus.completed => LucideIcons.badgeCheck,
    MediaListStatus.paused => LucideIcons.circlePause,
    MediaListStatus.dropped => LucideIcons.ban,
    _ => type == 'ANIME' ? LucideIcons.playCircle : LucideIcons.bookOpenText,
  };

  return Container(
    padding: badgePadding,
    decoration: badgeDecoration,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: textSecondary),
        const SizedBox(width: 4),
        Text('$progress / $maximum', style: labelStyle),
      ],
    ),
  );
}

/// Builds a button to increment progress
Widget _buildPlayButton({
  VoidCallback? onTap,
  bool isLoading = false,
  bool isManga = false,
}) {
  return GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: 55,
      height: 55,
      decoration: const BoxDecoration(
        color: surfaceBackground,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Center(
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: textSecondary,
                  strokeWidth: 2,
                ),
              )
            : Icon(
                isManga ? LucideIcons.bookMarked : LucideIcons.play,
                size: 28,
                color: textSecondary,
              ),
      ),
    ),
  );
}

/// A card widget displaying an media entry in a list
class MediaListCard extends StatefulWidget {
  /// The media list entry data
  final MediaListEntryWithMedia entry;

  /// Callback when the entry is updated
  final void Function(int mediaId, MediaOptionsResult result)? onEntryUpdated;

  /// Callback for long press
  final VoidCallback? onLongPress;

  /// Callback for tap
  final VoidCallback? onTap;

  /// Creates an anime list card
  const MediaListCard({
    super.key,
    required this.entry,
    this.onEntryUpdated,
    this.onLongPress,
    this.onTap,
  });

  /// Returns the scaled card height for [MediaListCard] at the active text scale.
  static double preferredHeight(BuildContext context) =>
      horizontalMediaCardHeight(context);

  /// Creates the mutable state for [MediaListCard].
  @override
  State<MediaListCard> createState() => _MediaListCardState();
}

/// State for MediaListCard
class _MediaListCardState extends State<MediaListCard> {
  late int _progress;
  late MediaListStatus? _status;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _progress = widget.entry.progress;
    _status = widget.entry.status;
  }

  /// Updates state when widget properties change.
  @override
  void didUpdateWidget(MediaListCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry != widget.entry) {
      _progress = widget.entry.progress;
      _status = widget.entry.status;
    }
  }

  /// Increments the progress of the anime entry
  Future<void> _incrementProgress() async {
    if (_isUpdating) return;

    final mediaId = widget.entry.media.id;
    final updatedEntry = widget.entry.incrementProgress();

    setState(() {
      _progress = updatedEntry.progress;
      _status = updatedEntry.status;
      _isUpdating = true;
    });

    try {
      final saved = await MediaListService.saveEntry(
        mediaId: mediaId,
        progress: updatedEntry.progress,
        status: updatedEntry.status,
        startDate: updatedEntry.startedAt?.toDateTime(),
        finishDate: updatedEntry.completedAt?.toDateTime(),
        progressVolumes: updatedEntry.progressVolumes,
        repeat: updatedEntry.repeat,
      );
      final reconciled = updatedEntry.copyWith(
        id: saved.id > 0 ? saved.id : updatedEntry.id,
        updatedAt: saved.updatedAt > 0
            ? saved.updatedAt
            : DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      widget.onEntryUpdated?.call(
        mediaId,
        MediaOptionsResult(entry: reconciled),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _progress = widget.entry.progress;
        _status = widget.entry.status;
      });
      AppNavigation.showToast(
        'Failed to update progress: $e',
        tone: FloatingToastTone.error,
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  /// Builds the media list entry card.
  @override
  Widget build(BuildContext context) {
    final title = widget.entry.media.title.displayTitle;
    final coverImage = widget.entry.media.coverImage.preferredUrl;
    final imageColorHex = widget.entry.media.coverImage.color;
    final color = ColorUtils.tryFromHex(imageColorHex) ?? borderColor;
    final labelColor = Color.lerp(neutralLight, color, 0.35)!;

    final format = widget.entry.media.format.replaceAll('_', ' ');
    final averageScore = widget.entry.media.averageScore;
    final maximum = widget.entry.media.type == 'ANIME'
        ? (widget.entry.media.episodes > 0 ? widget.entry.media.episodes : '?')
        : (widget.entry.media.chapters > 0 ? widget.entry.media.chapters : '?');
    final repeat = widget.entry.repeat;
    final score = widget.entry.score;

    final isAdult = widget.entry.media.isAdult;
    final isFavourite = widget.entry.media.isFavourite;

    final showPlayButton =
        widget.onEntryUpdated != null &&
        (_status == MediaListStatus.current ||
            _status == MediaListStatus.repeating ||
            _status == MediaListStatus.planning ||
            _status == MediaListStatus.paused);

    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: kPageHorizontalPadding,
          vertical: kHorizontalCardVerticalGap,
        ),
        height: MediaListCard.preferredHeight(context),
        decoration: tintedCardDecoration(color),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              SizedBox(
                width: horizontalMediaCardImageWidth(context),
                height: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: color.withValues(alpha: 0.2)),
                    AppNetworkImage(
                      imageUrl: coverImage,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: textPrimary,
                                fontSize: fontSizeMedium,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (format.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    format,
                                    style: TextStyle(
                                      color: labelColor,
                                      fontSize: fontSizeMini,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  if (averageScore > 0) ...[
                                    Text(
                                      ' \u00B7 ',
                                      style: TextStyle(
                                        color: labelColor,
                                        fontSize: fontSizeMini,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    ScoreBadge.fromAverageScore(
                                      averageScore,
                                      iconSize: 12,
                                      fontSize: fontSizeMini,
                                      spacing: 3,
                                      textColor: labelColor,
                                    ),
                                  ],
                                ],
                              ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _buildProgressBadge(
                                            _status,
                                            _progress,
                                            maximum,
                                            widget.entry.media.type,
                                          ),
                                          if (repeat > 0) ...[
                                            const SizedBox(width: 6),
                                            _buildRepeatBadge(repeat),
                                          ],
                                          if (isAdult) ...[
                                            const SizedBox(width: 6),
                                            const AdultBadge(),
                                          ],
                                          if (isFavourite) ...[
                                            const SizedBox(width: 6),
                                            const FavouriteBadge(size: 16),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if ((_status == MediaListStatus.completed ||
                                        _status == MediaListStatus.dropped) &&
                                    score > 0) ...[
                                  const SizedBox(width: 8),
                                  ScoreBadge(
                                    label: score % 1 == 0
                                        ? score.toInt().toString()
                                        : score.toStringAsFixed(1),
                                    fontSize: fontSizeCaption,
                                    textColor: textPrimary,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (showPlayButton) ...[
                        const SizedBox(width: 8),
                        _buildPlayButton(
                          onTap: _isUpdating ? null : _incrementProgress,
                          isLoading: _isUpdating,
                          isManga: widget.entry.media.type == 'MANGA',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
