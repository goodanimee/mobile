import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:goodanime/pages/home/widgets/discovery_carousel_section.dart';
import 'package:goodanime/pages/home/widgets/stories_bar.dart';
import 'package:goodanime/pages/media_list/widgets/grid_view.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _sampleMedia(
  int id,
  String title, {
  bool isAdult = false,
  bool isFavourite = false,
}) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: title,
      native: 'Native Title $id',
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 84,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#4488ff',
    ),
    episodes: 24,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: isAdult,
    isFavourite: isFavourite,
    siteUrl: 'https://anilist.co/anime/$id',
    startYear: 2025,
  );
}

MediaListEntryWithMedia _sampleListEntry({
  int id = 1,
  MediaListStatus status = MediaListStatus.completed,
  int progress = 24,
  double score = 9.5,
  int repeat = 2,
  bool isAdult = true,
  bool isFavourite = true,
}) {
  return MediaListEntryWithMedia(
    id: id,
    status: status,
    progress: progress,
    score: score,
    repeat: repeat,
    progressVolumes: 0,
    media: _sampleMedia(
      id,
      'A Very Long Anime Title That Wraps Cleanly Across Two Lines',
      isAdult: isAdult,
      isFavourite: isFavourite,
    ),
  );
}

Future<double> _measurePreferredHeight(
  WidgetTester tester,
  double scale,
  double Function(BuildContext context) builder,
) async {
  late double measured;
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 780),
          textScaler: TextScaler.linear(scale),
        ),
        child: Builder(
          builder: (context) {
            measured = builder(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );
  return measured;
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

  group('RelationCard display scaling', () {
    testWidgets(
      'preferredHeight scales strictly and fits 2-line titles at Huge without overflow',
      (tester) async {
        final small = await _measurePreferredHeight(
          tester,
          DisplaySize.small.scaleFactor,
          RelationCard.preferredHeight,
        );
        final normal = await _measurePreferredHeight(
          tester,
          DisplaySize.normal.scaleFactor,
          RelationCard.preferredHeight,
        );
        final large = await _measurePreferredHeight(
          tester,
          DisplaySize.large.scaleFactor,
          RelationCard.preferredHeight,
        );
        final huge = await _measurePreferredHeight(
          tester,
          DisplaySize.huge.scaleFactor,
          RelationCard.preferredHeight,
        );

        expect(normal, equals(110.0));
        expect(small, lessThan(normal));
        expect(large, greaterThan(normal));
        expect(huge, greaterThan(large));

        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const longTitle =
            'That Time I Got Reincarnated With A Very Long Subtitle Line Two';
        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Builder(
                builder: (context) => SizedBox(
                  height: RelationCard.preferredHeight(context),
                  child: RelationCard(
                    imageUrl: '',
                    title: longTitle,
                    nativeTitle: 'Tensei Shitara Slime Datta Ken',
                    subtitle: 'TV - SEQUEL',
                    trailing: ScoreBadge.fromAverageScore(88),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final titleSize = tester.getSize(find.text(longTitle));
        expect(titleSize.height, greaterThan(45.0));
      },
    );
  });

  group('EntityCard display scaling', () {
    testWidgets(
      'preferredHeight scales strictly and renders 2-line name at Huge without overflow',
      (tester) async {
        final small = await _measurePreferredHeight(
          tester,
          DisplaySize.small.scaleFactor,
          EntityCard.preferredHeight,
        );
        final normal = await _measurePreferredHeight(
          tester,
          DisplaySize.normal.scaleFactor,
          EntityCard.preferredHeight,
        );
        final large = await _measurePreferredHeight(
          tester,
          DisplaySize.large.scaleFactor,
          EntityCard.preferredHeight,
        );
        final huge = await _measurePreferredHeight(
          tester,
          DisplaySize.huge.scaleFactor,
          EntityCard.preferredHeight,
        );

        expect(small, lessThan(normal));
        expect(large, greaterThan(normal));
        expect(huge, greaterThan(large));

        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const longName = 'Kiss-Shot Acerola-Orion Heart-Under-Blade Extended';
        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Builder(
                builder: (context) => SizedBox(
                  width: 320,
                  height: EntityCard.preferredHeight(context),
                  child: const EntityCard(
                    imageUrl: '',
                    name: longName,
                    nativeName: 'Oshino Shinobu',
                    subtitle: 'MAIN CHARACTER',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(longName), findsOneWidget);
        expect(tester.getSize(find.text(longName)).height, greaterThan(40.0));
      },
    );
  });

  group('MediaListCard display scaling', () {
    testWidgets(
      'preferredHeight scales strictly and renders all badges and play button at Huge without overflow',
      (tester) async {
        final small = await _measurePreferredHeight(
          tester,
          DisplaySize.small.scaleFactor,
          MediaListCard.preferredHeight,
        );
        final normal = await _measurePreferredHeight(
          tester,
          DisplaySize.normal.scaleFactor,
          MediaListCard.preferredHeight,
        );
        final large = await _measurePreferredHeight(
          tester,
          DisplaySize.large.scaleFactor,
          MediaListCard.preferredHeight,
        );
        final huge = await _measurePreferredHeight(
          tester,
          DisplaySize.huge.scaleFactor,
          MediaListCard.preferredHeight,
        );

        expect(normal, equals(110.0));
        expect(small, lessThan(normal));
        expect(large, greaterThan(normal));
        expect(huge, greaterThan(large));

        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            child: Column(
              children: [
                MediaListCard(
                  entry: _sampleListEntry(
                    status: MediaListStatus.current,
                    progress: 12,
                    score: 0,
                  ),
                ),
                MediaListCard(entry: _sampleListEntry(id: 2)),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AdultBadge), findsNWidgets(2));
        expect(find.byType(FavouriteBadge), findsNWidgets(2));
        expect(find.text('12 / 24'), findsOneWidget);
        expect(find.text('9.5'), findsOneWidget);
      },
    );
  });

  group('MediaListGridView responsive columns', () {
    testWidgets(
      'uses 4 columns at Small, 3 at Normal/Large, and 2 at Huge with expected aspect ratio',
      (tester) async {
        expect(
          MediaListGridView.crossAxisCountForScale(
            DisplaySize.small.scaleFactor,
          ),
          equals(4),
        );
        expect(
          MediaListGridView.crossAxisCountForScale(
            DisplaySize.normal.scaleFactor,
          ),
          equals(3),
        );
        expect(
          MediaListGridView.crossAxisCountForScale(
            DisplaySize.large.scaleFactor,
          ),
          equals(3),
        );
        expect(
          MediaListGridView.crossAxisCountForScale(
            DisplaySize.huge.scaleFactor,
          ),
          equals(2),
        );

        final controller = ScrollController();
        addTearDown(controller.dispose);
        final entries = List.generate(
          4,
          (i) =>
              _sampleListEntry(id: i + 1, isAdult: false, isFavourite: false),
        );

        Future<SliverGridDelegateWithFixedCrossAxisCount> pumpForScale(
          double scale,
        ) async {
          await tester.pumpWidget(
            _scaledPhoneApp(
              scale: scale,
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
          final sliverGrid = tester.widget<SliverGrid>(find.byType(SliverGrid));
          return sliverGrid.gridDelegate
              as SliverGridDelegateWithFixedCrossAxisCount;
        }

        final smallDelegate = await pumpForScale(DisplaySize.small.scaleFactor);
        expect(smallDelegate.crossAxisCount, equals(4));
        expect(smallDelegate.childAspectRatio, equals(0.7));

        final normalDelegate = await pumpForScale(
          DisplaySize.normal.scaleFactor,
        );
        expect(normalDelegate.crossAxisCount, equals(3));
        expect(normalDelegate.childAspectRatio, equals(0.7));

        final largeDelegate = await pumpForScale(DisplaySize.large.scaleFactor);
        expect(largeDelegate.crossAxisCount, equals(3));
        expect(largeDelegate.childAspectRatio, equals(0.66));

        final hugeDelegate = await pumpForScale(DisplaySize.huge.scaleFactor);
        expect(hugeDelegate.crossAxisCount, equals(2));
        expect(hugeDelegate.childAspectRatio, equals(0.7));
      },
    );
  });

  group('Home discovery carousels and stories at Huge scale', () {
    testWidgets(
      'DiscoveryCarouselSection, CurrentActivitySection, and StoriesBar scale cleanly without overflow at Huge (1.50x)',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final media = _sampleMedia(101, 'Frieren Beyond Journeys End');
        final entry = _sampleListEntry(
          id: 101,
          status: MediaListStatus.current,
          progress: 5,
          isAdult: false,
          isFavourite: false,
        );
        final airingItem = AiringScheduleItem(
          id: 1,
          airingAt: 1700003600,
          timeUntilAiring: 3600,
          episode: 12,
          media: media,
        );
        const author = UserActivityAuthor(
          id: 9,
          name: 'ExtremelyLongUsernameForStoriesTest',
        );
        final storyGroup = UserStoryGroup(
          user: author,
          stories: [
            UserActivity(
              id: 55,
              type: 'ANIME_LIST',
              createdAt: 1700000000,
              status: 'watched episode',
              progress: '1',
              user: author,
              media: media,
            ),
          ],
        );

        Future<double> pumpCarousels(double scale) async {
          await tester.pumpWidget(
            _scaledPhoneApp(
              scale: scale,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    StoriesBar(
                      groups: [storyGroup],
                      seenMaxActivityIdByUser: const {},
                      onTapGroup: (_) {},
                      onOpenFollowingFeed: () {},
                    ),
                    const SizedBox(height: 12),
                    DiscoveryCarouselSection(title: 'Trending', items: [media]),
                    const SizedBox(height: 12),
                    DiscoveryCarouselSection.airing(
                      title: 'Airing Soon',
                      items: [airingItem],
                      nowEpochSeconds: 1700000000,
                    ),
                    const SizedBox(height: 12),
                    CurrentActivitySection(entriesOverride: [entry]),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          return tester.getSize(find.byType(StoriesBar)).height;
        }

        final normalStoriesHeight = await pumpCarousels(
          DisplaySize.normal.scaleFactor,
        );
        final hugeStoriesHeight = await pumpCarousels(
          DisplaySize.huge.scaleFactor,
        );

        expect(hugeStoriesHeight, greaterThan(normalStoriesHeight));
        expect(find.text('Ep 12 - 1h'), findsOneWidget);
        expect(find.text('Ep 5 / 24'), findsOneWidget);
        expect(find.text('See All'), findsOneWidget);
      },
    );
  });

  group('Cross-family card dimension parity', () {
    testWidgets(
      'matches grid, discovery, and continue poster dimensions across all DisplaySize scales on 360x780 and 412x915',
      (tester) async {
        final gridController = ScrollController();
        addTearDown(gridController.dispose);
        final media = _sampleMedia(101, 'Frieren Beyond Journeys End');
        final entry = _sampleListEntry(
          id: 101,
          status: MediaListStatus.current,
          progress: 12,
          score: 0,
          repeat: 0,
          isAdult: false,
          isFavourite: false,
        );
        final airingItem = AiringScheduleItem(
          id: 1,
          airingAt: 1700003600,
          timeUntilAiring: 3600,
          episode: 12,
          media: media,
        );

        for (final viewport in const [Size(360, 780), Size(412, 915)]) {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          for (final displaySize in DisplaySize.values) {
            final scale = displaySize.scaleFactor;
            await tester.pumpWidget(
              MaterialApp(
                home: MediaQuery(
                  data: MediaQueryData(
                    size: viewport,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: Column(
                      children: [
                        DiscoveryCarouselSection.airing(
                          title: 'Airing Soon',
                          items: [airingItem],
                          nowEpochSeconds: 1700000000,
                        ),
                        CurrentActivitySection(entriesOverride: [entry]),
                        Expanded(
                          child: MediaListGridView(
                            activeName: 'Watching',
                            entries: [entry],
                            scrollController: gridController,
                            onRefresh: () {},
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            final ctx = tester.element(find.byType(DiscoveryCarouselSection));
            final expectedPoster = posterCardSize(ctx);
            expect(discoveryCardSize(ctx), equals(expectedPoster));
            expect(continueCardSize(ctx).width, equals(expectedPoster.width));
            expect(
              RelationCard.preferredHeight(ctx),
              equals(MediaListCard.preferredHeight(ctx)),
            );
            if (displaySize == DisplaySize.normal) {
              expect(RelationCard.preferredHeight(ctx), equals(110.0));
            }

            final discoveryCard = tester.getSize(
              find
                  .descendant(
                    of: find.byType(DiscoveryCarouselSection),
                    matching: find.byType(MediaCard),
                  )
                  .first,
            );
            final continueCard = tester.getSize(
              find
                  .descendant(
                    of: find.byType(CurrentActivitySection),
                    matching: find.byType(MediaCard),
                  )
                  .first,
            );
            final gridCard = tester.getSize(
              find
                  .descendant(
                    of: find.byType(MediaListGridView),
                    matching: find.byType(MediaCard),
                  )
                  .first,
            );

            expect(discoveryCard.width, closeTo(expectedPoster.width, 0.5));
            expect(discoveryCard.height, closeTo(expectedPoster.height, 0.5));
            expect(continueCard.width, closeTo(expectedPoster.width, 0.5));
            expect(continueCard.height, closeTo(expectedPoster.height, 0.5));
            expect(gridCard.width, closeTo(expectedPoster.width, 0.5));
            expect(gridCard.height, closeTo(expectedPoster.height, 0.5));
          }
        }
      },
    );

    testWidgets(
      'renders MediaListCard cleanly at Small (0.80x) on 360x780 without vertical overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.small.scaleFactor,
            child: MediaListCard(
              entry: _sampleListEntry(
                status: MediaListStatus.current,
                progress: 12,
                score: 0,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final ctx = tester.element(find.byType(MediaListCard));
        expect(MediaListCard.preferredHeight(ctx), equals(94.25));
      },
    );
  });
}
