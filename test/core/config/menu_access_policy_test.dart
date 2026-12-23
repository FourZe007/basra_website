import 'package:flutter_test/flutter_test.dart';
import 'package:stsj/core/config/menu_access_policy.dart';
import 'package:stsj/core/models/AuthModel/user_access.dart';
import 'package:stsj/dashboard-fixup/utilities/fpm_dashboard.dart';
import 'package:stsj/router/router_const.dart';

ModelUserAccess _access(String category, String menuNumber, {int allowView = 1}) {
  return ModelUserAccess(
    category: category,
    menuNumber: menuNumber,
    menuName: menuNumber,
    isAllowView: allowView,
    isAllowEdit: 0,
  );
}

void main() {
  group('MenuAccessPolicy - EntryLevelID 36', () {
    test('STSJ shows Dashboard Sparepart STSJ and no SAMP menus', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '36',
        companyCode: 'STSJ',
        headerList: const ['SALES ACTIVITY'],
        subHeaderList: const ['120'],
      );

      expect(policy.canViewCategory('DASHBOARD'), isTrue);
      expect(policy.canViewCategory('SALES ACTIVITY'), isFalse);

      for (final entry in MenuAccessPolicy.companyScopedRoutes.entries) {
        if (entry.value != 'SAMP') continue;
        expect(
          policy.canViewDashboardItem(
            routeName: entry.key,
            accessCode: MenuAccessPolicy.sampFpmAccessCode,
          ),
          isFalse,
          reason: '${entry.key} belongs to SAMP',
        );
        expect(policy.canOpenRoute(entry.key), isFalse);
      }
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartstsj,
          accessCode: MenuAccessPolicy.sparepartStsjAccessCode,
        ),
        isTrue,
      );
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartsamp,
          accessCode: MenuAccessPolicy.sparepartSampAccessCode,
        ),
        isFalse,
      );

      expect(
        policy.resolveInitialMenu([_access('SALES ACTIVITY', '120')]),
        equals('dashboard'),
      );
      expect(policy.resolveActiveMenu('activity'), equals('dashboard'));
    });

    test('SAMP shows Delivery/Picking/Packing, FPM, Booking Service, and Dashboard Sparepart SAMP', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '36',
        companyCode: 'SAMP',
        headerList: const ['DASHBOARD'],
        subHeaderList: const ['003', '004', '005', '006', '007'],
      );

      expect(policy.canViewCategory('DASHBOARD'), isTrue);
      expect(policy.canViewCategory('SALES ACTIVITY'), isFalse);

      for (final entry in [
        (RoutesConstant.delivery, '003'),
        (RoutesConstant.deliveryApproval, '006'),
        (RoutesConstant.deliveryMonthly, '007'),
        (RoutesConstant.picking, '004'),
        (RoutesConstant.packing, '005'),
        (RoutesConstant.fpm1stDashboard, MenuAccessPolicy.sampFpmAccessCode),
        (RoutesConstant.fpmImportExcel, MenuAccessPolicy.sampFpmAccessCode),
        (RoutesConstant.bookingService, MenuAccessPolicy.sampFpmAccessCode),
        (RoutesConstant.dashboardSparepartsamp, MenuAccessPolicy.sparepartSampAccessCode),
      ]) {
        expect(
          policy.canViewDashboardItem(routeName: entry.$1, accessCode: entry.$2),
          isTrue,
          reason: 'Expected ${entry.$1} (${entry.$2}) to be visible on SAMP',
        );
      }

      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartstsj,
          accessCode: MenuAccessPolicy.sparepartStsjAccessCode,
        ),
        isFalse,
      );
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.salesDashboard,
          accessCode: '000',
        ),
        isFalse,
      );
    });

    test('SAMP still shows Dashboard Sparepart SAMP when SAMP DataDT uses a different EntryLevelID', () {
      final policyWithLoginLevel = MenuAccessPolicy(
        entryLevelId: '15',
        loginEntryLevelId: '36',
        companyCode: 'SAMP',
        headerList: const ['DASHBOARD'],
        subHeaderList: const ['003', '004', '005', '006', '007'],
      );

      expect(
        policyWithLoginLevel.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartsamp,
          accessCode: MenuAccessPolicy.sparepartSampAccessCode,
        ),
        isTrue,
      );
      expect(
        policyWithLoginLevel.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartstsj,
          accessCode: MenuAccessPolicy.sparepartStsjAccessCode,
        ),
        isFalse,
      );

      final policyWithSubHeader121 = MenuAccessPolicy(
        entryLevelId: '15',
        companyCode: 'SAMP',
        headerList: const ['DASHBOARD', 'SALES ACTIVITY'],
        subHeaderList: const ['003', '121'],
      );

      expect(
        policyWithSubHeader121.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartsamp,
          accessCode: MenuAccessPolicy.sparepartSampAccessCode,
        ),
        isTrue,
      );
    });

    test('Other PT does not show Dashboard Sparepart STSJ or SAMP', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '36',
        companyCode: 'RSSM',
        headerList: const ['DASHBOARD'],
        subHeaderList: const ['003'],
      );

      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartstsj,
          accessCode: MenuAccessPolicy.sparepartStsjAccessCode,
        ),
        isFalse,
      );
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.dashboardSparepartsamp,
          accessCode: MenuAccessPolicy.sparepartSampAccessCode,
        ),
        isFalse,
      );
    });
  });

  group('MenuAccessPolicy - Other EntryLevelIDs', () {
    test('EntryLevelID 50 only sees Booking Service inside Dashboard', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '50',
        companyCode: 'SAMP',
        headerList: const ['DASHBOARD', 'INFORMATION', 'TOOLS'],
        subHeaderList: const ['000', '003', '300', '400'],
      );

      expect(policy.canViewCategory('DASHBOARD'), isTrue);
      expect(policy.canViewCategory('INFORMATION'), isFalse);
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.bookingService,
          accessCode: MenuAccessPolicy.sampFpmAccessCode,
        ),
        isTrue,
      );
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.fpm1stDashboard,
          accessCode: MenuAccessPolicy.sampFpmAccessCode,
        ),
        isFalse,
      );
      expect(policy.resolveActiveMenu('report'), equals('dashboard'));
    });

    test('EntryLevelID 53 and 00 retain Sales Activity without duplicating Sparepart in Dashboard', () {
      for (final level in ['53', '00']) {
        final policy = MenuAccessPolicy(
          entryLevelId: level,
          companyCode: 'STSJ',
          headerList: const ['DASHBOARD', 'SALES ACTIVITY'],
          subHeaderList: const ['000', '100', '120', '121'],
        );

        expect(policy.canViewSalesActivity, isTrue);
        expect(policy.canViewCategory('SALES ACTIVITY'), isTrue);
        expect(policy.canViewSalesActivityItem('120'), isTrue);
        expect(policy.canViewSalesActivityItem('121'), isFalse);
        expect(policy.canOpenRoute(RoutesConstant.dashboardSparepartstsj), isTrue);
        expect(policy.canOpenRoute(RoutesConstant.dashboardSparepartsamp), isFalse);
        expect(
          policy.canViewDashboardItem(
            routeName: RoutesConstant.dashboardSparepartstsj,
            accessCode: MenuAccessPolicy.sparepartStsjAccessCode,
          ),
          isFalse,
        );
        expect(
          policy.canViewDashboardItem(
            routeName: RoutesConstant.dashboardSparepartsamp,
            accessCode: MenuAccessPolicy.sparepartSampAccessCode,
          ),
          isFalse,
        );
      }
    });

    test('EntryLevelID 41 opens Sales Activity exclusively on STSJ', () {
      final stsjPolicy = MenuAccessPolicy(
        entryLevelId: '41',
        companyCode: 'STSJ',
        headerList: const ['DASHBOARD', 'SALES ACTIVITY'],
        subHeaderList: const ['000', '100', '114', '116'],
      );

      expect(stsjPolicy.canViewSalesActivity, isTrue);
      expect(stsjPolicy.canViewCategory('SALES ACTIVITY'), isTrue);
      expect(stsjPolicy.canViewSalesActivityItem('100'), isTrue);
      expect(stsjPolicy.canViewSalesActivityItem('114'), isTrue);
      expect(stsjPolicy.canViewSalesActivityItem('116'), isTrue);
      expect(stsjPolicy.canViewSalesActivityItem('120'), isFalse);
      expect(
        stsjPolicy.resolveInitialMenu([
          _access('SALES ACTIVITY', '114'),
          _access('DASHBOARD', '000'),
        ]),
        equals('activity'),
      );
      expect(stsjPolicy.resolveActiveMenu('activity'), equals('activity'));

      for (final otherCompany in ['SAMP', 'RSSM', '']) {
        final otherPolicy = MenuAccessPolicy(
          entryLevelId: '41',
          companyCode: otherCompany,
          headerList: const ['DASHBOARD', 'SALES ACTIVITY'],
          subHeaderList: const ['000', '100', '114'],
        );

        expect(
          otherPolicy.canViewSalesActivity,
          isFalse,
          reason: 'Expected Sales Activity blocked for EntryLevelID 41 on $otherCompany',
        );
        expect(otherPolicy.canViewCategory('SALES ACTIVITY'), isFalse);
        expect(otherPolicy.canViewSalesActivityItem('100'), isFalse);
        expect(
          otherPolicy.resolveInitialMenu([
            _access('SALES ACTIVITY', '114'),
            _access('DASHBOARD', '000'),
          ]),
          equals('dashboard'),
        );
        expect(otherPolicy.resolveActiveMenu('activity'), equals('dashboard'));
      }
    });

    test('Standard EntryLevelID skips Sales Activity on initial menu resolution', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '13',
        companyCode: 'STSJ',
        headerList: const ['SALES ACTIVITY', 'INFORMATION'],
        subHeaderList: const ['114', '304'],
      );

      expect(
        policy.resolveInitialMenu([
          _access('SALES ACTIVITY', '114'),
          _access('INFORMATION', '304'),
        ]),
        equals('report'),
      );
    });
  });

  group('MenuAccessPolicy - FPM dashboards', () {
    List<String> visibleFpm({
      required List<String> subHeaderList,
      String companyCode = 'SAMP',
    }) {
      final policy = MenuAccessPolicy(
        entryLevelId: '15',
        companyCode: companyCode,
        headerList: const ['DASHBOARD'],
        subHeaderList: subHeaderList,
      );

      return fpmDashboards
          .where(
            (d) => policy.canViewDashboardItem(
              routeName: d.routeName,
              accessCode: MenuAccessPolicy.sampFpmAccessCode,
            ),
          )
          .map((d) => d.label)
          .toList();
    }

    test('All eight are standalone menus with full privileges', () {
      expect(visibleFpm(subHeaderList: const ['050', '051', '052']), [
        'FPM Dashboard',
        'FPM Member Report',
        'Reminder Service',
        'Survey Kepuasan',
        'Redeemed Voucher',
        'Daily Bengkel',
        'Daily Mekanik',
        'Monthly Bengkel',
      ]);
    });

    test('Excel reports stay hidden without their own privilege', () {
      const liveMenus = [
        'FPM Dashboard',
        'FPM Member Report',
        'Reminder Service',
        'Survey Kepuasan',
        'Redeemed Voucher',
      ];

      expect(visibleFpm(subHeaderList: const []), liveMenus);
      expect(visibleFpm(subHeaderList: const ['051']), [
        ...liveMenus,
        'Daily Mekanik',
      ]);
    });

    test('No FPM dashboard while another PT is active', () {
      expect(
        visibleFpm(
          subHeaderList: const ['050', '051', '052'],
          companyCode: 'RSSM',
        ),
        isEmpty,
      );
    });

    test('Daily and monthly reports export Excel, the rest display data', () {
      expect(fpmDashboards.map((d) => d.isExport), [
        false,
        false,
        false,
        false,
        false,
        true,
        true,
        true,
      ]);
    });
  });

  group('MenuAccessPolicy - direct URL access', () {
    MenuAccessPolicy sampPolicy(List<String> subHeaderList) => MenuAccessPolicy(
          entryLevelId: '15',
          companyCode: 'SAMP',
          headerList: const ['DASHBOARD'],
          subHeaderList: subHeaderList,
        );

    test('Excel report routes need their own privilege', () {
      final policy = sampPolicy(const ['051']);

      expect(policy.canOpenRoute(RoutesConstant.fpm1stDashboard), isTrue);
      expect(policy.canOpenRoute(RoutesConstant.fpm3rdDashboard), isTrue);
      expect(policy.canOpenRoute(RoutesConstant.fpm2ndDashboard), isFalse);
      expect(policy.canOpenRoute(RoutesConstant.dashboardSparepartstsj), isFalse);
      expect(policy.canOpenRoute(RoutesConstant.dashboardSparepartsamp), isFalse);
    });

    MenuAccessPolicy stsjPolicy(String level, List<String> subHeaderList) =>
        MenuAccessPolicy(
          entryLevelId: level,
          companyCode: 'STSJ',
          headerList: const [],
          subHeaderList: subHeaderList,
        );

    test('Every privileged route needs one of its own codes', () {
      for (final entry in MenuAccessPolicy.privilegedRoutes.entries) {
        expect(
          stsjPolicy('53', const []).canOpenRoute(entry.key),
          isFalse,
          reason: entry.key,
        );
        for (final code in entry.value.accessCodes) {
          expect(
            stsjPolicy('53', [code]).canOpenRoute(entry.key),
            isTrue,
            reason: '${entry.key} with $code',
          );
        }
      }
    });

    test('Sales Activity routes stay closed to other levels', () {
      for (final entry in MenuAccessPolicy.privilegedRoutes.entries) {
        if (entry.value.category != 'SALES ACTIVITY') continue;
        expect(
          stsjPolicy('13', entry.value.accessCodes).canOpenRoute(entry.key),
          isFalse,
          reason: entry.key,
        );
      }
    });

    test('Otorisasi SPK also opens with the Otorisasi privilege', () {
      expect(
        sampPolicy(const ['200']).canOpenRoute(RoutesConstant.authorizationSPK),
        isTrue,
      );
    });

    test('Booking-only level cannot open privileged routes', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '50',
        companyCode: 'SAMP',
        headerList: const ['TOOLS'],
        subHeaderList: const ['000', '003', '100', '200', '300', '400'],
      );

      for (final route in MenuAccessPolicy.privilegedRoutes.keys) {
        expect(policy.canOpenRoute(route), isFalse, reason: route);
      }
    });

    test('Unlisted routes are left alone', () {
      expect(sampPolicy(const []).canOpenRoute(RoutesConstant.menu), isTrue);
    });
  });

  group('MenuAccessPolicy - Authorization, Information, Tools per PT', () {
    MenuAccessPolicy policyOn(String companyCode) => MenuAccessPolicy(
          entryLevelId: '15',
          companyCode: companyCode,
          headerList: const ['AUTHORIZATION'],
          subHeaderList: const ['200', '203'],
        );

    test('Approval Dashboard opens on STSJ only', () {
      expect(policyOn('STSJ').canViewAuthorizationItem('203'), isTrue);
      expect(
        policyOn('STSJ').canOpenRoute(RoutesConstant.approvaldashboard),
        isTrue,
      );

      for (final company in ['SAMP', 'RSSM', '']) {
        expect(policyOn(company).canViewAuthorizationItem('203'), isFalse);
        expect(
          policyOn(company).canOpenRoute(RoutesConstant.approvaldashboard),
          isFalse,
          reason: company,
        );
        expect(policyOn(company).canViewAuthorizationItem('200'), isTrue);
      }
    });
  });

  group('MenuAccessPolicy - locked categories', () {
    test('Only categories with a viewable menu are unlocked', () {
      final headers = MenuAccessPolicy.allowedCategories([
        _access('DASHBOARD', '000'),
        _access('INFORMATION', '300', allowView: 0),
        _access('TOOLS', '400', allowView: 0),
        _access('TOOLS', '401'),
      ]);

      expect(headers, ['DASHBOARD', 'TOOLS']);

      final policy = MenuAccessPolicy(
        entryLevelId: '15',
        companyCode: 'STSJ',
        headerList: headers,
        subHeaderList: const ['000', '401'],
      );
      expect(policy.canViewCategory('INFORMATION'), isFalse);
      expect(policy.canViewCategory('TOOLS'), isTrue);
    });
  });

  group('MenuAccessPolicy - Ganti Koordinat', () {
    MenuAccessPolicy policyFor(String companyCode, {String level = '00'}) =>
        MenuAccessPolicy(
          entryLevelId: level,
          companyCode: companyCode,
          headerList: const [],
          subHeaderList: const [],
        );

    bool isListed(MenuAccessPolicy policy) => policy.canViewItem(
          categoryKey: 'TOOLS',
          routeName: RoutesConstant.gantiKoordinat,
          accessCode: MenuAccessPolicy.gantiKoordinatAccessCode,
        );

    test('Is a Tools menu for any user working in STSJ', () {
      for (final level in ['00', '36', '41', '53']) {
        final policy = policyFor('STSJ', level: level);
        expect(isListed(policy), isTrue);
        expect(policy.canViewCategory('TOOLS'), isTrue);
        expect(policy.canOpenRoute(RoutesConstant.gantiKoordinat), isTrue);
      }
      // It unlocks Tools without granting the other Tools menus.
      expect(policyFor('STSJ').canOpenRoute(RoutesConstant.service), isFalse);
    });

    test('Stays closed on other companies and for booking-only users', () {
      for (final policy in [
        policyFor('SAMP'),
        policyFor('RSSM'),
        policyFor(''),
        policyFor('STSJ', level: '50'),
      ]) {
        expect(isListed(policy), isFalse);
        expect(policy.canViewCategory('TOOLS'), isFalse);
        expect(policy.canOpenRoute(RoutesConstant.gantiKoordinat), isFalse);
      }
    });
  });
}
