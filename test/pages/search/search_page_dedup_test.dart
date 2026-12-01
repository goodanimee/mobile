import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/error_view.dart';
import 'package:goodanime/components/skeleton.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/media_min.dart';
import 'package:goodanime/models/media_misc.dart';
import 'package:goodanime/pages/search/page.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/search_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _mediaItem(int id, String title) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: title,
      native: title,
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 85,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#32668C',
    ),
    episodes: 12,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
  );
}

/// Widget tests for [SearchPage] request deduplication and generation guards.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppNavigation.pendingGenre = null;
    AppNavigation.pendingTagId = null;
    AppNavigation.pendingTagName = null;
    AppNavigation.pendingSearchType = null;
  });

  testWidgets(
    'runs only one search on mount and ignores focus or selection changes',
    (tester) async {
      final calls = <FetchMediaSearchRequest>[];

      await tester.pumpWidget(
        MaterialApp(
          home: SearchPage(
            fetchGenresOverride: () async => <String>['Action', 'Comedy'],
            fetchTagsOverride: () async => const <MediaTag>[],
            searchMediaOverride: (req) async {
              calls.add(req);
              return SearchResult(
                media: <MediaMin>[_mediaItem(1, 'Initial Result')],
                pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(calls.length, 1);

      final textFieldFinder = find.byType(TextField);
      await tester.tap(textFieldFinder);
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls.length, 1);

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      editable.controller.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls.length, 1);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls.length, 1);

      await tester.enterText(textFieldFinder, 'Steins');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(calls.length, 2);
      expect(calls.last.query, 'Steins');

      editable.controller.selection = const TextSelection.collapsed(offset: 3);
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls.length, 2);
    },
  );

  testWidgets('runs only one search on mount when pending filters are set', (
    tester,
  ) async {
    AppNavigation.pendingGenre = 'Action';
    AppNavigation.pendingSearchType = 'ANIME';
    final calls = <FetchMediaSearchRequest>[];

    await tester.pumpWidget(
      MaterialApp(
        home: SearchPage(
          fetchGenresOverride: () async => <String>['Action', 'Drama'],
          fetchTagsOverride: () async => const <MediaTag>[],
          searchMediaOverride: (req) async {
            calls.add(req);
            return const SearchResult(
              media: <MediaMin>[],
              pageInfo: PageInfo(currentPage: 1, hasNextPage: false),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(calls.length, 1);
    expect(calls.single.genreIn, contains('Action'));
  });

  testWidgets('ignores stale in-flight search responses', (tester) async {
    final firstCompleter = Completer<SearchResult>();
    final secondCompleter = Completer<SearchResult>();
    var callCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: SearchPage(
          fetchGenresOverride: () async => const <String>[],
          fetchTagsOverride: () async => const <MediaTag>[],
          searchMediaOverride: (req) {
            callCount++;
            return callCount == 1
                ? firstCompleter.future
                : secondCompleter.future;
          },
        ),
      ),
    );

    await tester.pump();
    expect(callCount, 1);

    await tester.enterText(find.byType(TextField), 'Second');
    await tester.pump(const Duration(milliseconds: 550));
    expect(callCount, 2);

    secondCompleter.complete(
      SearchResult(
        media: <MediaMin>[_mediaItem(2, 'Fresh Result')],
        pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fresh Result'), findsOneWidget);

    firstCompleter.complete(
      SearchResult(
        media: <MediaMin>[_mediaItem(1, 'Stale Result')],
        pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fresh Result'), findsOneWidget);
    expect(find.text('Stale Result'), findsNothing);
  });

  testWidgets(
    'keeps skeleton visible and shows delayed-load toast on cold-miss RateLimitException',
    (tester) async {
      AppNavigation.resetToastThrottles();
      addTearDown(AppNavigation.resetToastThrottles);

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: SearchPage(
            fetchGenresOverride: () async => const <String>[],
            fetchTagsOverride: () async => const <MediaTag>[],
            searchMediaOverride: (_) async {
              throw const RateLimitException(45);
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump();

      expect(find.byType(SkeletonShimmer), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('This might take longer than expected'), findsOneWidget);
    },
  );

  testWidgets(
    'preserves existing results and shows rate-limit toast when subsequent search hits 429',
    (tester) async {
      AppNavigation.resetToastThrottles();
      addTearDown(AppNavigation.resetToastThrottles);

      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
          home: SearchPage(
            fetchGenresOverride: () async => const <String>[],
            fetchTagsOverride: () async => const <MediaTag>[],
            searchMediaOverride: (_) async {
              callCount++;
              if (callCount == 1) {
                return SearchResult(
                  media: <MediaMin>[_mediaItem(10, 'Existing Anime Result')],
                  pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
                );
              }
              throw const RateLimitException(60);
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Existing Anime Result'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Bleach');
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();

      expect(find.text('Existing Anime Result'), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );
}
