import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/relation_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('RelationCard long-press callbacks', () {
    testWidgets('invokes onLongPress in single-tap mode', (tester) async {
      var longPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 110,
              child: RelationCard(
                imageUrl: '',
                title: 'Single Mode Media',
                subtitle: 'TV',
                onTap: () {},
                onLongPress: () => longPressed = true,
              ),
            ),
          ),
        ),
      );

      await tester.longPress(find.text('Single Mode Media'));
      await tester.pump();
      expect(longPressed, isTrue);
    });

    testWidgets(
      'independently invokes onLongPress on left body and onRightLongPress on right image in dual-tap mode',
      (tester) async {
        var leftLongPressed = false;
        var rightLongPressed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 110,
                child: RelationCard(
                  imageUrl: 'default.jpg',
                  rightImageUrl: 'default.jpg',
                  title: 'Character Name',
                  subtitle: 'Media Title',
                  onTap: () {},
                  onLongPress: () => leftLongPressed = true,
                  onRightTap: () {},
                  onRightLongPress: () => rightLongPressed = true,
                ),
              ),
            ),
          ),
        );

        await tester.longPress(find.text('Character Name'));
        await tester.pump();
        expect(leftLongPressed, isTrue);
        expect(rightLongPressed, isFalse);

        leftLongPressed = false;
        await tester.longPressAt(const Offset(330, 55));
        await tester.pump();
        expect(rightLongPressed, isTrue);
        expect(leftLongPressed, isFalse);
      },
    );
  });
}
