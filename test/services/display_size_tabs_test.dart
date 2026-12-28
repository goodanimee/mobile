import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:goodanime/pages/media/tabs/reviews_tab.dart';
import 'package:goodanime/pages/media_list/widgets/grid_view.dart';
import 'package:goodanime/pages/media_list/widgets/list_view.dart';
import 'package:goodanime/pages/profile/tabs/favourites_tab.dart';
import 'package:goodanime/pages/search/widgets/results/search_results_list.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _sampleMedia(int id, String title, {bool isAdult = false}) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: title,
      native: 'Native $id',
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 86,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#4e8cff',
    ),
    episodes: 24,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: isAdult,
    isFavourite: true,
    siteUrl: 'https://anilist.co/anime/$id',
    startYear: 2024,
  );
}

Widget _scaledPhoneApp({required double scale, required Widget child}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 780),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
  });

  tearDown(AppSettingsService.resetForTesting);

  group('Dual-image RelationCard display scaling', () {
    testWidgets(
      'keeps middle text readable and both tap targets interactive at Small and Huge on 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final scale in [
          DisplaySize.small.scaleFactor,
          DisplaySize.huge.scaleFactor,
        ]) {
          var leftTapped = false;
          var rightTapped = false;

          await tester.pumpWidget(
            _scaledPhoneApp(
              scale: scale,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Builder(
                  builder: (context) => SizedBox(
                    height: RelationCard.preferredHeight(context),
                    child: RelationCard(
                      imageUrl: 'default.jpg',
                      rightImageUrl: 'default.jpg',
                      title: 'Character Name Spanning Lines Cleanly',
                      nativeTitle: 'Native Character Name',
                      format: 'VOICE ACTOR',
                      subtitle: 'Media Title Entry',
                      onTap: () => leftTapped = true,
                      onRightTap: () => rightTapped = true,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          final titleRect = tester.getRect(
            find.text('Character Name Spanning Lines Cleanly'),
          );
          expect(titleRect.width, greaterThanOrEqualTo(100.0));

          await tester.tap(find.text('Character Name Spanning Lines Cleanly'));
          await tester.pump();
          expect(leftTapped, isTrue);
          expect(rightTapped, isFalse);

          leftTapped = false;
          final cardRect = tester.getRect(find.byType(RelationCard));
          await tester.tapAt(Offset(cardRect.right - 20, cardRect.center.dy));
          await tester.pump();
          expect(rightTapped, isTrue);
          expect(leftTapped, isFalse);
        }
      },
    );
  });

  group('MediaReviewsTab display scaling', () {
    testWidgets(
      'ReviewCard.preferredHeight scales and MediaReviewsTab carousels render without overflow at Huge (1.50x)',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const viewer = Viewer(
          id: 7,
          name: 'LongReviewerHandle',
          avatarMedium: 'default.jpg',
          createdAt: 1700000000,
        );
        final reviews = List.generate(
          4,
          (i) => ReviewNode(
            id: i + 1,
            score: 88,
            rating: 12,
            ratingAmount: 15,
            summary:
                'A detailed multi-line summary discussing pacing, direction, animation quality, and score across the entire series.',
            userRating: ReviewUserRating.noVote,
            user: viewer,
            body: 'Full body',
          ),
        );
        final activities = List.generate(
          4,
          (i) => ListActivity(
            id: i + 10,
            createdAt: 1700000000,
            isLiked: i.isEven,
            likeCount: 5,
            replyCount: 2,
            progress: '12',
            status: 'watched episode',
            user: viewer,
          ),
        );

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            child: SingleChildScrollView(
              child: MediaReviewsTab(
                mediaId: 101,
                mediaName: 'Frieren',
                mediaType: 'ANIME',
                initialData: ReviewConnection(
                  pageInfo: const PageInfo(hasNextPage: false, currentPage: 1),
                  nodes: reviews,
                ),
                fetchActivities: (_, _) async => ListActivityConnection(
                  pageInfo: const PageInfo(hasNextPage: false, currentPage: 1),
                  nodes: activities,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ReviewCard), findsWidgets);
        final reviewCtx = tester.element(find.byType(ReviewCard).first);
        expect(ReviewCard.preferredHeight(reviewCtx), greaterThan(150.0));
        expect(MediaReviewsTab.activityRowHeight(reviewCtx), greaterThan(85.0));
      },
    );
  });

  group('ProfileFavouritesTab display scaling', () {
    testWidgets(
      'renders anime, character, and compact studio carousels at Huge (1.50x) without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final favourites = UserFavourites(
          anime: PagedFavourites<MediaMin>(
            items: [
              _sampleMedia(1, 'Sousou no Frieren'),
              _sampleMedia(2, 'Fullmetal Alchemist: Brotherhood'),
            ],
            total: 2,
          ),
          characters: const PagedFavourites<Character>(
            items: [
              Character(
                id: 11,
                name: CharacterName(
                  full: 'Fern',
                  native: 'Fern',
                  userPreferred: 'Fern',
                  alternative: [],
                  alternativeSpoiler: [],
                ),
                image: CharacterImage(large: ''),
                favourites: 1200,
              ),
              Character(
                id: 12,
                name: CharacterName(
                  full: 'Stark',
                  native: 'Stark',
                  userPreferred: 'Stark',
                  alternative: [],
                  alternativeSpoiler: [],
                ),
                image: CharacterImage(large: ''),
                favourites: 900,
              ),
            ],
            total: 2,
          ),
          studios: const PagedFavourites<Studio>(
            items: [
              Studio(
                id: 21,
                name: 'Kyoto Animation Studio',
                favourites: 5400,
                isFavourite: true,
                media: null,
              ),
              Studio(
                id: 22,
                name: 'Madhouse Productions',
                favourites: 4100,
                isFavourite: true,
                media: null,
              ),
            ],
            total: 2,
          ),
        );

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            child: SingleChildScrollView(
              child: ProfileFavouritesTab(
                userId: 1,
                initialFavourites: favourites,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(StudioCard), findsWidgets);
        final studioCtx = tester.element(find.byType(StudioCard).first);
        expect(
          StudioCard.preferredHeight(studioCtx, compact: true),
          greaterThan(60.0),
        );
        expect(StudioCard.preferredHeight(studioCtx), greaterThan(58.0));
      },
    );
  });

  group('Small display size 4-column MediaListGridView', () {
    testWidgets(
      'renders MediaCard with adult and favourite badges at Small (0.80x) inside 76px columns cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = ScrollController();
        addTearDown(controller.dispose);
        final entries = List.generate(
          4,
          (i) => MediaListEntryWithMedia(
            id: i + 1,
            status: MediaListStatus.current,
            progress: 4,
            score: 0,
            repeat: 0,
            progressVolumes: 0,
            media: _sampleMedia(
              i + 1,
              'Compact Four Column Card Title ${i + 1}',
              isAdult: true,
            ),
          ),
        );

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.small.scaleFactor,
            child: MediaListGridView(
              activeName: 'Watching',
              entries: entries,
              scrollController: controller,
              onRefresh: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(MediaCard), findsNWidgets(4));
        expect(find.byType(AdultBadge), findsNWidgets(4));
        expect(find.byType(FavouriteBadge), findsNWidgets(4));
        expect(
          tester.getSize(find.byType(MediaCard).first).width,
          closeTo(76.0, 0.5),
        );
      },
    );
  });

  group('SettingsSegmentedControl display scaling', () {
    testWidgets(
      'scales track height above 40.0 without overflow at Huge (1.50x) on 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SettingsSegmentedControl<DisplaySize>(
                options: const [
                  (value: DisplaySize.small, label: 'Small'),
                  (value: DisplaySize.normal, label: 'Normal'),
                  (value: DisplaySize.large, label: 'Large'),
                  (value: DisplaySize.huge, label: 'Huge'),
                ],
                selectedValue: DisplaySize.huge,
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final controlSize = tester.getSize(
          find.byType(SettingsSegmentedControl<DisplaySize>),
        );
        expect(controlSize.height, greaterThan(40.0));
        expect(controlSize.height, closeTo(54.0, 0.5));
      },
    );
  });

  group('Horizontal list card parity across screens', () {
    testWidgets(
      'SearchResultsList, YearGroupedList, MediaListView, and Skeleton.list match horizontalMediaCardHeight and horizontalMediaCardImageWidth at Small and Huge',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final media = _sampleMedia(101, 'Sousou no Frieren');
        final listController = ScrollController();
        addTearDown(listController.dispose);
        final listEntry = MediaListEntryWithMedia(
          id: 1,
          status: MediaListStatus.current,
          progress: 8,
          score: 0,
          repeat: 0,
          progressVolumes: 0,
          media: media,
        );

        for (final scale in [
          DisplaySize.small.scaleFactor,
          DisplaySize.huge.scaleFactor,
        ]) {
          await tester.pumpWidget(
            _scaledPhoneApp(
              scale: scale,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CustomScrollView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      slivers: [
                        SearchResultsList(
                          mediaResults: [media],
                          isSearching: false,
                          isSearchingMore: false,
                          searchError: null,
                          onRetry: () {},
                        ),
                      ],
                    ),
                    YearGroupedList<MediaMin>(
                      items: [media],
                      yearOf: (m) => m.startYear,
                      emptyMessage: 'None',
                      itemBuilder: (_, m) => RelationCard.fromMedia(media: m),
                    ),
                    SizedBox(
                      height: 220,
                      child: MediaListView(
                        activeName: 'Watching',
                        entries: [listEntry],
                        scrollController: listController,
                        onRefresh: () {},
                      ),
                    ),
                    Skeleton.list(count: 1),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();

          expect(tester.takeException(), isNull);
          final ctx = tester.element(find.byType(SearchResultsList));
          final expectedHeight = horizontalMediaCardHeight(ctx);
          final expectedImageWidth = horizontalMediaCardImageWidth(ctx);

          final searchCardSize = tester.getSize(
            find
                .descendant(
                  of: find.byType(SearchResultsList),
                  matching: find.byType(RelationCard),
                )
                .first,
          );
          final yearCardSize = tester.getSize(
            find
                .descendant(
                  of: find.byType(YearGroupedList<MediaMin>),
                  matching: find.byType(RelationCard),
                )
                .first,
          );
          final listCardSize = tester.getSize(find.byType(MediaListCard).first);
          final listCoverSize = tester.getSize(
            find
                .descendant(
                  of: find.byType(MediaListCard),
                  matching: find.byType(AppNetworkImage),
                )
                .first,
          );
          final searchCoverSize = tester.getSize(
            find
                .descendant(
                  of: find.byType(SearchResultsList),
                  matching: find.byType(AppNetworkImage),
                )
                .first,
          );
          final skeletonImage = tester.getSize(
            find
                .descendant(
                  of: find.byType(Skeleton),
                  matching: find.byType(SkeletonBox),
                )
                .first,
          );

          expect(searchCardSize.height, closeTo(expectedHeight, 0.5));
          expect(yearCardSize.height, closeTo(expectedHeight, 0.5));
          expect(
            listCardSize.height - kHorizontalCardVerticalGap * 2,
            closeTo(expectedHeight, 0.5),
          );
          expect(listCoverSize.width, closeTo(expectedImageWidth, 0.5));
          expect(searchCoverSize.width, closeTo(expectedImageWidth, 0.5));
          expect(skeletonImage.width, closeTo(expectedImageWidth, 0.5));
        }
      },
    );

    testWidgets(
      'CurrentActivitySection status badge does not overlap FavouriteBadge at Small (0.80x) on 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final favEntry = MediaListEntryWithMedia(
          id: 99,
          status: MediaListStatus.repeating,
          progress: 3,
          score: 0,
          repeat: 1,
          progressVolumes: 0,
          media: _sampleMedia(99, 'Frieren'),
        );

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.small.scaleFactor,
            child: CurrentActivitySection(entriesOverride: [favEntry]),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final badgeFinder = find.ancestor(
          of: find.text('REWATCH'),
          matching: find.byType(Container),
        );
        final badgeRect = tester.getRect(badgeFinder.first);
        final favBadgeRect = tester.getRect(find.byType(FavouriteBadge).first);
        expect(badgeRect.right, lessThanOrEqualTo(favBadgeRect.left));
      },
    );
  });
}
