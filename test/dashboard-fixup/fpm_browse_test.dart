import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stsj/dashboard-fixup/services/api.dart';

/// Runs [body] against a fake server that always answers [response], and
/// collects what was sent. All records here are made up.
Future<T> _withServer<T>(
  Map<String, dynamic> response,
  Future<T> Function() body, [
  List<http.Request>? sent,
]) {
  return http.runWithClient(
    body,
    () => MockClient((request) async {
      sent?.add(request);
      return http.Response(jsonEncode(response), 200);
    }),
  );
}

void main() {
  const notification = {
    'MemberID': '1',
    'MemberName': 'TEST MEMBER',
    'PhoneNo': '800000000',
    'EmailAddress': '',
    'SysDate': '2026-12-11',
    'BSName': 'TEST BENGKEL',
    'TransDate': '2026-04-22',
    'UnitID': 'TEST UNIT',
    'PlateNo': 'X 1 XX',
  };

  test('Reminder and survey call their own endpoints', () async {
    final sent = <http.Request>[];
    const response = {
      'Msg': 'Sukses',
      'Code': '100',
      'Data': [notification],
    };

    final reminders = await _withServer(
        response, () => SampApi.getReminderServiceNotifications('', ''), sent);
    await _withServer(
        response,
        () =>
            SampApi.getSurveyKepuasanNotifications('2026-01-01', '2026-01-31'),
        sent);

    expect(sent.map((r) => r.url.pathSegments.last), [
      'BrowseReminderServiceNotification',
      'BrowseSurveyKepuasanNotification',
    ]);
    expect(jsonDecode(sent[0].body), {'BeginDate': '', 'EndDate': ''});
    expect(jsonDecode(sent[1].body),
        {'BeginDate': '2026-01-01', 'EndDate': '2026-01-31'});

    final row = reminders.single;
    expect(row.memberId, '1');
    expect(row.bsName, 'TEST BENGKEL');
    expect(row.unitId, 'TEST UNIT');
    expect(row.plateNo, 'X 1 XX');
    expect(row.sysDate, '2026-12-11');
    expect(row.transDate, '2026-04-22');
  });

  test('Voucher sends the status and reads camelCase keys too', () async {
    final sent = <http.Request>[];

    final vouchers = await _withServer({
      'code': '100',
      'data': [
        {'memberID': '1', 'voucherNo': 'AAA-BBB', 'voucherStatus': 'USED'},
      ],
    }, () => SampApi.getRedeemedVouchers('', '', 'USED'), sent);

    expect(jsonDecode(sent.single.body)['VoucherStatus'], 'USED');
    expect(vouchers.single.voucherNo, 'AAA-BBB');
    expect(vouchers.single.voucherStatus, 'USED');
    expect(vouchers.single.refNo, '');
  });

  test('A failed code throws the server message', () async {
    await expectLater(
      _withServer({'Msg': 'Gagal', 'Code': '200', 'Data': null},
          () => SampApi.getRedeemedVouchers('', '', '')),
      throwsA('Gagal'),
    );
  });

  group('Workshop names', () {
    // All records here are made up.
    const envelope = {
      'Msg': 'Sukses',
      'Code': '100',
      'Data': [
        {'BSName': 'FixUP MOTO - TEST B', 'Active': true, 'Lat': 0},
        {'BSName': ' FixUP MOTO - TEST A ', 'Active': false, 'Lat': -7.3},
        {'BSName': 'FixUP MOTO - TEST B', 'Active': true, 'Lat': 1.5},
        {'BSName': '   ', 'Active': true, 'Lat': 1.5},
        {'Active': true},
      ],
    };

    Future<List<String>> askFor(String body, [List<http.Request>? sent]) {
      return http.runWithClient(
        SampApi.getWorkshopNames,
        () => MockClient((request) async {
          sent?.add(request);
          return http.Response(body, 200);
        }),
      );
    }

    test('asks the master list for the workshops and sorts the names',
        () async {
      final sent = <http.Request>[];

      final names = await askFor(jsonEncode(envelope), sent);

      expect(sent.single.method, 'POST');
      expect(sent.single.url.path, '/apiSAMP/Master');
      expect(jsonDecode(sent.single.body), {'Jenis': 'BRANCHSHOP'});
      // Trimmed, without repeats, blanks or records with no name; an integer
      // coordinate and an inactive workshop do not matter.
      expect(names, ['FixUP MOTO - TEST A', 'FixUP MOTO - TEST B']);
    });

    test('also reads a body that is a JSON string holding the JSON', () async {
      final names = await askFor(jsonEncode(jsonEncode(envelope)));

      expect(names, ['FixUP MOTO - TEST A', 'FixUP MOTO - TEST B']);
    });

    test('An error answered with HTTP 200 throws the server message', () async {
      await expectLater(
        askFor(jsonEncode({'Msg': 'Error : TEST', 'Code': '404', 'Data': []})),
        throwsA('Error : TEST'),
      );
    });

    test('A real HTTP error throws too', () async {
      await expectLater(
        http.runWithClient(
          SampApi.getWorkshopNames,
          () => MockClient((request) async => http.Response('', 500)),
        ),
        throwsA(startsWith('500')),
      );
    });
  });
}
