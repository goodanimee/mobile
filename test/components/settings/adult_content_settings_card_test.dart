import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
  });

  tearDown(AppSettingsService.resetForTesting);

  group('AdultContentSettingsCard', () {
    testWidgets(
      'hides 18+ sub-options when master is OFF, aligns switches and tree gaps when ON, and shows AniList sync icons',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: AdultContentSettingsCard(),
              ),
            ),
          ),
        );

        expect(find.text('Show 18+ Content'), findsOneWidget);
        expect(find.byType(AnilistSyncIcon), findsOneWidget);
        expect(find.text('AniList'), findsNothing);
        expect(find.text('App-only'), findsNothing);
        expect(find.text('Include in Search by Default'), findsNothing);
        expect(find.text("Show Others' 18+ Activities"), findsNothing);
        expect(find.text('Include in Discover & Top Charts'), findsNothing);
        expect(find.byType(Switch), findsOneWidget);

        await tester.tap(find.byType(Switch).first);
        await tester.pumpAndSettle();

        expect(find.text('Include in Search by Default'), findsOneWidget);
        expect(find.text("Show Others' 18+ Activities"), findsOneWidget);
        expect(find.text('Include in Discover & Top Charts'), findsOneWidget);
        expect(find.byType(AnilistSyncIcon), findsNWidgets(3));
        expect(find.text('AniList'), findsNothing);
        expect(find.text('App-only'), findsNothing);

        final discoverRow = find
            .ancestor(
              of: find.text('Include in Discover & Top Charts'),
              matching: find.byType(Column),
            )
            .first;
        expect(
          find.descendant(
            of: discoverRow,
            matching: find.byType(AnilistSyncIcon),
          ),
          findsNothing,
        );

        final switches = find.byType(Switch);
        expect(switches, findsNWidgets(4));

        final right0 = tester.getTopRight(switches.at(0)).dx;
        final right1 = tester.getTopRight(switches.at(1)).dx;
        final right2 = tester.getTopRight(switches.at(2)).dx;
        final right3 = tester.getTopRight(switches.at(3)).dx;
        expect(right1, closeTo(right0, 0.5));
        expect(right2, closeTo(right0, 0.5));
        expect(right3, closeTo(right0, 0.5));

        final masterRect = tester.getRect(
          find.text('Enable adult anime and manga across the app'),
        );
        final sub1TitleRect = tester.getRect(
          find.text('Include in Search by Default'),
        );
        final sub1SubRect = tester.getRect(
          find.text('Show 18+ results without toggling the Adult filter'),
        );
        final sub2TitleRect = tester.getRect(
          find.text("Show Others' 18+ Activities"),
        );
        final sub2SubRect = tester.getRect(
          find.text("Show other users' adult updates in feeds and stories"),
        );
        final sub3TitleRect = tester.getRect(
          find.text('Include in Discover & Top Charts'),
        );
        final sub3SubRect = tester.getRect(
          find.text('Allow 18+ media in Home Discover and Top Charts'),
        );

        final masterToSub1Gap = sub1TitleRect.top - masterRect.bottom;
        final sub1ToSub2Gap = sub2TitleRect.top - sub1SubRect.bottom;
        final sub2ToSub3Gap = sub3TitleRect.top - sub2SubRect.bottom;
        expect(masterToSub1Gap, greaterThan(sub1ToSub2Gap));
        expect(sub1ToSub2Gap, closeTo(sub2ToSub3Gap, 0.5));

        for (final entry in [
          (
            title: 'Include in Search by Default',
            titleRect: sub1TitleRect,
            subRect: sub1SubRect,
          ),
          (
            title: "Show Others' 18+ Activities",
            titleRect: sub2TitleRect,
            subRect: sub2SubRect,
          ),
          (
            title: 'Include in Discover & Top Charts',
            titleRect: sub3TitleRect,
            subRect: sub3SubRect,
          ),
        ]) {
          final titleFinder = find.text(entry.title);
          final intrinsicAncestors = find.ancestor(
            of: titleFinder,
            matching: find.byType(IntrinsicHeight),
          );
          final rowFinder = intrinsicAncestors.first;
          final outerRowFinder = intrinsicAncestors.at(1);
          final rowSwitchFinder = find.descendant(
            of: outerRowFinder,
            matching: find.byType(Switch),
          );
          expect(rowSwitchFinder, findsOneWidget);
          final switchCenterY = tester.getCenter(rowSwitchFinder).dy;
          final textCenterY = (entry.titleRect.top + entry.subRect.bottom) / 2;
          expect(switchCenterY, closeTo(textCenterY, 2.0));

          final branchPaintFinder = find.descendant(
            of: rowFinder,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  treeBranchYForTesting(widget.painter) != null,
            ),
          );
          expect(branchPaintFinder, findsOneWidget);
          expect(tester.getSize(branchPaintFinder).width, equals(26.0));
          expect(
            tester.getTopLeft(branchPaintFinder).dy,
            closeTo(entry.titleRect.top, 0.5),
          );
          expect(
            tester.getBottomLeft(branchPaintFinder).dy,
            greaterThanOrEqualTo(entry.subRect.bottom - 0.5),
          );

          final branchY = treeBranchYForTesting(
            tester.widget<CustomPaint>(branchPaintFinder).painter,
          );
          expect(branchY, isNotNull);

          final titleText = tester.widget<Text>(titleFinder);
          final firstLineHeight =
              titleText.style!.fontSize! * (titleText.style!.height ?? 1.0);
          final branchGlobalY =
              tester.getTopLeft(branchPaintFinder).dy + branchY!;
          expect(branchGlobalY, greaterThan(entry.titleRect.top));
          expect(branchGlobalY, lessThan(entry.subRect.top));
          expect(
            branchGlobalY,
            closeTo(entry.titleRect.top + firstLineHeight / 2, 0.5),
          );
        }

        await tester.tap(switches.at(3));
        await tester.pumpAndSettle();
        expect(AppSettingsService.includeAdultContentInDiscover.value, isTrue);

        await tester.tap(switches.at(1));
        await tester.pumpAndSettle();
        expect(AppSettingsService.includeAdultContentInSearch.value, isTrue);

        await tester.tap(switches.at(2));
        await tester.pumpAndSettle();
        expect(AppSettingsService.displayAdultActivities.value, isTrue);
      },
    );
  });
}
