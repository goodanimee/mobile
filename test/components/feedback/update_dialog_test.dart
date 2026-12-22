import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('UpdateDialog', () {
    testWidgets(
      'Download Now handles empty and malformed URLs without throwing',
      (tester) async {
        for (final release in const [
          ReleaseInfo(tagName: 'v0.12.0', htmlUrl: '', apkDownloadUrl: '   '),
          ReleaseInfo(
            tagName: 'v0.12.0',
            htmlUrl: '://bad-url',
            apkDownloadUrl: '',
          ),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => UpdateDialog.show(context, release),
                      child: const Text('Show'),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Show'));
          await tester.pumpAndSettle();

          expect(find.byType(UpdateDialog), findsOneWidget);

          await tester.tap(find.text('Download Now'));
          await tester.pumpAndSettle();

          expect(find.byType(UpdateDialog), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
