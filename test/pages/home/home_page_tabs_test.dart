import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/pages/home/page.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StatefulTabCounter extends StatefulWidget {
  final int tabIndex;
  final void Function(int index) onInit;

  const _StatefulTabCounter({required this.tabIndex, required this.onInit});

  @override
  State<_StatefulTabCounter> createState() => _StatefulTabCounterState();
}

class _StatefulTabCounterState extends State<_StatefulTabCounter> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    widget.onInit(widget.tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => setState(() => _count++),
        child: Text('Tab ${widget.tabIndex} count: $_count'),
      ),
    );
  }
}

/// Tests for [HomePage] lazy tab initialization and state preservation.
void main() {
  testWidgets(
    'lazily initializes tabs and preserves state across tab switches via IndexedStack',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'anilist_access_token': 'test-token',
        'update_last_check_at': DateTime.now().millisecondsSinceEpoch,
      });
      AppNavigation.currentTab.value = 0;

      final initCounts = <int, int>{};

      await tester.pumpWidget(
        MaterialApp(
          home: HomePage(
            tabBuilderOverride: (index) => _StatefulTabCounter(
              tabIndex: index,
              onInit: (i) => initCounts[i] = (initCounts[i] ?? 0) + 1,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(initCounts[0], 1);
      expect(initCounts.containsKey(1), isFalse);
      expect(initCounts.containsKey(2), isFalse);
      expect(initCounts.containsKey(3), isFalse);
      expect(initCounts.containsKey(4), isFalse);

      await tester.tap(find.text('Tab 0 count: 0'));
      await tester.pump();
      expect(find.text('Tab 0 count: 1'), findsOneWidget);

      AppNavigation.currentTab.value = 1;
      await tester.pumpAndSettle();
      expect(initCounts[1], 1);
      expect(find.text('Tab 1 count: 0'), findsOneWidget);

      await tester.tap(find.text('Tab 1 count: 0'));
      await tester.pump();
      expect(find.text('Tab 1 count: 1'), findsOneWidget);

      AppNavigation.currentTab.value = 0;
      await tester.pumpAndSettle();
      expect(initCounts[0], 1);
      expect(initCounts[1], 1);
      expect(find.text('Tab 0 count: 1'), findsOneWidget);
      expect(find.text('Tab 1 count: 1', skipOffstage: false), findsOneWidget);
    },
  );
}
