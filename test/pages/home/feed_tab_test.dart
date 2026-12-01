import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/tabs/feed_tab.dart';
import 'package:goodanime/pages/profile/widgets/user_activity_card.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Title;

void main() {
  UserActivity buildListActivity(
    int id, {
    String userName = 'Alice',
    String mediaTitle = 'Frieren',
    int likeCount = 2,
    bool isLiked = false,
  }) {
    final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    return UserActivity(
      id: id,
      type: 'ANIME_LIST',
      createdAt: nowEpoch - 120,
      status: 'watched episode',
      progress: '4',
      likeCount: likeCount,
      isLiked: isLiked,
      user: UserActivityAuthor(id: 100 + id, name: userName),
      media: MediaMin(
        id: 200 + id,
        type: 'ANIME',
        title: Title(
          english: mediaTitle,
          native: mediaTitle,
          romaji: mediaTitle,
          userPreferred: mediaTitle,
        ),
        averageScore: 91,
        coverImage: const CoverImage(
          medium: '',
          large: '',
          extraLarge: '',
          color: '#3B82F6',
        ),
        episodes: 28,
        chapters: 0,
        volumes: 0,
        format: 'TV',
        isAdult: false,
        isFavourite: false,
        siteUrl: 'https://anilist.co/anime/${200 + id}',
        startYear: 2023,
      ),
    );
  }

  UserActivity buildTextActivity(
    int id,
    String text, {
    String userName = 'Bob',
  }) {
    final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    return UserActivity(
      id: id,
      type: 'TEXT',
      createdAt: nowEpoch - 300,
      textHtml: text,
      user: UserActivityAuthor(id: 500 + id, name: userName),
    );
  }

  group('ActivityFeedTab', () {
    testWidgets(
      'renders large list card layout, applies type/hasReplies filters, and supports manual refresh',
      (tester) async {
        final calls =
            <
              ({
                ActivityFeedScope scope,
                ActivityFeedTypeFilter filter,
                bool hasReplies,
                int page,
                bool forceRefresh,
              })
            >[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ActivityFeedTab(
                scope: ActivityFeedScope.following,
                fetchFeed:
                    ({
                      required scope,
                      required filter,
                      required hasReplies,
                      required page,
                      required forceRefresh,
                    }) async {
                      calls.add((
                        scope: scope,
                        filter: filter,
                        hasReplies: hasReplies,
                        page: page,
                        forceRefresh: forceRefresh,
                      ));
                      return UserActivityPage(
                        pageInfo: const PageInfo(
                          currentPage: 1,
                          hasNextPage: false,
                        ),
                        activities: [buildListActivity(1)],
                      );
                    },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Feed'), findsOneWidget);
        expect(find.text('Following'), findsOneWidget);
        expect(find.text('Alice'), findsOneWidget);
        expect(
          find.textContaining('Frieren', findRichText: true),
          findsOneWidget,
        );
        final card = tester.widget<UserActivityCard>(
          find.byType(UserActivityCard).first,
        );
        expect(card.isLargeFeedCard, isTrue);
        expect(calls.last.filter, ActivityFeedTypeFilter.all);
        expect(calls.last.hasReplies, isFalse);
        expect(calls.last.forceRefresh, isFalse);

        await tester.tap(find.text('Posts'));
        await tester.pumpAndSettle();
        expect(calls.last.filter, ActivityFeedTypeFilter.posts);

        expect(
          tester.getTopLeft(find.text('Has Replies')).dx,
          greaterThan(tester.getTopRight(find.text('Posts')).dx),
        );

        final inactiveMaterial = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('Has Replies'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(inactiveMaterial.color, Colors.transparent);
        final inactiveBox = tester.widget<Container>(
          find
              .ancestor(
                of: find.text('Has Replies'),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (inactiveBox.decoration! as BoxDecoration).border,
          Border.all(color: cardBorderColor),
        );

        await tester.tap(find.text('Has Replies'));
        await tester.pumpAndSettle();
        expect(calls.last.hasReplies, isTrue);

        final activeMaterial = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('Has Replies'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(activeMaterial.color, paletteGreen.withValues(alpha: 0.22));
        final activeBox = tester.widget<Container>(
          find
              .ancestor(
                of: find.text('Has Replies'),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (activeBox.decoration! as BoxDecoration).border,
          Border.all(color: paletteGreen),
        );

        await tester.tap(find.byIcon(LucideIcons.refreshCw));
        await tester.pumpAndSettle();
        expect(calls.last.forceRefresh, isTrue);
      },
    );

    testWidgets(
      'reloads on scope change, drops stale responses, and paginates on scroll',
      (tester) async {
        final pendingFirst = Completer<UserActivityPage>();
        var requestNum = 0;

        Widget buildHarness(ActivityFeedScope scope) {
          return MaterialApp(
            home: Scaffold(
              body: ActivityFeedTab(
                scope: scope,
                fetchFeed:
                    ({
                      required scope,
                      required filter,
                      required hasReplies,
                      required page,
                      required forceRefresh,
                    }) async {
                      requestNum++;
                      if (requestNum == 1) {
                        return pendingFirst.future;
                      }
                      if (scope == ActivityFeedScope.global && page == 1) {
                        return UserActivityPage(
                          pageInfo: const PageInfo(
                            currentPage: 1,
                            hasNextPage: true,
                          ),
                          activities: List.generate(
                            15,
                            (i) => buildTextActivity(
                              100 + i,
                              'Global page 1 item $i',
                            ),
                          ),
                        );
                      }
                      return UserActivityPage(
                        pageInfo: const PageInfo(
                          currentPage: 2,
                          hasNextPage: false,
                        ),
                        activities: [
                          buildTextActivity(200, 'Global page 2 loaded'),
                        ],
                      );
                    },
              ),
            ),
          );
        }

        await tester.pumpWidget(buildHarness(ActivityFeedScope.following));
        await tester.pump();

        await tester.pumpWidget(buildHarness(ActivityFeedScope.global));
        await tester.pumpAndSettle();

        expect(find.text('Global'), findsOneWidget);
        expect(find.text('Global page 1 item 0'), findsOneWidget);

        pendingFirst.complete(
          UserActivityPage(
            pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
            activities: [buildTextActivity(1, 'Stale Following item')],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Stale Following item'), findsNothing);
        expect(find.text('Global page 1 item 0'), findsOneWidget);

        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();

        expect(find.text('Global page 2 loaded'), findsOneWidget);
      },
    );

    testWidgets(
      'rolls back optimistic like toggle on failure and handles 429 rate-limit UX',
      (tester) async {
        AppNavigation.resetToastThrottles();
        addTearDown(AppNavigation.resetToastThrottles);

        var throwRateLimit = false;

        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
            home: Scaffold(
              body: ActivityFeedTab(
                scope: ActivityFeedScope.following,
                fetchFeed:
                    ({
                      required scope,
                      required filter,
                      required hasReplies,
                      required page,
                      required forceRefresh,
                    }) async {
                      if (throwRateLimit) {
                        throw const RateLimitException(60);
                      }
                      return UserActivityPage(
                        pageInfo: const PageInfo(
                          currentPage: 1,
                          hasNextPage: false,
                        ),
                        activities: [buildListActivity(7)],
                      );
                    },
                toggleLike: (_) async {
                  throw Exception('network down');
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('activity-like-7')));
        await tester.pumpAndSettle();

        expect(find.text('2'), findsOneWidget);
        expect(find.textContaining('Failed to update like'), findsOneWidget);

        throwRateLimit = true;
        await tester.tap(find.byIcon(LucideIcons.refreshCw));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Frieren', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Too many requests to AniList'), findsOneWidget);
      },
    );
  });
}
