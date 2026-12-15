import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('showAppConfirmationDialog', () {
    Widget buildHarness({
      required String confirmLabel,
      required ValueChanged<bool> onResult,
    }) {
      return MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final confirmed = await showAppConfirmationDialog(
                    context,
                    title: 'Clear App Cache',
                    message:
                        'Remove cached API responses and images from this device?',
                    confirmLabel: confirmLabel,
                  );
                  onResult(confirmed);
                },
                child: const Text('Open Dialog'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'returns true on confirm, false on cancel or barrier tap, and has zero overflow at 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final results = <bool>[];
        await tester.pumpWidget(
          buildHarness(confirmLabel: 'Clear Cache', onResult: results.add),
        );

        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.widgetWithText(TextButton, 'Clear Cache'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(results, equals(<bool>[true, false, false]));
      },
    );
  });
}
