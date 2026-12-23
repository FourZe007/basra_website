import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/dashboard-fixup/models/redeemed_voucher_model.dart';
import 'package:stsj/dashboard-fixup/models/service_notification_model.dart';
import 'package:stsj/dashboard-fixup/pages/fpm_browse_page.dart';
import 'package:stsj/dashboard-fixup/pages/fpm_browse_pages.dart';
import 'package:stsj/dashboard-fixup/widgets/fpm_date_field.dart';
import 'package:stsj/dashboard-fixup/widgets/fpm_select_field.dart';
import 'package:stsj/global/globalVar.dart';

Future<void> _pump(WidgetTester tester, Widget page, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => MenuState(),
      child: MaterialApp(home: page),
    ),
  );
  await tester.pumpAndSettle();
}

/// All records here are made up.
ServiceNotification _notification(int i) => ServiceNotification(
      memberId: 'M${i % 3}',
      memberName: 'TEST MEMBER $i',
      phoneNo: '800000$i',
      emailAddress: '',
      sysDate: '2026-12-11',
      bsName: 'BENGKEL ${i % 2}',
      transDate: '2026-04-22',
      unitId: 'TEST UNIT',
      plateNo: 'X $i XX',
    );

RedeemedVoucher _voucher(String status) => RedeemedVoucher(
      memberId: '1',
      memberName: 'TEST MEMBER',
      phoneNo: '800000',
      emailAddress: '',
      transDate: '2026-04-22',
      voucherNo: 'AAA-BBB',
      voucherName: 'TEST VOUCHER',
      expirationDate: '2026-12-31',
      refNo: '',
      voucherStatus: status,
    );

/// A common phone width. Tests draw text in a font far wider than the real
/// ones, so narrower widths report overflows in buttons that fit in the app.
const Size _phone = Size(412, 800);

