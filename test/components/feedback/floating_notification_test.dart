import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppSettingsService.resetForTesting();
    AppNavigation.resetToastThrottles();
    FloatingNotificationService.resetForTesting();
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    AppNavigation.resetToastThrottles();
    FloatingNotificationService.resetForTesting();
  });

  Widget buildHost({
    Widget? home,
    DisplaySize displaySize = DisplaySize.normal,
  }) {
    return MaterialApp(
      navigatorKey: AppNavigation.navigatorKey,
      builder: (context, child) {
        final content = FloatingNotificationHost.builder(context, child);
        if (displaySize == DisplaySize.normal) return content;
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(
              mq.textScaler.scale(1.0) * displaySize.scaleFactor,
            ),
          ),
          child: content,
        );
      },
      home: home ?? const Scaffold(body: SizedBox.shrink()),
    );
  }

  testWidgets(
    'bottom toast shows tone-specific icon/color and auto-dismisses after hold duration',
    (tester) async {
      await tester.pumpWidget(buildHost());

      final cases = <(FloatingToastTone, IconData, Color, Duration)>[
        (FloatingToastTone.info, LucideIcons.info, borderColor, kAnimToastHold),
        (
          FloatingToastTone.success,
          LucideIcons.check,
          paletteGreen,
          kAnimToastHold,
        ),
        (
          FloatingToastTone.warning,
          LucideIcons.triangleAlert,
          scoreStar,
          kAnimToastHold,
        ),
        (
          FloatingToastTone.error,
          LucideIcons.circleAlert,
          dangerColor,
          kAnimToastLongHold,
        ),
      ];

      for (final (tone, expectedIcon, expectedColor, hold) in cases) {
        final msg = 'Toast ${tone.name}';
        FloatingNotificationService.showToast(msg, tone: tone);
        await tester.pump();
        await tester.pump(kAnimStandard);

        expect(find.text(msg), findsOneWidget);
        final iconWidget = tester.widget<Icon>(find.byIcon(expectedIcon));
        expect(iconWidget.color!.toARGB32(), equals(expectedColor.toARGB32()));

        await tester.pump(
          hold - kAnimStandard - const Duration(milliseconds: 50),
        );
        expect(find.text(msg), findsOneWidget);
        final toastWidget = tester.widget<FloatingBottomToast>(
          find.byType(FloatingBottomToast),
        );
        expect(toastWidget.opacity, 1.0);

        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(kAnimFast + const Duration(milliseconds: 50));
        expect(find.text(msg), findsNothing);
      }
    },
  );

  testWidgets(
    'bottom toast FIFO queue displays peeking shells and promotes in order',
    (tester) async {
      await tester.pumpWidget(buildHost());

      final id1 = FloatingNotificationService.showToast('First message');
      FloatingNotificationService.showToast('Second message');
      FloatingNotificationService.showToast('Third message');

      await tester.pump();
      await tester.pump(kAnimStandard);

      expect(find.text('First message'), findsOneWidget);
      expect(find.text('Second message'), findsNothing);
      expect(find.text('Third message'), findsNothing);
      expect(
        find.byKey(const ValueKey('floating_toast_peek_1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('floating_toast_peek_2')),
        findsOneWidget,
      );

      FloatingNotificationService.dismissToast(id1);
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);

      expect(find.text('First message'), findsNothing);
      expect(find.text('Second message'), findsOneWidget);
      expect(find.text('Third message'), findsNothing);
      expect(
        find.byKey(const ValueKey('floating_toast_peek_1')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('floating_toast_peek_2')), findsNothing);

      FloatingNotificationService.dismissCurrentToast();
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);

      expect(find.text('Third message'), findsOneWidget);
      expect(find.byKey(const ValueKey('floating_toast_peek_1')), findsNothing);
      expect(find.byKey(const ValueKey('floating_toast_peek_2')), findsNothing);

      FloatingNotificationService.dismissCurrentToast();
      await tester.pump();
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));

      expect(find.text('Third message'), findsNothing);
      expect(FloatingNotificationService.toastState.value.hasToast, isFalse);
    },
  );

  testWidgets(
    'bottom toast swipe down dismisses early and promotes queued message',
    (tester) async {
      await tester.pumpWidget(buildHost());

      FloatingNotificationService.showToast('Swipe me down');
      FloatingNotificationService.showToast('Queued next');
      await tester.pump();
      await tester.pump(kAnimStandard);

      expect(find.text('Swipe me down'), findsOneWidget);

      await tester.drag(find.text('Swipe me down'), const Offset(0, 60));
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);

      expect(find.text('Swipe me down'), findsNothing);
      expect(find.text('Queued next'), findsOneWidget);
    },
  );

  testWidgets(
    'top banner deck keeps newest at front, caps at 5 mid-display, tucks slots 3..4 invisibly, and auto-dismisses',
    (tester) async {
      await tester.pumpWidget(buildHost());

      final id1 = FloatingNotificationService.showBanner(
        title: 'Banner 1',
        body: 'Body 1',
      );
      final id2 = FloatingNotificationService.showBanner(
        title: 'Banner 2',
        body: 'Body 2',
      );
      final id3 = FloatingNotificationService.showBanner(
        title: 'Banner 3',
        body: 'Body 3',
      );
      final id4 = FloatingNotificationService.showBanner(
        title: 'Banner 4',
        body: 'Body 4',
      );
      final id5 = FloatingNotificationService.showBanner(
        title: 'Banner 5',
        body: 'Body 5',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);
      expect(find.byKey(ValueKey('floating_banner_$id1')), findsOneWidget);

      final id6 = FloatingNotificationService.showBanner(
        title: 'Banner 6',
        body: 'Body 6',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      expect(FloatingNotificationService.banners.value.length, 5);
      expect(
        FloatingNotificationService.banners.value.map((e) => e.id).toList(),
        equals([id6, id5, id4, id3, id2]),
      );
      expect(find.byKey(ValueKey('floating_banner_$id1')), findsNothing);
      expect(find.byKey(ValueKey('floating_banner_$id6')), findsOneWidget);
      expect(find.byKey(ValueKey('floating_banner_$id5')), findsOneWidget);
      expect(find.byKey(ValueKey('floating_banner_$id4')), findsOneWidget);
      expect(find.byKey(ValueKey('floating_banner_$id3')), findsOneWidget);
      expect(find.byKey(ValueKey('floating_banner_$id2')), findsOneWidget);

      final layer6 = tester.widget<IgnorePointer>(
        find.byKey(ValueKey('floating_banner_layer_$id6')),
      );
      final layer5 = tester.widget<IgnorePointer>(
        find.byKey(ValueKey('floating_banner_layer_$id5')),
      );
      final layer4 = tester.widget<IgnorePointer>(
        find.byKey(ValueKey('floating_banner_layer_$id4')),
      );
      final layer3 = tester.widget<IgnorePointer>(
        find.byKey(ValueKey('floating_banner_layer_$id3')),
      );
      final layer2 = tester.widget<IgnorePointer>(
        find.byKey(ValueKey('floating_banner_layer_$id2')),
      );
      expect(layer6.ignoring, isFalse);
      expect(layer5.ignoring, isTrue);
      expect(layer4.ignoring, isTrue);
      expect(layer3.ignoring, isTrue);
      expect(layer2.ignoring, isTrue);

      final banner6 = tester.widget<FloatingTopNotification>(
        find.byKey(ValueKey('floating_banner_$id6')),
      );
      final banner5 = tester.widget<FloatingTopNotification>(
        find.byKey(ValueKey('floating_banner_$id5')),
      );
      final banner4 = tester.widget<FloatingTopNotification>(
        find.byKey(ValueKey('floating_banner_$id4')),
      );
      final banner3 = tester.widget<FloatingTopNotification>(
        find.byKey(ValueKey('floating_banner_$id3')),
      );
      final banner2 = tester.widget<FloatingTopNotification>(
        find.byKey(ValueKey('floating_banner_$id2')),
      );
      expect(banner6.opacity, 1.0);
      expect(banner5.opacity, closeTo(0.78, 0.001));
      expect(banner4.opacity, closeTo(0.56, 0.001));
      expect(banner3.opacity, closeTo(0.0, 0.001));
      expect(banner2.opacity, closeTo(0.0, 0.001));

      final scale6 = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byKey(ValueKey('floating_banner_layer_$id6')),
          matching: find.byType(AnimatedScale),
        ),
      );
      final scale5 = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byKey(ValueKey('floating_banner_layer_$id5')),
          matching: find.byType(AnimatedScale),
        ),
      );
      final scale4 = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byKey(ValueKey('floating_banner_layer_$id4')),
          matching: find.byType(AnimatedScale),
        ),
      );
      final scale3 = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byKey(ValueKey('floating_banner_layer_$id3')),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scale6.scale, 1.0);
      expect(scale5.scale, 0.95);
      expect(scale4.scale, 0.90);
      expect(scale3.scale, 0.90);

      await tester.pump(
        kAnimBannerHold - kAnimStandard - const Duration(milliseconds: 50),
      );
      expect(find.byKey(ValueKey('floating_banner_$id6')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));
      expect(
        FloatingNotificationService.banners.value.map((e) => e.id).toList(),
        equals([id5, id4, id3, id2]),
      );
      expect(
        tester
            .widget<IgnorePointer>(
              find.byKey(ValueKey('floating_banner_layer_$id5')),
            )
            .ignoring,
        isFalse,
      );
      await tester.pump(kAnimStandard);
      expect(
        tester
            .widget<FloatingTopNotification>(
              find.byKey(ValueKey('floating_banner_$id5')),
            )
            .opacity,
        closeTo(1.0, 0.01),
      );
      expect(
        tester
            .widget<FloatingTopNotification>(
              find.byKey(ValueKey('floating_banner_$id3')),
            )
            .opacity,
        closeTo(0.56, 0.01),
      );
      expect(
        tester
            .widget<FloatingTopNotification>(
              find.byKey(ValueKey('floating_banner_$id2')),
            )
            .opacity,
        closeTo(0.0, 0.01),
      );

      for (final nextId in [id4, id3, id2]) {
        await tester.pump(
          kAnimBannerHold - kAnimStandard - const Duration(milliseconds: 150),
        );
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(kAnimFast + const Duration(milliseconds: 50));
        await tester.pump(kAnimStandard);
        expect(find.byKey(ValueKey('floating_banner_$nextId')), findsOneWidget);
      }
      await tester.pump(kAnimBannerHold);
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));
      expect(FloatingNotificationService.banners.value, isEmpty);
    },
  );

  testWidgets(
    'buried banner pauses timer until promoted back to front with fresh duration',
    (tester) async {
      await tester.pumpWidget(buildHost());

      final firstId = FloatingNotificationService.showBanner(
        title: 'First Banner',
        body: 'Should wait behind newer banner',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);
      await tester.pump(kAnimBannerHold - const Duration(milliseconds: 400));
      expect(find.byKey(ValueKey('floating_banner_$firstId')), findsOneWidget);

      final secondId = FloatingNotificationService.showBanner(
        title: 'Second Banner',
        body: 'Pushes first banner behind',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      await tester.pump(const Duration(milliseconds: 1000));
      expect(
        FloatingNotificationService.banners.value.map((e) => e.id).toList(),
        equals([secondId, firstId]),
      );
      expect(find.byKey(ValueKey('floating_banner_$firstId')), findsOneWidget);

      FloatingNotificationService.dismissBanner(secondId);
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);
      expect(
        FloatingNotificationService.banners.value.map((e) => e.id).toList(),
        equals([firstId]),
      );

      await tester.pump(
        kAnimBannerHold -
            kAnimFast -
            kAnimStandard -
            const Duration(milliseconds: 50),
      );
      expect(find.byKey(ValueKey('floating_banner_$firstId')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));
      expect(FloatingNotificationService.banners.value, isEmpty);
    },
  );

  testWidgets(
    'top banner supports tap callback, double-tap guard, swipe up dismiss, and horizontal swipe dismiss',
    (tester) async {
      await tester.pumpWidget(buildHost());

      var tapCount = 0;
      final id1 = FloatingNotificationService.showBanner(
        title: 'First',
        body: 'Oldest active',
      );
      final id2 = FloatingNotificationService.showBanner(
        title: 'Second',
        body: 'Middle active',
      );
      final id3 = FloatingNotificationService.showBanner(
        title: 'Third',
        body: 'Front active',
        onTap: () => tapCount++,
      );

      await tester.pump();
      await tester.pump(kAnimStandard);

      final thirdFinder = find.byKey(ValueKey('floating_banner_$id3'));
      final thirdCenter = tester.getCenter(thirdFinder);
      await tester.tapAt(thirdCenter);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tapAt(thirdCenter);
      await tester.pump(kAnimFast + kAnimStandard);
      expect(tapCount, 1);
      expect(find.byKey(ValueKey('floating_banner_$id3')), findsNothing);
      expect(
        tester
            .widget<IgnorePointer>(
              find.byKey(ValueKey('floating_banner_layer_$id2')),
            )
            .ignoring,
        isFalse,
      );

      await tester.drag(
        find.byKey(ValueKey('floating_banner_$id2')),
        const Offset(0, -60),
      );
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);
      expect(find.byKey(ValueKey('floating_banner_$id2')), findsNothing);
      expect(
        tester
            .widget<IgnorePointer>(
              find.byKey(ValueKey('floating_banner_layer_$id1')),
            )
            .ignoring,
        isFalse,
      );

      await tester.drag(
        find.byKey(ValueKey('floating_banner_$id1')),
        const Offset(120, 0),
      );
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);
      expect(find.byKey(ValueKey('floating_banner_$id1')), findsNothing);
    },
  );

  testWidgets('floating toast renders above a modal bottom sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildHost(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const SizedBox(
                      height: 600,
                      width: double.infinity,
                      child: Center(child: Text('Modal Sheet Body')),
                    ),
                  );
                },
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Modal Sheet Body'), findsOneWidget);

    AppNavigation.showToast(
      'Above modal sheet',
      tone: FloatingToastTone.success,
    );
    await tester.pump();
    await tester.pump(kAnimStandard);

    final toastFinder = find.text('Above modal sheet');
    expect(toastFinder, findsOneWidget);
    final hitResult = tester.hitTestOnBinding(tester.getCenter(toastFinder));
    final toastElement = tester.element(toastFinder);
    expect(
      hitResult.path.any((entry) => entry.target == toastElement.renderObject),
      isTrue,
    );
  });

  testWidgets(
    'frame-0 dismissal clears toast and banner cleanly without nested setState errors',
    (tester) async {
      await tester.pumpWidget(buildHost());

      final toastId = FloatingNotificationService.showToast('Frame zero toast');
      final bannerId = FloatingNotificationService.showBanner(
        title: 'Frame zero banner',
        body: 'Body',
      );
      await tester.pump();

      FloatingNotificationService.dismissToast(toastId);
      FloatingNotificationService.dismissBanner(bannerId);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Frame zero toast'), findsNothing);
      expect(find.text('Frame zero banner'), findsNothing);
    },
  );

  testWidgets(
    'clearAll and resetForTesting mid-animation with reused IDs keep fresh notifications alive',
    (tester) async {
      await tester.pumpWidget(buildHost());

      FloatingNotificationService.showToast('Old toast');
      FloatingNotificationService.showBanner(
        title: 'Old banner',
        body: 'Old body',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      FloatingNotificationService.resetForTesting();
      await tester.pump();

      FloatingNotificationService.showToast('Fresh toast');
      FloatingNotificationService.showBanner(
        title: 'Fresh banner',
        body: 'Fresh body',
      );
      await tester.pump();
      await tester.pump(kAnimFast + kAnimStandard);

      expect(find.text('Old toast'), findsNothing);
      expect(find.text('Old banner'), findsNothing);
      expect(find.text('Fresh toast'), findsOneWidget);
      expect(find.text('Fresh banner'), findsOneWidget);
    },
  );

  testWidgets(
    'empty space passes taps through when idle and when notifications are active',
    (tester) async {
      var backgroundTaps = 0;
      await tester.pumpWidget(
        buildHost(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => backgroundTaps++,
                child: const Text('Tap Through'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap Through'));
      expect(backgroundTaps, 1);

      FloatingNotificationService.showToast('Bottom active');
      FloatingNotificationService.showBanner(
        title: 'Top active',
        body: 'Banner active',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      await tester.tap(find.text('Tap Through'));
      expect(backgroundTaps, 2);
    },
  );

  testWidgets(
    'drag below threshold and drag cancel restart timers safely for toast and banner',
    (tester) async {
      await tester.pumpWidget(buildHost());

      FloatingNotificationService.showToast('Toast drag cancel');
      await tester.pump();
      await tester.pump(kAnimStandard);

      await tester.drag(find.text('Toast drag cancel'), const Offset(0, 10));
      await tester.pump();
      expect(find.text('Toast drag cancel'), findsOneWidget);

      final toastGesture = await tester.startGesture(
        tester.getCenter(find.text('Toast drag cancel')),
      );
      await toastGesture.moveBy(const Offset(0, 10));
      await toastGesture.cancel();
      await tester.pump();

      await tester.pump(kAnimToastHold);
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));
      expect(find.text('Toast drag cancel'), findsNothing);

      final bannerId = FloatingNotificationService.showBanner(
        title: 'Banner drag cancel',
        body: 'Body',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      final bannerFinder = find.byKey(ValueKey('floating_banner_$bannerId'));
      final shortDrag = await tester.startGesture(
        tester.getCenter(bannerFinder),
      );
      await shortDrag.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 200));
      await shortDrag.up();
      await tester.pump();
      expect(bannerFinder, findsOneWidget);

      final bannerGesture = await tester.startGesture(
        tester.getCenter(bannerFinder),
      );
      await bannerGesture.moveBy(const Offset(20, 0));
      await bannerGesture.cancel();
      await tester.pump();

      await tester.pump(kAnimBannerHold);
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));
      expect(bannerFinder, findsNothing);
    },
  );

  testWidgets(
    'mid-drag dismissal by service does not throw or resurrect timer',
    (tester) async {
      await tester.pumpWidget(buildHost());

      final toastId = FloatingNotificationService.showToast('Mid drag toast');
      final bannerId = FloatingNotificationService.showBanner(
        title: 'Mid drag banner',
        body: 'Body',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      final toastGesture = await tester.startGesture(
        tester.getCenter(find.text('Mid drag toast')),
      );
      final bannerGesture = await tester.startGesture(
        tester.getCenter(find.byKey(ValueKey('floating_banner_$bannerId'))),
      );
      await toastGesture.moveBy(const Offset(0, 12));
      await bannerGesture.moveBy(const Offset(0, -12));
      await tester.pump();

      FloatingNotificationService.dismissToast(toastId);
      FloatingNotificationService.dismissBanner(bannerId);
      await tester.pump();
      await toastGesture.up();
      await bannerGesture.up();
      await tester.pump(kAnimFast + const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(find.text('Mid drag toast'), findsNothing);
      expect(find.text('Mid drag banner'), findsNothing);
    },
  );

  testWidgets(
    'FloatingTopNotification tints leading badge background with custom accentColor',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FloatingTopNotification(
              title: 'Accent test',
              body: 'Body',
              accentColor: paletteGreen,
            ),
          ),
        ),
      );

      final badgeContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.byIcon(LucideIcons.bell),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = badgeContainer.decoration! as BoxDecoration;
      expect(decoration.color, equals(paletteGreen.withValues(alpha: 0.16)));
    },
  );

  testWidgets(
    'switching DisplaySize live preserves FloatingNotificationHost and active notifications',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            final hostedChild = FloatingNotificationHost.builder(
              context,
              child,
            );
            return ValueListenableBuilder<DisplaySize>(
              valueListenable: AppSettingsService.displaySize,
              builder: (context, size, innerChild) {
                final mq = MediaQuery.of(context);
                return MediaQuery(
                  data: size == DisplaySize.normal
                      ? mq
                      : mq.copyWith(
                          textScaler: TextScaler.linear(
                            mq.textScaler.scale(1.0) * size.scaleFactor,
                          ),
                        ),
                  child: innerChild!,
                );
              },
              child: hostedChild,
            );
          },
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );

      final hostStateBefore = tester.state(
        find.byType(FloatingNotificationHost),
      );
      FloatingNotificationService.showToast('Persist across scale');
      await tester.pump();
      await tester.pump(kAnimStandard);

      await AppSettingsService.setDisplaySize(DisplaySize.huge);
      await tester.pump();
      expect(
        identical(
          hostStateBefore,
          tester.state(find.byType(FloatingNotificationHost)),
        ),
        isTrue,
      );
      expect(find.text('Persist across scale'), findsOneWidget);

      await AppSettingsService.setDisplaySize(DisplaySize.normal);
      await tester.pump();
      expect(
        identical(
          hostStateBefore,
          tester.state(find.byType(FloatingNotificationHost)),
        ),
        isTrue,
      );
      expect(find.text('Persist across scale'), findsOneWidget);
    },
  );

  testWidgets(
    'disposing FloatingNotificationHost cancels active toast and banner timers cleanly',
    (tester) async {
      await tester.pumpWidget(buildHost());

      FloatingNotificationService.showToast('Disposed toast');
      FloatingNotificationService.showBanner(
        title: 'Disposed banner',
        body: 'Body',
      );
      await tester.pump();
      await tester.pump(kAnimStandard);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'long text in top banner and bottom toast renders without overflow at 360x780 huge display size',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildHost(displaySize: DisplaySize.huge));

      FloatingNotificationService.showBanner(
        title:
            'A very long notification title that should safely truncate with ellipsis',
        body:
            'Episode 12 of an exceptionally long anime title is now available for watching across all devices.',
        timestamp: '12m ago',
      );
      FloatingNotificationService.showToast(
        'A very long bottom toast error message that explains what happened cleanly without overflowing.',
        tone: FloatingToastTone.error,
      );

      await tester.pump();
      await tester.pump(kAnimStandard);

      expect(tester.takeException(), isNull);
      expect(find.byType(FloatingTopNotification), findsOneWidget);
      expect(find.byType(FloatingBottomToast), findsOneWidget);
    },
  );

  testWidgets(
    'BackdropFilter never has an Opacity, AnimatedOpacity, or FadeTransition ancestor',
    (tester) async {
      await tester.pumpWidget(buildHost());

      FloatingNotificationService.showToast('Toast 1');
      FloatingNotificationService.showToast('Toast 2');
      FloatingNotificationService.showToast('Toast 3');
      FloatingNotificationService.showBanner(title: 'B1', body: 'Body 1');
      FloatingNotificationService.showBanner(title: 'B2', body: 'Body 2');
      FloatingNotificationService.showBanner(title: 'B3', body: 'Body 3');

      for (final step in [
        Duration.zero,
        const Duration(milliseconds: 50),
        kAnimStandard,
      ]) {
        await tester.pump(step);
        final hostFinder = find.byType(FloatingNotificationHost);
        final blurFinder = find.descendant(
          of: hostFinder,
          matching: find.byType(BackdropFilter),
        );
        if (step > Duration.zero) {
          expect(blurFinder, findsWidgets);
        }
        expect(
          find.ancestor(of: blurFinder, matching: find.byType(Opacity)),
          findsNothing,
        );
        expect(
          find.ancestor(of: blurFinder, matching: find.byType(AnimatedOpacity)),
          findsNothing,
        );
        expect(
          find.ancestor(of: blurFinder, matching: find.byType(FadeTransition)),
          findsNothing,
        );
      }
    },
  );

  testWidgets(
    'FloatingTopNotification renders right-side portrait and circular thumbnails, baseline timestamp, and stays overflow-free at huge display size',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildHost(
          displaySize: DisplaySize.huge,
          home: const Scaffold(
            body: Column(
              children: [
                FloatingTopNotification(
                  title:
                      'A very long anime notification title that must truncate cleanly',
                  body:
                      'Episode 12 of 24 aired with a longer description that wraps cleanly without overflow.',
                  timestamp: 'now',
                  icon: LucideIcons.tv,
                  accentColor: paletteGreen,
                  imageUrl: 'https://example.com/cover.jpg',
                ),
                SizedBox(height: 12),
                FloatingTopNotification(
                  title: 'TestUser',
                  body: 'Replied to your activity.',
                  timestamp: '2m',
                  icon: LucideIcons.messageCircle,
                  accentColor: borderColor,
                  imageUrl: 'https://example.com/avatar.png',
                  isCircularImage: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);

      final scale = controlScale(
        tester.element(find.byType(FloatingTopNotification).first),
      );
      final portrait = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.foregroundDecoration is BoxDecoration &&
              (w.foregroundDecoration! as BoxDecoration).borderRadius ==
                  BorderRadius.circular(10),
        ),
      );
      expect(portrait.constraints?.maxWidth, closeTo(48 * scale, 0.1));
      expect(portrait.constraints?.maxHeight, closeTo(66 * scale, 0.1));

      final avatar = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.foregroundDecoration is BoxDecoration &&
              (w.foregroundDecoration! as BoxDecoration).borderRadius ==
                  BorderRadius.circular(999),
        ),
      );
      expect(avatar.constraints?.maxWidth, closeTo(46 * scale, 0.1));
      expect(avatar.constraints?.maxHeight, closeTo(46 * scale, 0.1));

      final headerRow = tester.widget<Row>(
        find
            .ancestor(of: find.text('TestUser'), matching: find.byType(Row))
            .first,
      );
      expect(headerRow.crossAxisAlignment, CrossAxisAlignment.baseline);
      expect(headerRow.textBaseline, TextBaseline.alphabetic);
      expect(
        find.ancestor(
          of: find.text('TestUser'),
          matching: find.byType(Flexible),
        ),
        findsOneWidget,
      );

      final bannerFinder = find.byType(FloatingTopNotification);
      final blurFinder = find.descendant(
        of: bannerFinder,
        matching: find.byType(BackdropFilter),
      );
      expect(blurFinder, findsNWidgets(2));
      expect(
        find.descendant(of: bannerFinder, matching: find.byType(Opacity)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: bannerFinder,
          matching: find.byType(AnimatedOpacity),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: bannerFinder,
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    },
  );
}
