import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:material_ui/material_ui.dart';

class _BuildCountingBox extends StatefulWidget {
  final double height;
  final VoidCallback onBuild;

  const _BuildCountingBox({required this.height, required this.onBuild});

  @override
  State<_BuildCountingBox> createState() => _BuildCountingBoxState();
}

class _BuildCountingBoxState extends State<_BuildCountingBox> {
  @override
  Widget build(BuildContext context) {
    widget.onBuild();
    return SizedBox(width: 200, height: widget.height);
  }
}

void main() {
  group('ClampedFeedContent', () {
    testWidgets(
      'builds child once, clamps height when exceeding maxHeight, and reports overflow changes',
      (tester) async {
        var buildCount = 0;
        final overflowEvents = <bool>[];
        var enabled = true;
        late StateSetter setHostState;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  setHostState = setState;
                  return Align(
                    alignment: Alignment.topLeft,
                    child: ClampedFeedContent(
                      maxHeight: 120,
                      enabled: enabled,
                      onOverflowChanged: overflowEvents.add,
                      child: _BuildCountingBox(
                        height: 300,
                        onBuild: () => buildCount++,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();

        expect(buildCount, equals(1));
        expect(overflowEvents, equals([true]));
        expect(
          tester.getSize(find.byType(ClampedFeedContent)).height,
          equals(120),
        );

        setHostState(() => enabled = false);
        await tester.pump();
        await tester.pump();

        expect(overflowEvents, equals([true, false]));
        expect(
          tester.getSize(find.byType(ClampedFeedContent)).height,
          equals(300),
        );
      },
    );

    testWidgets('does not fire overflow callback when child fits maxHeight', (
      tester,
    ) async {
      final overflowEvents = <bool>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: ClampedFeedContent(
                maxHeight: 240,
                onOverflowChanged: overflowEvents.add,
                child: const SizedBox(width: 200, height: 80),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(overflowEvents, isEmpty);
      expect(
        tester.getSize(find.byType(ClampedFeedContent)).height,
        equals(80),
      );
    });
  });

  group('LucideHeartIcon and LucideStarIcon', () {
    testWidgets('render filled and outline states cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                LucideHeartIcon(isFilled: true, color: Colors.red, size: 20),
                LucideHeartIcon(isFilled: false, color: Colors.grey, size: 20),
                LucideStarIcon(isFilled: true, color: Colors.amber, size: 20),
                LucideStarIcon(isFilled: false, color: Colors.grey, size: 20),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(LucideHeartIcon), findsNWidgets(2));
      expect(find.byType(LucideStarIcon), findsNWidgets(2));
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(4));
      expect(tester.takeException(), isNull);
    });
  });
}
