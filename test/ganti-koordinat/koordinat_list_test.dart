import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stsj/ganti-koordinat/pages/koordinat_list.dart';
import 'package:stsj/ganti-koordinat/services/koordinat_service.dart';

/// What the fake server holds and received.
double _storedLat = -7;
final List<Map<String, dynamic>> _modified = [];

/// Whether a modify request is rejected, accepted but ignored, or applied.
String _modifyMode = 'apply';

/// Answers like the API: one store for `C1`, no data for any other ID.
final _client = MockClient((request) async {
  final body = jsonDecode(request.body) as Map<String, dynamic>;
  expect(body['CompanyID'], 'STSJ');
  if (request.url.path == '/SIS/Customer/ModifyCoordinate') {
    _modified.add(body);
    if (_modifyMode == 'apply') _storedLat = (body['Lat'] as num).toDouble();
    final code = _modifyMode == 'reject' ? '200' : '100';
    return http.Response(jsonEncode({'Code': code, 'Msg': ''}), 200);
  }
  if (body['CustomerID'] == 'ERR') return http.Response('', 500);

  final found = body['CustomerID'] == 'C1';
  return http.Response(
    jsonEncode({
      'Msg': found ? 'Sukses' : 'No Data',
      'Code': '100',
      'Data': [
        if (found)
          {
            'CustomerID': 'C1',
            'CName': 'TOKO CONTOH',
            'CAddress': 'JL. CONTOH NO. 1',
            'CCity': 'JL. CONTOH NO. 1',
            'Lat': _storedLat,
            'Lng': 112.7,
            'GMap': 'https://maps.google.com/?q=-7,112.7',
            'Detail': [
              {'EmployeeID': 'E1', 'EName': 'SALESMAN CONTOH', 'Lat': 1.5},
            ],
          },
      ],
    }),
    200,
  );
});

void main() {
  setUp(() {
    _storedLat = -7;
    _modifyMode = 'apply';
    _modified.clear();
  });

  Future<void> pumpList(WidgetTester tester, {double width = 1400}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KoordinatList(service: KoordinatService(client: _client)),
        ),
      ),
    );
  }

  Future<void> search(WidgetTester tester, String customerId) async {
    await tester.enterText(find.byKey(const Key('searchStore')), customerId);
    await tester.tap(find.byTooltip('Cari'));
    await tester.pumpAndSettle();
  }

  // The search bar is the first text field on the page.
  Finder latitude() => find.byType(TextField).at(1);

  testWidgets('Searches by Customer ID and shows the visits', (tester) async {
    await pumpList(tester);
    expect(find.textContaining('Masukkan Customer ID'), findsOneWidget);

    await search(tester, ' c1 ');
    expect(find.text('TOKO CONTOH'), findsOneWidget);
    expect(find.text('Kunjungan Salesman (1)'), findsOneWidget);
    expect(find.text('SALESMAN CONTOH'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));

    await search(tester, 'C2');
    expect(find.text('Toko C2 tidak ditemukan.'), findsOneWidget);
    expect(find.text('TOKO CONTOH'), findsNothing);

    await search(tester, 'ERR');
    expect(find.text('Gagal memuat data. Coba lagi'), findsOneWidget);
  });

  testWidgets('Fits a narrow screen', (tester) async {
    await pumpList(tester, width: 360);
    await search(tester, 'C1');
    expect(tester.takeException(), isNull);
  });

  FilledButton button(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  Future<void> save(WidgetTester tester, String value) async {
    await tester.enterText(latitude(), value);
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  testWidgets('Sends only valid changes and confirms them', (tester) async {
    await pumpList(tester);
    await search(tester, 'C1');
    expect(button(tester).onPressed, isNull);

    await tester.enterText(latitude(), '-91');
    await tester.pump();
    expect(find.text('Latitude tidak valid'), findsOneWidget);
    expect(button(tester).onPressed, isNull);

    await save(tester, '-7.3');
    expect(_modified.single, {
      'CompanyID': 'STSJ',
      'CustomerID': 'C1',
      'Lat': -7.3,
      'Lng': 112.7,
    });
    expect(find.text('Koordinat TOKO CONTOH disimpan.'), findsOneWidget);
    expect(button(tester).onPressed, isNull);
  });

  testWidgets('Reports a rejected save', (tester) async {
    _modifyMode = 'reject';
    await pumpList(tester);
    await search(tester, 'C1');

    await save(tester, '-7.3');
    expect(find.textContaining('Gagal menyimpan'), findsOneWidget);
    expect(button(tester).onPressed, isNotNull);
  });

  testWidgets('Does not claim success when the server kept the old value',
      (tester) async {
    _modifyMode = 'ignore';
    await pumpList(tester);
    await search(tester, 'C1');

    await save(tester, '-7.3');
    expect(find.textContaining('belum dapat dipastikan'), findsOneWidget);
    expect(button(tester).onPressed, isNotNull);
  });
}
