import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/html/html_anilist_link_card.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = (_) async => null;
  });

  tearDown(() {
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.clearMemoryCache();
  });

  testWidgets(
    'HtmlAnilistLinkCard renders URL with %25 in slug without throwing',
    (tester) async {
      const rawUrl = 'https://anilist.co/anime/12345/100%25-Mob-Psycho';
      final target = AnilistUrlParser.parse(rawUrl)!;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HtmlAnilistLinkCard(rawUrl: rawUrl, target: target),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('100% Mob Psycho'), findsOneWidget);
    },
  );
}
