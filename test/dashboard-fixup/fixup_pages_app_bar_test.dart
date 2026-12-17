import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/booking-service/booking_service_main.dart';
import 'package:stsj/booking-service/state_management/state_admin.dart';
import 'package:stsj/booking-service/state_management/state_workshop.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard1_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard2_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard3_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard4_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard5_page.dart';
import 'package:stsj/dashboard-fixup/pages/import_excel.dart';

bool _isAsset(Widget w, String name) =>
    w is Image &&
    w.image is AssetImage &&
    (w.image as AssetImage).assetName == name;

/// Opens [page] wide enough for the logo and returns once it has had time to
/// start. No server answers in tests, so pages show their load failure.
Future<void> _open(WidgetTester tester, Widget page) async {
  SharedPreferences.setMockInitialValues({'UserID': 'TEST', 'adminid': 'TEST'});
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        // Dashboards 2-4 read the date picked in the export dialog.
        ChangeNotifierProvider(
          create: (_) => MenuState()
            ..fpmDateFilter = '2026-12-17'
            ..workshopName = 'TEST BENGKEL',
        ),
        ChangeNotifierProvider(create: (_) => AdminState()),
        ChangeNotifierProvider(create: (_) => WorkshopState()),
      ],
      child: MaterialApp(home: page),
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  const pages = <(String, Widget, String, String)>[
    ('Dashboard1Page', Dashboard1Page(), 'FPM Dashboard', 'FixUP Moto'),
    ('Dashboard2Page', Dashboard2Page(), 'Daily Bengkel', 'FixUP Moto'),
    ('Dashboard3Page', Dashboard3Page(), 'Daily Mekanik', 'FixUP Moto'),
    ('Dashboard4Page', Dashboard4Page(), 'Monthly Bengkel', 'FixUP Moto'),
    ('Dashboard5Page', Dashboard5Page(), 'FPM Member Report', 'FixUP Moto'),
    ('ImportExcel', ImportExcel(), 'Import Excel', 'FixUP Moto'),
    (
      'BookingServiceMainPage',
      BookingServiceMainPage(),
      'Booking Service',
      'FixUP Moto - Admin'
    ),
  ];

  for (final (name, page, title, subtitle) in pages) {
    testWidgets('$name has the FixUp logo and "$title" in the app bar',
        (tester) async {
      await _open(tester, page);

      final bar = find.byType(AppBar);
      Finder inBar(Finder f) => find.descendant(of: bar, matching: f);

      expect(inBar(find.text(title)), findsOneWidget);
      expect(inBar(find.text(subtitle)), findsOneWidget);
      expect(
        inBar(find.byWidgetPredicate(
            (w) => _isAsset(w, 'assets/images/FixUp-Logo.png'))),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate((w) => _isAsset(w, 'assets/images/stsj.png')),
        findsNothing,
        reason: 'the Basra logo is replaced',
      );
    });
  }

  testWidgets(
      'Booking Service keeps its tabs and drops the logo row under '
      'the bar', (tester) async {
    await _open(tester, const BookingServiceMainPage());

    expect(find.text('Daftar Booking'), findsOneWidget);
    expect(find.text('Buat Akun Member'), findsOneWidget);
    expect(find.text('Status WhatsApp'), findsOneWidget);

    // The only FixUp logo left is the one in the app bar.
    expect(
      find.byWidgetPredicate(
          (w) => _isAsset(w, 'assets/images/FixUp-Logo.png')),
      findsOneWidget,
    );
    // The tabs sit right under the 56 px bar, not under a header row.
    expect(tester.getTopLeft(find.byType(TabBar)).dy, lessThan(56 + 12));
  });

  testWidgets('The Booking Service filter cards draw without assertions',
      (tester) async {
    // The workshop tab only draws its two cards once the branch list loads.
    // All of this is made up.
    final branches = jsonEncode({
      'Code': '100',
      'Msg': 'Sukses',
      'Data': [
        {
          'Branch': 'T01',
          'Shop': 'TEST01',
          'BSName': 'FixUP MOTO - TEST',
          'BSAddress': 'Jalan Contoh 1',
          'OperasionalHours': '08.00 - 17.00',
          'PhoneNo': '800000',
          'Active': true,
          'Lat': 0.5,
          'Lng': 0.5,
        },
      ],
    });

    await http.runWithClient(
      () async {
        await _open(tester, const BookingServiceMainPage());

        // "Daftar Booking": an expansion tile inside a coloured box, which
        // asserted in debug builds before it got its own Material.
        expect(find.text('Filter Pencarian Booking'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Daftar Booking');

        // "Daftar Bengkel & Booking": two more of them.
        await tester.tap(find.text('Daftar Bengkel & Booking'));
        // Switch the tab, let the branch list load, then draw it.
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(find.text('Daftar Bengkel'), findsOneWidget);
        expect(find.text('Cek Status Booking'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Daftar Bengkel');
      },
      () => MockClient((request) async => http.Response(branches, 200)),
    );
  });
}