void main() {
  testWidgets('CARI DATA loads the rows, 15 per page, and RESET clears them',
      (tester) async {
    final statusesSent = <String>[];

    await _pump(
      tester,
      FpmBrowsePage<int>(
        title: 'Test',
        columns: [BrowseColumn('NAMA', (row) => 'row $row')],
        statuses: const ['VALID', 'USED'],
        fetch: (beginDate, endDate, status) async {
          statusesSent.add(status);
          return List.generate(20, (i) => i + 1);
        },
      ),
      const Size(1400, 1400),
    );
    expect(find.text('Belum Ada Data yang Ditampilkan'), findsOneWidget);

    await tester.tap(find.text('CARI DATA'));
    await tester.pumpAndSettle();
    expect(statusesSent, ['VALID']);
    expect(find.text('1 - 15 dari 20'), findsOneWidget);
    expect(find.text('20 Data'), findsOneWidget);
    expect(find.text('row 15'), findsOneWidget);
    expect(find.text('row 16'), findsNothing);
    expect(find.text('Periode: Semua Tanggal'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(find.text('16 - 20 dari 20'), findsOneWidget);
    expect(find.text('row 16'), findsOneWidget);
    // Row numbers go on across pages.
    expect(find.text('16'), findsOneWidget);

    await tester.tap(find.text('RESET'));
    await tester.pumpAndSettle();
    expect(find.text('Belum Ada Data yang Ditampilkan'), findsOneWidget);
    expect(find.text('row 16'), findsNothing);
  });

  testWidgets('A search without rows says so, and a failed one warns',
      (tester) async {
    var fail = false;

    await _pump(
      tester,
      FpmBrowsePage<int>(
        title: 'Test',
        columns: [BrowseColumn('NAMA', (row) => 'row $row')],
        fetch: (beginDate, endDate, status) async {
          if (fail) throw 'Gagal memuat';
          return <int>[];
        },
      ),
      const Size(1400, 1000),
    );

    await tester.tap(find.text('CARI DATA'));
    await tester.pumpAndSettle();
    expect(find.text('Data Tidak Ditemukan'), findsOneWidget);

    fail = true;
    await tester.tap(find.text('CARI DATA'));
    await tester.pumpAndSettle();
    expect(find.text('WARNING'), findsOneWidget);
    expect(find.text('Gagal memuat'), findsOneWidget);
    expect(find.text('Belum Ada Data yang Ditampilkan'), findsOneWidget);
  });

  testWidgets('A picked date is kept, shown in the search and cleared by RESET',
      (tester) async {
    final sent = <(String, String)>[];

    await _pump(
      tester,
      FpmBrowsePage<int>(
        title: 'Test',
        columns: [BrowseColumn('NAMA', (row) => 'row $row')],
        fetch: (beginDate, endDate, status) async {
          sent.add((beginDate, endDate));
          return [1];
        },
      ),
      const Size(1400, 1000),
    );
    expect(find.text('Tanggal awal'), findsOneWidget);

    await tester.tap(find.text('Tanggal awal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal awal'), findsNothing);
    expect(find.byTooltip('Hapus tanggal'), findsOneWidget);

    await tester.tap(find.text('CARI DATA'));
    await tester.pumpAndSettle();
    expect(sent.single.$1, matches(RegExp(r'^\d{4}-\d{2}-15$')));
    expect(sent.single.$2, '');
    expect(find.textContaining('Mulai 15-'), findsOneWidget);

    await tester.tap(find.text('RESET'));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal awal'), findsOneWidget);
  });

  testWidgets('Each menu page lays out on desktop and phone widths',
      (tester) async {
    for (final size in const [Size(1400, 900), _phone]) {
      for (final (page, title) in const [
        (ReminderServicePage(), 'Reminder Service'),
        (SurveyKepuasanPage(), 'Survey Kepuasan'),
        (RedeemedVoucherPage(), 'Redeemed Voucher'),
      ]) {
        await _pump(tester, page, size);

        expect(find.text(title), findsOneWidget);
        expect(find.text('Daftar $title'), findsOneWidget);
        expect(find.text('CARI DATA'), findsOneWidget);
        expect(find.text('RESET'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$title at $size');
      }
    }
  });

  testWidgets('The title and FixUp logo sit in the app bar, not under it',
      (tester) async {
    bool isAsset(Widget w, String name) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == name;

    for (final size in const [Size(1400, 900), _phone]) {
      await _pump(tester, const ReminderServicePage(), size);

      final appBar = find.byType(AppBar);
      Finder inBar(Finder f) => find.descendant(of: appBar, matching: f);

      expect(inBar(find.text('Reminder Service')), findsOneWidget);
      expect(inBar(find.text('FixUP Moto')), findsOneWidget);
      expect(
        inBar(find.byWidgetPredicate(
            (w) => isAsset(w, 'assets/images/FixUp-Logo.png'))),
        findsOneWidget,
      );

      // No Basra logo, and the title is not repeated anywhere else.
      expect(
        find.byWidgetPredicate((w) => isAsset(w, 'assets/images/stsj.png')),
        findsNothing,
      );
      expect(find.text('Reminder Service'), findsOneWidget);
      expect(find.text('FixUP Moto'), findsOneWidget);

      // The page starts right below the 56 px bar, with no header row.
      expect(
        tester.getTopLeft(find.byType(SingleChildScrollView).first).dy,
        56,
        reason: 'at $size',
      );

      // The title is at the start, next to the back button or menu.
      final title = tester.getTopLeft(inBar(find.text('Reminder Service')));
      expect(title.dx, lessThan(size.width / 3), reason: 'at $size');

      expect(tester.takeException(), isNull, reason: 'at $size');
    }
  });

  testWidgets('On a phone with a real username the logo gives way to the title',
      (tester) async {
    GlobalVar.username = 'ELYAS KAMBUNO';
    addTearDown(() => GlobalVar.username = '');

    // 412, not 360: the test font makes the filter buttons overflow below it.
    for (final size in const [_phone]) {
      await _pump(tester, const RedeemedVoucherPage(), size);

      final appBar = find.byType(AppBar);
      expect(
        find.descendant(of: appBar, matching: find.text('Redeemed Voucher')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: appBar, matching: find.text('FixUP Moto')),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate((w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName ==
                'assets/images/FixUp-Logo.png'),
        findsNothing,
        reason: 'at $size',
      );
      expect(tester.takeException(), isNull, reason: 'at $size');
    }

    // With room to spare the logo is back.
    await _pump(tester, const RedeemedVoucherPage(), const Size(1400, 900));
    expect(
      find.byWidgetPredicate((w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/images/FixUp-Logo.png'),
      findsOneWidget,
    );
  });

  testWidgets('A long title is cut short instead of overflowing the app bar',
      (tester) async {
    await _pump(
      tester,
      FpmBrowsePage<int>(
        title: 'A Very Long Page Title That Does Not Fit In The App Bar At All',
        columns: [BrowseColumn('NAMA', (row) => 'row $row')],
        fetch: (_, __, ___) async => const [],
      ),
      _phone,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('The notification table and its summary fit every width',
      (tester) async {
    for (final size in const [Size(1400, 900), _phone]) {
      await _pump(
        tester,
        FpmBrowsePage<ServiceNotification>(
          title: 'Reminder Service',
          columns: notificationColumns,
          summaries: notificationSummaries,
          fetch: (_, __, ___) async =>
              List.generate(6, (i) => _notification(i + 1)),
        ),
        size,
      );

      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      // One column for the workshop and the transaction date, and no
      // system date (2026-12-11).
      expect(find.text('BENGKEL / TGL TRANSAKSI'), findsOneWidget);
      expect(find.text('TGL TRANSAKSI'), findsNothing);
      expect(find.text('TGL SISTEM'), findsNothing);
      expect(find.textContaining('Des 2026'), findsNothing);
      expect(find.text('BENGKEL 1'), findsWidgets);
      expect(find.text('TEST MEMBER 1'), findsOneWidget);
      // Rows without an email show a dash instead of a blank.
      expect(find.text('-'), findsWidgets);
      expect(find.text('22 Apr 2026'), findsNWidgets(6));
      // 6 rows, 3 different members and 2 different workshops.
      expect(find.text('6'), findsWidgets);
      expect(find.text('Member Unik'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'at $size');
    }
  });

  testWidgets('The voucher table shows status badges and counts them',
      (tester) async {
    for (final size in const [Size(1400, 900), _phone]) {
      await _pump(
        tester,
        FpmBrowsePage<RedeemedVoucher>(
          title: 'Redeemed Voucher',
          columns: voucherColumns,
          summaries: voucherSummaries,
          statuses: const ['SEMUA'],
          fetch: (_, __, ___) async =>
              [_voucher('VALID'), _voucher('VALID'), _voucher('EXPIRED')],
        ),
        size,
      );

      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      expect(find.text('VALID'), findsNWidgets(2));
      expect(find.text('EXPIRED'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
      expect(find.text('Valid'), findsOneWidget);
      expect(find.text('Expired'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'at $size');
    }
  });

  group('Filters on the loaded rows', () {
    FpmBrowsePage<ServiceNotification> page(
      Future<List<ServiceNotification>> Function() fetch,
    ) {
      return FpmBrowsePage<ServiceNotification>(
        title: 'Reminder Service',
        columns: notificationColumns,
        summaries: notificationSummaries,
        searchText: (row) => '${row.memberName}\n${row.plateNo}',
        option: BrowseOption('BENGKEL', (row) => row.bsName),
        fetch: (_, __, ___) => fetch(),
      );
    }

    // Members 1-6 in BENGKEL 1, 0, 1, 0, 1, 0.
    Future<List<ServiceNotification>> sixRows() async =>
        List.generate(6, (i) => _notification(i + 1));

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
    }

    Future<void> pickWorkshop(WidgetTester tester, String name) async {
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    testWidgets('The search box narrows rows, paging and cards at once',
        (tester) async {
      var calls = 0;
      await _pump(
        tester,
        page(() {
          calls++;
          return sixRows();
        }),
        const Size(1400, 1400),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      expect(find.text('6 Data'), findsOneWidget);

      // Typed in lower case; the box and the match ignore the case.
      await search(tester, 'member 3');
      expect(find.text('TEST MEMBER 3'), findsOneWidget);
      expect(find.text('TEST MEMBER 1'), findsNothing);
      expect(find.text('1 dari 6 Data'), findsOneWidget);
      expect(find.text('1 - 1 dari 1'), findsOneWidget);

      // The plate number is searched too, but not across two fields.
      await search(tester, 'X 5 XX');
      expect(find.text('TEST MEMBER 5'), findsOneWidget);
      await search(tester, 'MEMBER 3X 3');
      expect(find.text('Tidak Ada Data yang Cocok'), findsOneWidget);

      await search(tester, '');
      expect(find.text('6 Data'), findsOneWidget);
      expect(calls, 1, reason: 'filtering must not call the API again');
    });

    testWidgets('The workshop dropdown lists the workshops of the data',
        (tester) async {
      await _pump(tester, page(sixRows), const Size(1400, 1400));
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      for (final name in ['SEMUA', 'BENGKEL 0', 'BENGKEL 1']) {
        expect(find.text(name), findsWidgets, reason: name);
      }
      await tester.tap(find.text('BENGKEL 1').last);
      await tester.pumpAndSettle();

      expect(find.text('TEST MEMBER 1'), findsOneWidget);
      expect(find.text('TEST MEMBER 3'), findsOneWidget);
      expect(find.text('TEST MEMBER 5'), findsOneWidget);
      expect(find.text('TEST MEMBER 2'), findsNothing);
      expect(find.text('3 dari 6 Data'), findsOneWidget);

      // Both filters apply together.
      await search(tester, 'member 3');
      expect(find.text('TEST MEMBER 3'), findsOneWidget);
      expect(find.text('TEST MEMBER 1'), findsNothing);
      await search(tester, 'member 2');
      expect(find.text('Tidak Ada Data yang Cocok'), findsOneWidget);
    });

    testWidgets('Filtering goes back to the first page', (tester) async {
      await _pump(
        tester,
        FpmBrowsePage<int>(
          title: 'Test',
          columns: [BrowseColumn('NAMA', (row) => 'row $row')],
          searchText: (row) => 'row $row',
          fetch: (_, __, ___) async => List.generate(20, (i) => i + 1),
        ),
        const Size(1400, 1400),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      expect(find.text('16 - 20 dari 20'), findsOneWidget);

      // ROW 1, ROW 10 .. ROW 19: 11 rows, all on the first page.
      await search(tester, 'row 1');
      expect(find.text('1 - 11 dari 11'), findsOneWidget);
    });

    testWidgets('CARI DATA keeps the search and drops a missing workshop',
        (tester) async {
      var call = 0;
      await _pump(
        tester,
        page(() async {
          call++;
          final all = await sixRows();
          // The second search has no BENGKEL 1 in it.
          return call == 1
              ? all
              : all.where((r) => r.bsName == 'BENGKEL 0').toList();
        }),
        const Size(1400, 1400),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      await pickWorkshop(tester, 'BENGKEL 1');
      await search(tester, 'test');
      expect(find.text('3 dari 6 Data'), findsOneWidget);

      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      expect(call, 2);
      expect(find.text('3 Data'), findsOneWidget);
      expect(find.text('TEST MEMBER 2'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'TEST',
      );
      // Back to "SEMUA", which is the one shown in the closed dropdown.
      expect(find.text('SEMUA'), findsOneWidget);
    });

    testWidgets('RESET clears the search box and the workshop', (tester) async {
      await _pump(tester, page(sixRows), const Size(1400, 1400));
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      await pickWorkshop(tester, 'BENGKEL 0');
      await search(tester, 'member 2');
      expect(find.text('1 dari 6 Data'), findsOneWidget);

      await tester.tap(find.text('RESET'));
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Data yang Ditampilkan'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(find.text('SEMUA'), findsOneWidget);

      // Searching again shows all rows, so nothing was left filtered.
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      expect(find.text('6 Data'), findsOneWidget);
    });
  });

  group('Workshop dropdown from the master list', () {
    // Rows: members 1-6 in BENGKEL 1, 0, 1, 0, 1, 0.
    Future<List<ServiceNotification>> sixRows() async =>
        List.generate(6, (i) => _notification(i + 1));

    FpmBrowsePage<ServiceNotification> page({
      required Future<List<String>> Function() loadChoices,
      Future<List<ServiceNotification>> Function()? fetch,
    }) {
      return FpmBrowsePage<ServiceNotification>(
        title: 'Reminder Service',
        columns: notificationColumns,
        option: BrowseOption(
          'BENGKEL',
          (row) => row.bsName,
          loadChoices: loadChoices,
        ),
        fetch: (_, __, ___) => (fetch ?? sixRows)(),
      );
    }

    /// The texts of the dropdown's choices, which are opened and closed again.
    Future<List<String>> choices(WidgetTester tester) async {
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      final texts = [
        for (final item in tester.widgetList<DropdownMenuItem<String>>(
          find.byType(DropdownMenuItem<String>),
        ))
          (item.child as Text).data!,
      ];
      await tester.tap(find.text('SEMUA').last);
      await tester.pumpAndSettle();
      return texts.toSet().toList();
    }

    Future<void> pick(WidgetTester tester, String name) async {
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    testWidgets('lists every workshop before any search, then adds the rows\'',
        (tester) async {
      await _pump(
        tester,
        page(loadChoices: () async => ['bengkel 0', 'BENGKEL 9']),
        const Size(1400, 1400),
      );

      // Nothing was searched, yet both master workshops can be picked.
      expect(await choices(tester), ['SEMUA', 'bengkel 0', 'BENGKEL 9']);

      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      // BENGKEL 1 is only in the rows; BENGKEL 0 is the master's 'bengkel 0'
      // in other letters, so it is listed once with the master's spelling.
      expect(
        await choices(tester),
        ['SEMUA', 'bengkel 0', 'BENGKEL 1', 'BENGKEL 9'],
      );
    });

    testWidgets(
        'matches rows whatever the case, and a workshop with no rows '
        'shows the no-match message', (tester) async {
      await _pump(
        tester,
        page(loadChoices: () async => ['bengkel 0', 'BENGKEL 9']),
        const Size(1400, 1400),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      await pick(tester, 'bengkel 0');
      expect(find.text('TEST MEMBER 2'), findsOneWidget);
      expect(find.text('TEST MEMBER 4'), findsOneWidget);
      expect(find.text('TEST MEMBER 1'), findsNothing);
      expect(find.text('3 dari 6 Data'), findsOneWidget);

      await pick(tester, 'BENGKEL 9');
      expect(find.text('Tidak Ada Data yang Cocok'), findsOneWidget);
    });

    testWidgets('keeps a picked workshop that the next search has no rows for',
        (tester) async {
      var call = 0;
      await _pump(
        tester,
        page(
          loadChoices: () async => ['BENGKEL 1', 'BENGKEL 9'],
          fetch: () async {
            call++;
            final all = await sixRows();
            return call == 1
                ? all
                : all.where((r) => r.bsName == 'BENGKEL 0').toList();
          },
        ),
        const Size(1400, 1400),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      await pick(tester, 'BENGKEL 1');
      expect(find.text('3 dari 6 Data'), findsOneWidget);

      // BENGKEL 1 is in the master list, so it is still a choice: no fallback
      // to SEMUA, just no rows for it.
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      expect(find.text('Tidak Ada Data yang Cocok'), findsOneWidget);
      expect(find.text('SEMUA'), findsNothing);
    });

    testWidgets('falls back to the rows\' workshops when the list fails',
        (tester) async {
      await _pump(
        tester,
        page(loadChoices: () async => throw 'TIME OUT'),
        const Size(1400, 1400),
      );
      expect(tester.takeException(), isNull);
      expect(await choices(tester), ['SEMUA']);

      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      expect(await choices(tester), ['SEMUA', 'BENGKEL 0', 'BENGKEL 1']);
    });

    testWidgets('RESET goes back to the master list alone', (tester) async {
      await _pump(
        tester,
        page(loadChoices: () async => ['BENGKEL 9']),
        const Size(1400, 1400),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();
      expect(await choices(tester),
          ['SEMUA', 'BENGKEL 0', 'BENGKEL 1', 'BENGKEL 9']);

      await tester.tap(find.text('RESET'));
      await tester.pumpAndSettle();
      expect(await choices(tester), ['SEMUA', 'BENGKEL 9']);
    });
  });

  group('Redeemed Voucher status filter', () {
    /// Opens the page against a fake server that records what it is asked.
    Future<void> run(
      WidgetTester tester,
      List<http.Request> sent,
      Future<void> Function() body,
    ) {
      return http.runWithClient(
        body,
        () => MockClient((request) async {
          sent.add(request);
          return http.Response(
              jsonEncode({'Code': '100', 'Msg': 'Sukses', 'Data': []}), 200);
        }),
      );
    }

    Future<List<String>> choices(WidgetTester tester) async {
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      final texts = [
        for (final item in tester.widgetList<DropdownMenuItem<String>>(
          find.byType(DropdownMenuItem<String>),
        ))
          (item.child as Text).data!,
      ];
      await tester.tap(find.text('SEMUA').last);
      await tester.pumpAndSettle();
      return texts.toSet().toList();
    }

    testWidgets('SEMUA is the first choice and the one preselected',
        (tester) async {
      final sent = <http.Request>[];

      await run(tester, sent, () async {
        await _pump(tester, const RedeemedVoucherPage(), _phone);

        // The closed dropdown shows SEMUA.
        expect(find.text('SEMUA'), findsOneWidget);
        expect(find.text('VALID'), findsNothing);
        expect(await choices(tester), ['SEMUA', 'VALID', 'EXPIRED', 'USED']);

        await tester.tap(find.text('CARI DATA'));
        await tester.pumpAndSettle();
      });

      // SEMUA means no status filter on the server.
      expect(jsonDecode(sent.last.body)['VoucherStatus'], '');
    });

    testWidgets('another status is sent as it is, and RESET returns to SEMUA',
        (tester) async {
      final sent = <http.Request>[];

      await run(tester, sent, () async {
        await _pump(tester, const RedeemedVoucherPage(), _phone);

        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('USED').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('CARI DATA'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('RESET'));
        await tester.pumpAndSettle();
        expect(find.text('SEMUA'), findsOneWidget);
        expect(find.text('USED'), findsNothing);
      });

      expect(jsonDecode(sent.last.body)['VoucherStatus'], 'USED');
    });
  });

  group('Table card height', () {
    final card = find.byKey(const ValueKey('fpm-table-card'));

    // Space under the content: the page padding.
    const bottomPadding = 18.0;

    double bottomOf(WidgetTester tester) => tester.getBottomLeft(card).dy;

    double scrollExtent(WidgetTester tester) => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .maxScrollExtent;

    FpmBrowsePage<int> page(int rows) => FpmBrowsePage<int>(
          title: 'Test',
          columns: [BrowseColumn('NAMA', (row) => 'row $row')],
          fetch: (_, __, ___) async => List.generate(rows, (i) => i + 1),
        );

    testWidgets('with no data the card reaches the bottom without scrolling',
        (tester) async {
      for (final size in const [Size(1400, 900), Size(1400, 1300)]) {
        await _pump(tester, page(0), size);

        expect(bottomOf(tester), closeTo(size.height - bottomPadding, 1),
            reason: 'at $size');
        expect(scrollExtent(tester), closeTo(0, 0.5), reason: 'at $size');
        expect(tester.takeException(), isNull, reason: 'at $size');
      }
    });

    testWidgets('the empty message stays in the middle of the taller card',
        (tester) async {
      await _pump(tester, page(0), const Size(1400, 1300));

      final message = tester.getCenter(find.text('Belum Ada Data yang '
          'Ditampilkan'));
      final cardTop = tester.getTopLeft(card).dy;
      final cardBottom = bottomOf(tester);

      // Below the card title and above the bottom, with room on both sides.
      expect(message.dy, greaterThan(cardTop + 150));
      expect(message.dy, lessThan(cardBottom - 100));
    });

    testWidgets('on a phone it never stops short of the bottom',
        (tester) async {
      await _pump(tester, page(0), _phone);

      expect(bottomOf(tester),
          greaterThanOrEqualTo(_phone.height - bottomPadding - 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a few rows still fill the screen, many rows scroll',
        (tester) async {
      await _pump(tester, page(3), const Size(1400, 1300));
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      expect(find.text('row 3'), findsOneWidget);
      expect(bottomOf(tester), closeTo(1300 - bottomPadding, 1));
      expect(scrollExtent(tester), closeTo(0, 0.5));

      await _pump(tester, page(20), const Size(1400, 900));
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      expect(find.text('row 15'), findsOneWidget);
      expect(scrollExtent(tester), greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing the filter card gives its room to the table card',
        (tester) async {
      const size = Size(1400, 900);
      await _pump(tester, page(0), size);
      final heightOpen = tester.getSize(card).height;

      await tester.tap(find.text('Filter Pencarian'));
      await tester.pumpAndSettle();

      expect(tester.getSize(card).height, greaterThan(heightOpen + 50));
      expect(bottomOf(tester), closeTo(size.height - bottomPadding, 1));
      expect(scrollExtent(tester), closeTo(0, 0.5));
    });

    testWidgets('resizing the window follows', (tester) async {
      await _pump(tester, page(0), const Size(1400, 900));
      expect(bottomOf(tester), closeTo(900 - bottomPadding, 1));

      tester.view.physicalSize = const Size(1400, 1100);
      await tester.pumpAndSettle();

      expect(bottomOf(tester), closeTo(1100 - bottomPadding, 1));
    });
  });

  group('Filter layout', () {
    double top(WidgetTester tester, String label) =>
        tester.getTopLeft(find.text(label)).dy;
    double left(WidgetTester tester, String label) =>
        tester.getTopLeft(find.text(label)).dx;

    testWidgets('wide: one row, search takes the rest, the others are short',
        (tester) async {
      await _pump(tester, const ReminderServicePage(), const Size(1400, 900));

      // Pencarian | Bengkel | Rentang Tanggal, left to right on one line.
      expect(top(tester, 'BENGKEL'), top(tester, 'PENCARIAN'));
      expect(top(tester, 'RENTANG TANGGAL'), top(tester, 'PENCARIAN'));
      expect(left(tester, 'PENCARIAN'), lessThan(left(tester, 'BENGKEL')));
      expect(
          left(tester, 'BENGKEL'), lessThan(left(tester, 'RENTANG TANGGAL')));

      expect(tester.getSize(find.byType(TextField)).width, greaterThan(400));
      expect(tester.getSize(find.byType(FpmSelectField)).width, 250);
      for (final date in tester.widgetList(find.byType(FpmDateField))) {
        expect(
          tester.getSize(find.byWidget(date)).width,
          inInclusiveRange(120, 175),
        );
      }
    });

    testWidgets('medium: search on its own row, short fields below it',
        (tester) async {
      await _pump(tester, const ReminderServicePage(), const Size(900, 900));

      expect(top(tester, 'BENGKEL'), greaterThan(top(tester, 'PENCARIAN')));
      expect(top(tester, 'RENTANG TANGGAL'), top(tester, 'BENGKEL'));
      expect(tester.getSize(find.byType(FpmSelectField)).width, 250);
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone: one field per row, as wide as the card',
        (tester) async {
      await _pump(tester, const ReminderServicePage(), _phone);

      expect(top(tester, 'BENGKEL'), greaterThan(top(tester, 'PENCARIAN')));
      expect(
        top(tester, 'RENTANG TANGGAL'),
        greaterThan(top(tester, 'BENGKEL')),
      );
      expect(
        tester.getSize(find.byType(FpmSelectField)).width,
        greaterThan(300),
      );
      // The two dates still fit side by side.
      final dates = find.byType(FpmDateField);
      expect(
        tester.getTopLeft(dates.first).dy,
        tester.getTopLeft(dates.last).dy,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the pager sits at the far right of the table header',
        (tester) async {
      await _pump(
        tester,
        FpmBrowsePage<int>(
          title: 'Test',
          columns: [BrowseColumn('NAMA', (row) => 'row $row')],
          fetch: (_, __, ___) async => [1, 2, 3],
        ),
        const Size(1400, 900),
      );
      await tester.tap(find.text('CARI DATA'));
      await tester.pumpAndSettle();

      // The card ends 24 px from the window edge, with 20 px inside it.
      expect(
        tester.getTopRight(find.byIcon(Icons.chevron_right_rounded)).dx,
        greaterThan(1300),
      );
      expect(
        tester.getTopLeft(find.text('Daftar Test')).dx,
        lessThan(120),
      );
    });

    testWidgets('vouchers: Status takes the middle slot', (tester) async {
      await _pump(tester, const RedeemedVoucherPage(), const Size(1400, 900));

      expect(top(tester, 'STATUS'), top(tester, 'PENCARIAN'));
      expect(top(tester, 'RENTANG TANGGAL'), top(tester, 'PENCARIAN'));
      expect(left(tester, 'STATUS'), lessThan(left(tester, 'RENTANG TANGGAL')));
      expect(find.text('BENGKEL'), findsNothing);
      expect(tester.getSize(find.byType(FpmSelectField)).width, 170);
    });
  });
}
