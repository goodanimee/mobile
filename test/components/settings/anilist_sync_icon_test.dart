import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'AnilistSyncIcon tooltip animates without Opacity/FadeTransition around MatteGlassSurface and dismisses cleanly',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: AnilistSyncIcon())),
        ),
      );

      expect(find.byType(MatteGlassSurface), findsNothing);

      await tester.tap(find.byType(AnilistSyncIcon));
      await tester.pump();
      await tester.pump(kAnimFast ~/ 2);

      final glassFinder = find.byType(MatteGlassSurface);
      expect(glassFinder, findsOneWidget);
      final tooltipRoot = find.ancestor(
        of: glassFinder,
        matching: find.byType(CustomSingleChildLayout),
      );
      expect(tooltipRoot, findsOneWidget);
      expect(
        find.descendant(of: tooltipRoot, matching: find.byType(Opacity)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: tooltipRoot,
          matching: find.byType(AnimatedOpacity),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: tooltipRoot, matching: find.byType(FadeTransition)),
        findsNothing,
      );

      await tester.pumpAndSettle();
      expect(
        find.text('This setting syncs with your Anilist account'),
        findsOneWidget,
      );

      await tester.tap(find.byType(AnilistSyncIcon));
      await tester.pump();
      await tester.pump(kAnimFast ~/ 2);
      expect(find.byType(MatteGlassSurface), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(MatteGlassSurface), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(AnilistSyncIcon));
      await tester.pumpAndSettle();
      expect(find.byType(MatteGlassSurface), findsOneWidget);

      await tester.pump(kAnimTooltipHold);
      await tester.pumpAndSettle();
      expect(find.byType(MatteGlassSurface), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
