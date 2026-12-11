import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/user_service.dart';
import '../../../../theme/theme.dart';
import '../../../../utils/app_navigation.dart';

/// A widget that displays the list of user search results.
class UserResultsList extends StatefulWidget {
  /// The list of user results to display.
  final List<SocialUser> userResults;

  /// Whether a search is currently in progress.
  final bool isSearching;

  /// Whether a paginated load more search is in progress.
  final bool isSearchingMore;

  /// Optional error message.
  final String? searchError;

  /// Callback to retry the search after an error.
  final VoidCallback onRetry;

  /// Authenticated viewer ID used to suppress follow buttons on self.
  final int? viewerId;

  /// Custom follow toggle handler for tests or overrides.
  final Future<bool> Function(int userId)? toggleFollow;

  /// Callback when a user card is tapped.
  final void Function(SocialUser user)? onUserTap;

  /// Callback invoked when a user follow status is updated.
  final void Function(SocialUser updatedUser)? onUserUpdated;

  /// Creates a user results list.
  const UserResultsList({
    super.key,
    required this.userResults,
    required this.isSearching,
    required this.isSearchingMore,
    required this.searchError,
    required this.onRetry,
    this.viewerId,
    this.toggleFollow,
    this.onUserTap,
    this.onUserUpdated,
  });

  @override
  State<UserResultsList> createState() => _UserResultsListState();
}

class _UserResultsListState extends State<UserResultsList> {
  final Set<int> _togglingUserIds = {};
  final Map<int, SocialUser> _localOverrides = {};

  Future<void> _handleToggleFollow(SocialUser user) async {
    if (_togglingUserIds.contains(user.id)) return;

    final previous = _localOverrides[user.id] ?? user;
    final optimistic = SocialMathUtils.applyOptimisticFollowToggle(previous);

    setState(() {
      _togglingUserIds.add(user.id);
      _localOverrides[user.id] = optimistic;
    });
    widget.onUserUpdated?.call(optimistic);

    try {
      final toggler = widget.toggleFollow ?? UserService.toggleFollow;
      final serverFollowing = await toggler(user.id);
      if (!mounted) return;
      final confirmed = previous.copyWith(isFollowing: serverFollowing);
      setState(() {
        _togglingUserIds.remove(user.id);
        _localOverrides[user.id] = confirmed;
      });
      widget.onUserUpdated?.call(confirmed);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _togglingUserIds.remove(user.id);
        _localOverrides[user.id] = previous;
      });
      widget.onUserUpdated?.call(previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update follow status: $e')),
      );
    }
  }

  void _handleOpenProfile(SocialUser user) {
    if (widget.onUserTap != null) {
      widget.onUserTap!(user);
      return;
    }
    AppNavigation.toProfile(context, userId: user.id, username: user.name);
  }

  @override
  Widget build(BuildContext context) {
    final double paddingVal = getResponsiveSize(context, 16.0);
    if (widget.isSearching) {
      return Skeleton.list(
        padding: EdgeInsets.symmetric(horizontal: paddingVal),
      );
    }
    if (widget.searchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: AppErrorView(
            message: widget.searchError!,
            onRetry: widget.onRetry,
          ),
        ),
      );
    }
    if (widget.userResults.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Text(
            'No results found',
            style: TextStyle(color: textMuted, fontSize: fontBody(context)),
          ),
        ),
      );
    }

    final List<Widget> cards = [];
    for (final rawUser in widget.userResults) {
      final user = _localOverrides[rawUser.id] ?? rawUser;
      final isSelf = widget.viewerId != null && user.id == widget.viewerId;
      final isToggling = _togglingUserIds.contains(user.id);

      cards.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: SocialUserCard(
            user: user,
            isSelf: isSelf,
            isToggling: isToggling,
            onTap: () => _handleOpenProfile(user),
            onToggleFollow: () => _handleToggleFollow(user),
          ),
        ),
      );
    }

    if (widget.isSearchingMore) {
      cards.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: AppLoadingIndicator(),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: paddingVal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: cards,
      ),
    );
  }
}
