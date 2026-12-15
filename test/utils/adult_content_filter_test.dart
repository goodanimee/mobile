import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/tabs/discover_tab.dart';
import 'package:goodanime/pages/home/tabs/feed_tab.dart';
import 'package:goodanime/pages/home/tabs/top_charts_tab.dart';
import 'package:goodanime/pages/search/page.dart';
import 'package:goodanime/pages/search/widgets/filters/adult_row.dart';
import 'package:goodanime/pages/search/widgets/filters/tri_state_filter_sheet.dart';
import 'package:goodanime/proto/api.pb.dart' as pb;
import 'package:goodanime/proto/common.pb.dart' as pb_common;
import 'package:goodanime/proto/media_min.pb.dart' as pb_media;
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/search_service.dart';
import 'package:goodanime/utils/adult_content_filter.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _buildMedia(int id, String title, {bool isAdult = false}) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: title,
      native: title,
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 80,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '',
    ),
    episodes: 12,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: isAdult,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
  });

  tearDown(AppSettingsService.resetForTesting);

  group('isAdultGenre', () {
    test('matches Hentai case-insensitively with trimming', () {
      expect(isAdultGenre('Hentai'), isTrue);
      expect(isAdultGenre(' hentai '), isTrue);
      expect(isAdultGenre('HENTAI'), isTrue);
      expect(isAdultGenre('Action'), isFalse);
      expect(isAdultGenre('Ecchi'), isFalse);
    });
  });

  group('filterFilmographyByAdult', () {
    final items = [
      (id: 1, isAdult: false),
      (id: 2, isAdult: true),
      (id: 3, isAdult: false),
    ];

    test('keeps all items when displayAdult is true', () {
      final result = filterFilmographyByAdult(
        items,
        displayAdult: true,
        hasNonAdultOnFirstPage: true,
        isAdult: (item) => item.isAdult,
      );
      expect(result.map((e) => e.id).toList(), [1, 2, 3]);
    });

    test(
      'filters adult items when displayAdult is false and first page has SFW items',
      () {
        final result = filterFilmographyByAdult(
          items,
          displayAdult: false,
          hasNonAdultOnFirstPage: true,
          isAdult: (item) => item.isAdult,
        );
        expect(result.map((e) => e.id).toList(), [1, 3]);
      },
    );

    test(
      'keeps all items when displayAdult is false and first page has only adult items',
      () {
        final result = filterFilmographyByAdult(
          items,
          displayAdult: false,
          hasNonAdultOnFirstPage: false,
          isAdult: (item) => item.isAdult,
        );
        expect(result.map((e) => e.id).toList(), [1, 2, 3]);
      },
    );
  });

  group('isActivityVisibleForAdultSetting', () {
    const author = UserActivityAuthor(id: 10, name: 'alice');
    const otherAuthor = UserActivityAuthor(id: 20, name: 'bob');
    final sfwMedia = _buildMedia(1, 'SFW');
    final adultMedia = _buildMedia(2, 'Adult', isAdult: true);

    test('shows non-adult list and text activities regardless of setting', () {
      final sfwActivity = UserActivity(
        id: 1,
        type: 'ANIME_LIST',
        user: otherAuthor,
        media: sfwMedia,
      );
      const textActivity = UserActivity(id: 2, type: 'TEXT', user: otherAuthor);

      expect(
        isActivityVisibleForAdultSetting(
          sfwActivity,
          displayAdult: false,
          viewerId: 10,
        ),
        isTrue,
      );
      expect(
        isActivityVisibleForAdultSetting(
          textActivity,
          displayAdult: false,
          viewerId: 10,
        ),
        isTrue,
      );
    });

    test(
      'hides other users adult list activities unless displayAdult is true',
      () {
        final otherAdult = UserActivity(
          id: 3,
          type: 'ANIME_LIST',
          user: otherAuthor,
          media: adultMedia,
        );

        expect(
          isActivityVisibleForAdultSetting(
            otherAdult,
            displayAdult: false,
            viewerId: 10,
          ),
          isFalse,
        );
        expect(
          isActivityVisibleForAdultSetting(
            otherAdult,
            displayAdult: true,
            viewerId: 10,
          ),
          isTrue,
        );
      },
    );

    test('keeps viewer own adult activities and self profile activities', () {
      final selfAdult = UserActivity(
        id: 4,
        type: 'ANIME_LIST',
        user: author,
        media: adultMedia,
      );
      final otherAdult = UserActivity(
        id: 5,
        type: 'ANIME_LIST',
        user: otherAuthor,
        media: adultMedia,
      );

      expect(
        isActivityVisibleForAdultSetting(
          selfAdult,
          displayAdult: false,
          viewerId: 10,
        ),
        isTrue,
      );
      expect(
        isActivityVisibleForAdultSetting(
          otherAdult,
          displayAdult: false,
          viewerId: 99,
          isSelfProfile: true,
        ),
        isTrue,
      );
    });
  });

  group('Discovery and TopCharts adult filtering', () {
    const userAlice = UserActivityAuthor(id: 1, name: 'alice');
    const userBob = UserActivityAuthor(id: 2, name: 'bob');
    final sfwMedia = _buildMedia(101, 'SFW Show');
    final adultMedia = _buildMedia(102, 'Adult Show', isAdult: true);

    test(
      'UserStoryGroup.groupActivities filters adult stories when allowAdult is false',
      () {
        final raw = [
          UserActivity(
            id: 1,
            type: 'ANIME_LIST',
            createdAt: 1000,
            status: 'watched episode',
            progress: '1',
            user: userAlice,
            media: adultMedia,
          ),
          UserActivity(
            id: 2,
            type: 'ANIME_LIST',
            createdAt: 1050,
            status: 'watched episode',
            progress: '1',
            user: userBob,
            media: sfwMedia,
          ),
        ];

        final sfwGroups = UserStoryGroup.groupActivities(
          raw,
          allowAdult: false,
        );
        expect(sfwGroups.map((g) => g.user.id).toList(), [userBob.id]);

        final allGroups = UserStoryGroup.groupActivities(raw);
        expect(allGroups.map((g) => g.user.id).toList(), [
          userBob.id,
          userAlice.id,
        ]);
      },
    );

    test(
      'HomeDiscoveryData and DiscoverySectionPageResult honor allowAdult',
      () {
        final protoResp = pb.GetHomeDiscoveryResponse(
          airingSoon: [
            AiringScheduleItem(
              id: 1,
              airingAt: 1700003600,
              timeUntilAiring: 3600,
              episode: 1,
              media: adultMedia,
              onUserList: true,
              userListStatus: 'CURRENT',
            ).toProto(),
          ],
          trendingAnime: [
            sfwMedia.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
        );

        final sfwData = HomeDiscoveryData.fromProto(protoResp);
        expect(sfwData.airingSoon, isEmpty);
        expect(
          sfwData
              .itemsForSection(DiscoveryCarouselSectionType.trendingAnime)
              .map((m) => m.id),
          [sfwMedia.id],
        );

        final adultData = HomeDiscoveryData.fromProto(
          protoResp,
          allowAdult: true,
        );
        expect(adultData.airingSoon, hasLength(1));
        expect(
          adultData
              .itemsForSection(
                DiscoveryCarouselSectionType.trendingAnime,
                allowAdult: true,
              )
              .map((m) => m.id),
          [sfwMedia.id, adultMedia.id],
        );

        final pageProto = pb.GetDiscoverySectionPageResponse(
          media: [
            sfwMedia.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          pageInfo: pb_common.PageInfo(currentPage: 1, hasNextPage: false),
        );
        expect(
          DiscoverySectionPageResult.fromProto(
            pageProto,
          ).items.map((m) => m.id),
          [sfwMedia.id],
        );
        expect(
          DiscoverySectionPageResult.fromProto(
            pageProto,
            allowAdult: true,
          ).items.map((m) => m.id),
          [sfwMedia.id, adultMedia.id],
        );
      },
    );

    test(
      'TopChartsFilter.toSearchRequest sets isAdult=false only when allowAdult is false',
      () {
        final sfwReq = const TopChartsFilter().toSearchRequest(page: 1);
        expect(sfwReq.hasIsAdult(), isTrue);
        expect(sfwReq.isAdult, isFalse);

        final adultAllowedReq = const TopChartsFilter().toSearchRequest(
          page: 1,
          allowAdult: true,
        );
        expect(adultAllowedReq.hasIsAdult(), isFalse);
      },
    );
  });

  group('SearchPage adult filter behavior', () {
    testWidgets(
      'hides adult filter when OFF, reveals it when ON, and resets adult filters when toggled back OFF',
      (tester) async {
        final recordedRequests = <pb.FetchMediaSearchRequest>[];

        await tester.pumpWidget(
          MaterialApp(
            home: SearchPage(
              fetchGenresOverride: () async => const ['Action', 'Hentai'],
              fetchTagsOverride: () async => const [
                MediaTag(
                  id: 1,
                  isGeneralSpoiler: false,
                  isMediaSpoiler: false,
                  name: 'Isekai',
                  rank: 80,
                ),
                MediaTag(
                  id: 2,
                  isGeneralSpoiler: false,
                  isMediaSpoiler: false,
                  name: 'Adult Tag',
                  rank: 90,
                  isAdult: true,
                ),
              ],
              searchMediaOverride: (req) async {
                recordedRequests.add(req);
                return const SearchResult(
                  media: [],
                  pageInfo: PageInfo(currentPage: 1, hasNextPage: false),
                );
              },
              onSelectEntityUrl: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdultRow), findsNothing);
        expect(recordedRequests.last.hasIsAdult(), isTrue);
        expect(recordedRequests.last.isAdult, isFalse);

        await tester.tap(find.text('Genres'));
        await tester.pumpAndSettle();
        expect(find.text('Action'), findsOneWidget);
        expect(find.text('Hentai'), findsNothing);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tags'));
        await tester.pumpAndSettle();
        expect(find.text('Isekai'), findsOneWidget);
        expect(find.text('Adult Tag'), findsNothing);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        await AppSettingsService.setDisplayAdultContent(true);
        await tester.pumpAndSettle();

        expect(find.byType(AdultRow), findsOneWidget);

        await tester.tap(find.text('Adult'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Adult'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Genres'));
        await tester.pumpAndSettle();
        expect(find.text('Hentai'), findsOneWidget);
        await tester.tap(find.text('Hentai'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(TriStateFilterSheet<String, String>),
            matching: find.text('Apply'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tags'));
        await tester.pumpAndSettle();
        expect(find.text('Adult Tag'), findsOneWidget);
        await tester.tap(find.text('Adult Tag'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(TriStateFilterSheet<int, MediaTag>),
            matching: find.text('Apply'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();

        expect(recordedRequests.last.isAdult, isTrue);
        expect(recordedRequests.last.genreIn, ['Hentai']);
        expect(recordedRequests.last.tagIn, ['Adult Tag']);

        await AppSettingsService.setDisplayAdultContent(false);
        await tester.pumpAndSettle();

        expect(find.byType(AdultRow), findsNothing);
        expect(recordedRequests.last.isAdult, isFalse);
        expect(recordedRequests.last.genreIn, isEmpty);
        expect(recordedRequests.last.tagIn, isEmpty);
      },
    );

    testWidgets(
      'defaults to isAdult=null when includeAdultContentInSearch is ON and preserves manual override on live change',
      (tester) async {
        await AppSettingsService.setDisplayAdultContent(true);
        await AppSettingsService.setIncludeAdultContentInSearch(true);

        final recordedRequests = <pb.FetchMediaSearchRequest>[];

        await tester.pumpWidget(
          MaterialApp(
            home: SearchPage(
              fetchGenresOverride: () async => const [],
              fetchTagsOverride: () async => const [],
              searchMediaOverride: (req) async {
                recordedRequests.add(req);
                return const SearchResult(
                  media: [],
                  pageInfo: PageInfo(currentPage: 1, hasNextPage: false),
                );
              },
              onSelectEntityUrl: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(recordedRequests.last.hasIsAdult(), isFalse);

        await AppSettingsService.setIncludeAdultContentInSearch(false);
        await tester.pumpAndSettle();
        expect(recordedRequests.last.hasIsAdult(), isTrue);
        expect(recordedRequests.last.isAdult, isFalse);

        await tester.tap(find.text('Adult'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Adult'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(recordedRequests.last.isAdult, isTrue);

        await AppSettingsService.setIncludeAdultContentInSearch(true);
        await tester.pumpAndSettle();
        expect(recordedRequests.last.isAdult, isTrue);

        await AppSettingsService.setDisplayAdultContent(false);
        await tester.pumpAndSettle();
        expect(recordedRequests.last.hasIsAdult(), isTrue);
        expect(recordedRequests.last.isAdult, isFalse);
      },
    );
  });

  group('Granular Discover, Stories, TopCharts, and Feeds adult filtering', () {
    testWidgets(
      'DiscoverTab filters carousels by effectiveIncludeAdultInDiscover and stories by effectiveDisplayAdultActivities',
      (tester) async {
        const alice = UserActivityAuthor(id: 1, name: 'alice');
        final sfwShow = _buildMedia(1, 'SFW Trending');
        final adultShow = _buildMedia(2, 'Adult Trending', isAdult: true);
        final adultStoryShow = _buildMedia(3, 'Adult Story', isAdult: true);

        final discoveryPayload = HomeDiscoveryData(
          stories: [
            UserActivity(
              id: 10,
              type: 'ANIME_LIST',
              createdAt: 1000,
              status: 'watched episode',
              progress: '1',
              user: alice,
              media: adultStoryShow,
            ),
          ],
          trendingAnime: [sfwShow, adultShow],
        );

        await AppSettingsService.setDisplayAdultContent(true);
        await AppSettingsService.setDisplayAdultActivities(true);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DiscoverTab(
                fetchDiscovery: () async => discoveryPayload,
                loadSeenStories: () async => const <int, int>{},
                currentEntriesOverride: const [],
                nowEpochOverride: 1700000000,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SFW Trending'), findsOneWidget);
        expect(find.text('Adult Trending'), findsNothing);
        expect(find.text('alice'), findsOneWidget);

        await AppSettingsService.setIncludeAdultContentInDiscover(true);
        await tester.pumpAndSettle();
        expect(find.text('Adult Trending'), findsOneWidget);

        await AppSettingsService.setDisplayAdultActivities(false);
        await tester.pumpAndSettle();
        expect(find.text('alice'), findsNothing);
        expect(find.text('Adult Trending'), findsOneWidget);

        await AppSettingsService.setDisplayAdultActivities(true);
        await AppSettingsService.setDisplayAdultContent(false);
        await tester.pumpAndSettle();
        expect(find.text('Adult Trending'), findsNothing);
        expect(find.text('alice'), findsNothing);
      },
    );

    testWidgets(
      'TopChartsTab follows effectiveIncludeAdultInDiscover and ActivityFeedTab follows effectiveDisplayAdultActivities',
      (tester) async {
        final recordedChartReqs = <pb.FetchMediaSearchRequest>[];
        await AppSettingsService.setDisplayAdultContent(true);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TopChartsTab(
                fetchPage: (req) async {
                  recordedChartReqs.add(req);
                  return const SearchResult(
                    media: [],
                    pageInfo: PageInfo(currentPage: 1, hasNextPage: false),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(recordedChartReqs.last.hasIsAdult(), isTrue);
        expect(recordedChartReqs.last.isAdult, isFalse);

        await AppSettingsService.setIncludeAdultContentInDiscover(true);
        await tester.pumpAndSettle();
        expect(recordedChartReqs.last.hasIsAdult(), isFalse);

        final adultActivity = UserActivity(
          id: 99,
          type: 'ANIME_LIST',
          user: const UserActivityAuthor(id: 20, name: 'bob'),
          media: _buildMedia(50, 'Adult Feed Show', isAdult: true),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ActivityFeedTab(
                scope: ActivityFeedScope.global,
                fetchFeed:
                    ({
                      required scope,
                      required filter,
                      required hasReplies,
                      required page,
                      required forceRefresh,
                    }) async => UserActivityPage(
                      pageInfo: const PageInfo(
                        currentPage: 1,
                        hasNextPage: false,
                      ),
                      activities: [adultActivity],
                    ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Adult Feed Show', findRichText: true),
          findsNothing,
        );

        await AppSettingsService.setDisplayAdultActivities(true);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Adult Feed Show', findRichText: true),
          findsOneWidget,
        );

        await AppSettingsService.setDisplayAdultContent(false);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Adult Feed Show', findRichText: true),
          findsNothing,
        );
      },
    );
  });
}
