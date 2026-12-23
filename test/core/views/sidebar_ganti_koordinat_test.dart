import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/core/views/components/collapsible_sidebar.dart';

void main() {
  Future<void> openTools(WidgetTester tester, String company) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'CompanyName': company,
      'EntryLevelID': '00',
      'STSJ': true,
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MenuState()),
          ChangeNotifierProvider(create: (_) => PtModel()),
        ],
        child: const MaterialApp(home: Scaffold(body: CollapsibleSidebar())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Lists Ganti Koordinat under Tools on STSJ', (tester) async {
    await openTools(tester, 'STSJ');

    // The arrow at the right of the Tools row opens its list.
    final toolsRow =
        find.ancestor(of: find.text('Tools'), matching: find.byType(Row)).first;
    await tester.tap(find
        .descendant(of: toolsRow, matching: find.byType(Icon))
        .last);
    await tester.pumpAndSettle();

    expect(find.text('Ganti Koordinat'), findsOneWidget);
  });
}
