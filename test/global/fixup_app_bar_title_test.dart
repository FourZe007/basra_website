import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stsj/global/widget/fixup_app_bar_title.dart';

bool _isFixUpLogo(Widget w) =>
    w is Image &&
    w.image is AssetImage &&
    (w.image as AssetImage).assetName == 'assets/images/FixUp-Logo.png';

/// Puts the title in a slot of the given width, like an app bar does.
Future<void> _pump(WidgetTester tester, double slotWidth,
    {String subtitle = 'FixUP Moto'}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: slotWidth,
            height: 56,
            child: FixUpAppBarTitle(
              title: 'Redeemed Voucher',
              subtitle: subtitle,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('With room it shows the logo, the title and "FixUP Moto"',
      (tester) async {
    await _pump(tester, 400);

    expect(find.byWidgetPredicate(_isFixUpLogo), findsOneWidget);
    expect(find.text('Redeemed Voucher'), findsOneWidget);
    expect(find.text('FixUP Moto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A different subtitle replaces "FixUP Moto"', (tester) async {
    await _pump(tester, 400, subtitle: 'FixUP Moto - Admin');

    expect(find.text('FixUP Moto - Admin'), findsOneWidget);
    expect(find.text('FixUP Moto'), findsNothing);
  });

  testWidgets('Short on room it drops the logo and keeps both texts',
      (tester) async {
    await _pump(tester, FixUpAppBarTitle.logoMinWidth - 1);

    expect(find.byWidgetPredicate(_isFixUpLogo), findsNothing);
    expect(find.text('Redeemed Voucher'), findsOneWidget);
    expect(find.text('FixUP Moto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('At the limit the logo is still shown', (tester) async {
    await _pump(tester, FixUpAppBarTitle.logoMinWidth);

    expect(find.byWidgetPredicate(_isFixUpLogo), findsOneWidget);
  });

  testWidgets('Almost no room cuts the text instead of overflowing',
      (tester) async {
    await _pump(tester, 40);

    expect(tester.takeException(), isNull);
  });
}
