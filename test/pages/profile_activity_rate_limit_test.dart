import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/error_view.dart';
import 'package:goodanime/components/skeleton.dart';
import 'package:goodanime/models/activity_reply.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/user_activity.dart';
import 'package:goodanime/models/user_profile.dart';
import 'package:goodanime/models/user_statistics.dart';
import 'package:goodanime/pages/activity/page.dart';
import 'package:goodanime/pages/activity/widgets/activity_comments_sheet.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/pages/profile/tabs/statistics_tab.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

UserProfile _buildProfile(int id, String name) {
  return UserProfile(
    id: id,
    name: name,
    followersCount: 10,
    followingCount: 5,
    animeCount: 25,
    mangaCount: 12,
  );
}

UserActivity _buildActivity(int id) {
  return UserActivity(
    id: id,
    type: 'TEXT',
    createdAt: 1700000000,
    likeCount: 4,
    replyCount: 1,
    textHtml: '<p>Activity post #$id</p>',
    user: const UserActivityAuthor(id: 1, name: 'Kurisu'),
  );
}

/// Widget tests for profile and activity rate-limit handling.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppNavigation.resetToastThrottles();
  });

  tearDown(AppNavigation.resetToastThrottles);

  Future<void> pumpPushedPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).push<void>(MaterialPageRoute<void>(builder: (_) => page));
              },
              child: const Text('Open Route'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Route'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'pushed ProfilePage pops back on cold-miss 429 and shows delayed-load toast',
    (tester) async {
      await pumpPushedPage(
        tester,
        ProfilePage(
          userId: 42,
          fetchViewerIdOverride: () async => 1,
          fetchProfileOverride:
              ({userId, username, forceRefresh = false}) async {
                throw const RateLimitException(30);
              },
        ),
      );

      expect(find.text('Open Route'), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('This might take longer than expected'), findsOneWidget);
    },
  );

  testWidgets(
    'root ProfilePage keeps skeleton on 429, shows delayed-load toast, and retries',
    (tester) async {
      var calls = 0;

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: ProfilePage(
            fetchViewerIdOverride: () async => 1,
            fetchProfileOverride:
                ({userId, username, forceRefresh = false}) async {
                  calls++;
                  if (calls == 1) {
                    throw const RateLimitException(5);
                  }
                  return _buildProfile(1, 'SelfUser');
                },
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Skeleton), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.text('SelfUser'), findsWidgets);
      expect(calls, 2);
    },
  );

  testWidgets(
    'ProfilePage keeps rendered profile and shows rate-limit toast on refresh 429',
    (tester) async {
      var calls = 0;

      await pumpPushedPage(
        tester,
        ProfilePage(
          userId: 42,
          fetchViewerIdOverride: () async => 1,
          fetchProfileOverride:
              ({userId, username, forceRefresh = false}) async {
                calls++;
                if (calls == 1) return _buildProfile(42, 'Okabe');
                throw const RateLimitException(60);
              },
        ),
      );

      expect(find.text('Okabe'), findsWidgets);

      await tester.fling(
        find.byType(CustomScrollView).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Okabe'), findsWidgets);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );

  testWidgets(
    'ProfileStatisticsTab keeps skeleton without error view on cold-miss 429',
    (tester) async {
      var calls = 0;

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: Scaffold(
            body: ProfileStatisticsTab(
              userId: 42,
              fetcher: ({required userId}) async {
                calls++;
                if (calls == 1) throw const RateLimitException(3);
                return const UserStatistics();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(SkeletonShimmer), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.byType(AppErrorView), findsNothing);
    },
  );

  testWidgets(
    'ActivityPage pops back on cold-miss 429 and keeps UI with toast on warm 429',
    (tester) async {
      await pumpPushedPage(
        tester,
        ActivityPage(
          activityId: 42,
          fetchActivity: (_) async => throw const RateLimitException(30),
        ),
      );

      expect(find.text('Open Route'), findsOneWidget);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      AppNavigation.resetToastThrottles();

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: ActivityPage(
            initialActivity: _buildActivity(42),
            toggleLike: (_) async => throw const RateLimitException(30),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Like'));
      await tester.pumpAndSettle();

      expect(find.text('Activity post #42'), findsOneWidget);
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );

  testWidgets(
    'ActivityCommentsSheet pops modal on cold-miss 429 and keeps replies on pagination 429',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ActivityCommentsSheet(
                      activityId: 42,
                      fetchReplies: (_, _) async =>
                          throw const RateLimitException(20),
                    ),
                  );
                },
                child: const Text('Open Comments'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Comments'));
      await tester.pumpAndSettle();

      expect(find.byType(ActivityCommentsSheet), findsNothing);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      AppNavigation.resetToastThrottles();

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: Scaffold(
            body: ActivityCommentsSheet(
              activityId: 42,
              fetchReplies: (_, page) async {
                if (page == 1) {
                  return ActivityRepliesPage(
                    pageInfo: const PageInfo(hasNextPage: true, currentPage: 1),
                    total: 30,
                    replies: List<ActivityReply>.generate(
                      25,
                      (i) => ActivityReply(
                        id: i + 1,
                        userId: 100 + i,
                        activityId: 42,
                        text: '<p>Reply #$i</p>',
                        user: UserActivityAuthor(id: 100 + i, name: 'User$i'),
                      ),
                    ),
                  );
                }
                throw const RateLimitException(60);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reply #0'), findsOneWidget);

      await tester.fling(find.byType(ListView), const Offset(0, -1500), 2000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(ListView), const Offset(0, -1500), 2000);
      await tester.pumpAndSettle();

      expect(find.byType(ActivityCommentsSheet), findsOneWidget);
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );
}
