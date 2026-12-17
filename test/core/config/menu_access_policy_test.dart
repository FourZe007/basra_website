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
    test('STSJ shows FPM, Booking Service, and Dashboard Sparepart STSJ only', () {
      final policy = MenuAccessPolicy(
        entryLevelId: '36',
        companyCode: 'STSJ',
        headerList: const ['SALES ACTIVITY'],
        subHeaderList: const ['120'],
        companyAuthorization: const ['STSJ', 'SAMP'],
      );

      expect(policy.canViewCategory('DASHBOARD'), isTrue);
      expect(policy.canViewCategory('SALES ACTIVITY'), isFalse);
      expect(policy.shouldShowCategoryInSidebar('SALES ACTIVITY'), isFalse);

      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.fpm1stDashboard,
          accessCode: MenuAccessPolicy.sampFpmAccessCode,
        ),
        isTrue,
      );
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.fpmImportExcel,
          accessCode: MenuAccessPolicy.sampFpmAccessCode,
        ),
        isTrue,
      );
      expect(
        policy.canViewDashboardItem(
          routeName: RoutesConstant.bookingService,
          accessCode: MenuAccessPolicy.sampFpmAccessCode,
        ),
        isTrue,
      );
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
        companyAuthorization: const ['STSJ', 'SAMP'],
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
        companyAuthorization: const ['STSJ', 'SAMP'],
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
        companyAuthorization: const ['STSJ', 'SAMP'],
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
        companyAuthorization: const ['RSSM'],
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
        companyCode: 'STSJ',
        headerList: const ['DASHBOARD', 'INFORMATION', 'TOOLS'],
        subHeaderList: const ['000', '003', '300', '400'],
        companyAuthorization: const ['STSJ', 'SAMP'],
      );

      expect(policy.canViewCategory('DASHBOARD'), isTrue);
      expect(policy.canViewCategory('INFORMATION'), isFalse);
      expect(policy.shouldShowCategoryInSidebar('TOOLS'), isFalse);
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
          companyAuthorization: const ['STSJ'],
        );

        expect(policy.canViewSalesActivity, isTrue);
        expect(policy.canViewCategory('SALES ACTIVITY'), isTrue);
        expect(policy.canViewSalesActivityItem('120'), isTrue);
        expect(policy.canViewSalesActivityItem('121'), isTrue);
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
        companyAuthorization: const ['STSJ', 'SAMP'],
      );

      expect(stsjPolicy.canViewSalesActivity, isTrue);
      expect(stsjPolicy.shouldShowCategoryInSidebar('SALES ACTIVITY'), isTrue);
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
          companyAuthorization: const ['STSJ', 'SAMP', 'RSSM'],
        );

        expect(
          otherPolicy.canViewSalesActivity,
          isFalse,
          reason: 'Expected Sales Activity blocked for EntryLevelID 41 on $otherCompany',
        );
        expect(otherPolicy.shouldShowCategoryInSidebar('SALES ACTIVITY'), isFalse);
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
        companyAuthorization: const ['STSJ'],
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
      List<String> companyAuthorization = const ['SAMP'],
    }) {
      final policy = MenuAccessPolicy(
        entryLevelId: '15',
        companyCode: companyAuthorization.first,
        headerList: const ['DASHBOARD'],
        subHeaderList: subHeaderList,
        companyAuthorization: companyAuthorization,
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

    test('No FPM dashboard without SAMP access', () {
      expect(
        visibleFpm(
          subHeaderList: const ['050', '051', '052'],
          companyAuthorization: const ['RSSM'],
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
}
