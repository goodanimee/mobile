import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:material_ui/material_ui.dart';

/// Tests for [PagedScrollListener] notification filtering.
void main() {
  testWidgets(
    'ignores nested horizontal scrollables and metrics notifications, triggers on depth-0 vertical updates past threshold',
    (tester) async {
      var loadMoreCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 400,
              width: 300,
              child: PagedScrollListener(
                hasMore: true,
                isLoading: false,
                threshold: 100,
                onLoadMore: () => loadMoreCalls++,
                child: ListView(
                  children: [
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 20,
                        itemBuilder: (_, index) =>
                            SizedBox(width: 120, child: Text('H-$index')),
                      ),
                    ),
                    ...List.generate(
                      20,
                      (index) => SizedBox(height: 60, child: Text('V-$index')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(loadMoreCalls, 0);

      await tester.drag(find.byType(ListView).at(1), const Offset(-2000, 0));
      await tester.pump();
      expect(loadMoreCalls, 0);

      await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
      await tester.pump();
      expect(loadMoreCalls, greaterThan(0));
    },
  );

  testWidgets(
    'ignores nested vertical scrollables and triggers on depth-0 horizontal updates when axis is Axis.horizontal',
    (tester) async {
      var loadMoreCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 300,
              width: 300,
              child: PagedScrollListener(
                axis: Axis.horizontal,
                hasMore: true,
                isLoading: false,
                threshold: 100,
                onLoadMore: () => loadMoreCalls++,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    SizedBox(
                      width: 120,
                      child: ListView.builder(
                        itemCount: 20,
                        itemBuilder: (_, index) =>
                            SizedBox(height: 60, child: Text('V-$index')),
                      ),
                    ),
                    ...List.generate(
                      20,
                      (index) => SizedBox(width: 120, child: Text('H-$index')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(loadMoreCalls, 0);

      await tester.drag(find.byType(ListView).at(1), const Offset(0, -1000));
      await tester.pump();
      expect(loadMoreCalls, 0);

      await tester.drag(find.byType(ListView).first, const Offset(-2300, 0));
      await tester.pump();
      expect(loadMoreCalls, greaterThan(0));
    },
  );
}
