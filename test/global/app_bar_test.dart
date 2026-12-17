import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/global/widget/app_bar.dart';

bool _isBasraLogo(Widget w) =>
    w is Image &&
    w.image is AssetImage &&
    (w.image as AssetImage).assetName == 'assets/images/stsj.png';

Future<void> _pump(WidgetTester tester, CustomAppBar appBar) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => MenuState(),
      child: MaterialApp(
        home: Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: appBar,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Without a title the Basra logo stays centered', (tester) async {
    await _pump(tester, const CustomAppBar(goBack: 'menu'));

    final logo = find.byWidgetPredicate(_isBasraLogo);
    expect(logo, findsOneWidget);
    expect(tester.getCenter(logo).dx, closeTo(600, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('A given title replaces the Basra logo and starts at the left',
      (tester) async {
    await _pump(
      tester,
      const CustomAppBar(goBack: 'menu', title: Text('Own title')),
    );

    expect(find.byWidgetPredicate(_isBasraLogo), findsNothing);
    expect(find.text('Own title'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Own title')).dx, lessThan(200));
    expect(tester.takeException(), isNull);
  });
}
