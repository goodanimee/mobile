import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/app_navigation.dart';

/// In-memory cache of loaded profile tab data for the active profile view.
class ProfileTabCache {
  /// Cached first page of profile activities.
  UserActivityPage? activitiesPage;

  /// Cached user favourites.
  UserFavourites? favourites;

  /// Cached first page of users this profile follows.
  SocialUserPage? followingPage;

  /// Cached first page of this profile's followers.
  SocialUserPage? followersPage;

  /// Cached user statistics breakdown.
  UserStatistics? statistics;

  /// Clears all cached tab data.
  void clear() {
    activitiesPage = null;
    favourites = null;
    followingPage = null;
    followersPage = null;
    statistics = null;
  }
}

/// Wraps a fallback profile state [child] with the floating navigation bar when [canPop] is true.
Widget wrapProfileFallbackWithFloatingNav(
  BuildContext context,
  Widget child, {
  required bool canPop,
}) {
  if (!canPop) return child;
  return Stack(
    fit: StackFit.expand,
    children: [
      child,
      Positioned.fill(
        child: FloatingControlsDock(
          children: [
            FloatingNav(
              selectedIndex: -1,
              onTap: (index) => AppNavigation.handleNavTap(context, index),
            ),
          ],
        ),
      ),
    ],
  );
}
