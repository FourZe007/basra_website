import 'package:stsj/core/models/AuthModel/user_access.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/router/router_const.dart';

/// Centralized menu visibility and navigation access rules.
///
/// Replaces scattered EntryLevelID / company / subHeader nested-if checks
/// across sidebar, menu panels, login/home handlers, and app bar.
class MenuAccessPolicy {
  // ── Role / EntryLevelID constants ──────────────────────────────────────────
  static const String bookingOnlyLevel = '50';
  static const Set<String> salesActivityLevels = {'53', '00'};
  static const Set<String> stsjSalesActivityLevels = {'41'};
  static const String sparepartDashboardLevel = '36';

  // ── Special synthetic access codes (not backed by subHeaderList) ───────────
  static const String sampFpmAccessCode = 'SAMP_FPM';
  static const String sparepartStsjAccessCode = 'SPAREPART_STSJ';
  static const String sparepartSampAccessCode = 'SPAREPART_SAMP';
  static const String gantiKoordinatAccessCode = 'GANTI_KOORDINAT';

  /// FPM dashboards that need their own privilege on top of SAMP access.
  /// The other FPM menus only need SAMP access.
  static final Map<String, String> fpmDashboardPrivileges = {
    RoutesConstant.fpm2ndDashboard: '050', // Daily Bengkel
    RoutesConstant.fpm3rdDashboard: '051', // Daily Mekanik
    RoutesConstant.fpm4thDashboard: '052', // Monthly Bengkel
  };

  /// Routes that belong to one PT and open only while that PT is active,
  /// whatever other PTs the user is authorized for.
  static final Map<String, String> companyScopedRoutes = {
    RoutesConstant.fpm1stDashboard: 'SAMP',
    RoutesConstant.fpm2ndDashboard: 'SAMP',
    RoutesConstant.fpm3rdDashboard: 'SAMP',
    RoutesConstant.fpm4thDashboard: 'SAMP',
    RoutesConstant.fpm5thDashboard: 'SAMP',
    RoutesConstant.fpmReminderService: 'SAMP',
    RoutesConstant.fpmSurveyKepuasan: 'SAMP',
    RoutesConstant.fpmRedeemedVoucher: 'SAMP',
    RoutesConstant.fpmImportExcel: 'SAMP',
    RoutesConstant.bookingService: 'SAMP',
    RoutesConstant.dashboardSparepartstsj: 'STSJ',
    RoutesConstant.gantiKoordinat: 'STSJ',
    RoutesConstant.dashboardSparepartsamp: 'SAMP',
  };

  /// Pages that need a menu privilege even when opened by URL. Any one of
  /// [accessCodes] is enough. Sub-routes inherit their parent's check.
  static final Map<String, ({String category, List<String> accessCodes})>
      privilegedRoutes = {
    RoutesConstant.salesDashboard: (category: 'DASHBOARD', accessCodes: ['000']),
    RoutesConstant.dashboardService: (category: 'DASHBOARD', accessCodes: ['002']),
    RoutesConstant.delivery: (category: 'DASHBOARD', accessCodes: ['003']),
    // Opened from the Delivery page, so it shares that privilege.
    RoutesConstant.mapDelivery: (category: 'DASHBOARD', accessCodes: ['003']),
    RoutesConstant.deliveryApproval: (category: 'DASHBOARD', accessCodes: ['006']),
    RoutesConstant.deliveryMonthly: (category: 'DASHBOARD', accessCodes: ['007']),
    RoutesConstant.picking: (category: 'DASHBOARD', accessCodes: ['004']),
    RoutesConstant.packing: (category: 'DASHBOARD', accessCodes: ['005']),
    RoutesConstant.map: (category: 'SALES ACTIVITY', accessCodes: ['100']),
    RoutesConstant.salesActivities: (category: 'SALES ACTIVITY', accessCodes: ['101']),
    RoutesConstant.managerActivities: (category: 'SALES ACTIVITY', accessCodes: ['110']),
    RoutesConstant.filterPemetaan: (category: 'SALES ACTIVITY', accessCodes: ['110']),
    RoutesConstant.importTargetActivities: (category: 'SALES ACTIVITY', accessCodes: ['110']),
    RoutesConstant.targetResult: (category: 'SALES ACTIVITY', accessCodes: ['110']),
    RoutesConstant.weeklyActivitiesReport: (category: 'SALES ACTIVITY', accessCodes: ['111']),
    RoutesConstant.filterPoint: (category: 'SALES ACTIVITY', accessCodes: ['112']),
    RoutesConstant.historyAktivitasSubDealer: (category: 'SALES ACTIVITY', accessCodes: ['113']),
    RoutesConstant.dashboardsales: (category: 'SALES ACTIVITY', accessCodes: ['114']),
    RoutesConstant.operationaldealer: (category: 'SALES ACTIVITY', accessCodes: ['115']),
    RoutesConstant.dashboardgooglereview: (category: 'SALES ACTIVITY', accessCodes: ['116']),
    RoutesConstant.operationalsalessupervisor: (category: 'SALES ACTIVITY', accessCodes: ['117']),
    RoutesConstant.manpowercondition: (category: 'SALES ACTIVITY', accessCodes: ['118']),
    RoutesConstant.networkreport: (category: 'SALES ACTIVITY', accessCodes: ['119']),
    RoutesConstant.otorisasi: (category: 'AUTHORIZATION', accessCodes: ['200']),
    RoutesConstant.otorisasiMutasi: (category: 'AUTHORIZATION', accessCodes: ['201']),
    RoutesConstant.authorizationSPK: (category: 'AUTHORIZATION', accessCodes: ['202']),
    RoutesConstant.approvaldashboard: (category: 'AUTHORIZATION', accessCodes: ['203']),
    RoutesConstant.report: (category: 'INFORMATION', accessCodes: ['300']),
    RoutesConstant.absentHistory: (category: 'INFORMATION', accessCodes: ['304']),
    RoutesConstant.browseSalesman: (category: 'INFORMATION', accessCodes: ['305']),
    // No menu of their own: any Information privilege opens them.
    RoutesConstant.bikesHistory: (category: 'INFORMATION', accessCodes: ['300', '304', '305']),
    RoutesConstant.serviceHistory: (category: 'INFORMATION', accessCodes: ['300', '304', '305']),
    RoutesConstant.mdsSparepartStock: (category: 'INFORMATION', accessCodes: ['300', '304', '305']),
    RoutesConstant.service: (category: 'TOOLS', accessCodes: ['400']),
    RoutesConstant.branchFreeStock: (category: 'TOOLS', accessCodes: ['401']),
    RoutesConstant.importAlokasiBM: (category: 'TOOLS', accessCodes: ['402']),
    RoutesConstant.koreksiAlokasiBM: (category: 'TOOLS', accessCodes: ['403']),
    RoutesConstant.importCetakQR: (category: 'TOOLS', accessCodes: ['406']),
  };

  /// Menu codes that belong to one PT.
  static const Map<String, String> _companyScopedCodes = {
    '120': 'STSJ', // Dashboard Sparepart STSJ
    '121': 'SAMP', // Dashboard Sparepart SAMP
    '203': 'STSJ', // Approval Dashboard, which only loads STSJ data
  };

  static const Map<String, String> _categoryToMenuValue = {
    'DASHBOARD': 'dashboard',
    'SALES ACTIVITY': 'activity',
    'AUTHORIZATION': 'authorization',
    'INFORMATION': 'report',
    'TOOLS': 'tools',
    'POWER BI': 'powerbi',
  };

  final String entryLevelId;
  final String loginEntryLevelId;
  final String companyCode;
  final List<String> headerList;
  final List<String> subHeaderList;

  MenuAccessPolicy({
    required String entryLevelId,
    String loginEntryLevelId = '',
    required String companyCode,
    required this.headerList,
    required this.subHeaderList,
  })  : entryLevelId = entryLevelId.trim(),
        loginEntryLevelId = loginEntryLevelId.trim(),
        companyCode = companyCode.trim().toUpperCase();

  factory MenuAccessPolicy.fromState(
    MenuState state, {
    String fallbackLevel = '',
    String fallbackLoginLevel = '',
    String fallbackCompany = '',
  }) {
    final resolvedLevel = state.getEntryLevelId.isNotEmpty
        ? state.getEntryLevelId
        : fallbackLevel;
    final hasSparepartCompanyLevel = state.getUserCompanyAccList
        .any((d) => isSparepartDashboardAllowedLevel(d.accessId));
    final resolvedLoginLevel = state.getLoginEntryLevelId.isNotEmpty
        ? state.getLoginEntryLevelId
        : (fallbackLoginLevel.isNotEmpty
            ? fallbackLoginLevel
            : (hasSparepartCompanyLevel ? sparepartDashboardLevel : ''));
    final resolvedCompany = state.getCompanyName.isNotEmpty
        ? state.getCompanyName
        : fallbackCompany;

    return MenuAccessPolicy(
      entryLevelId: resolvedLevel,
      loginEntryLevelId: resolvedLoginLevel,
      companyCode: resolvedCompany,
      headerList: state.getHeaderList,
      subHeaderList: state.getSubHeaderList,
    );
  }

  // ── Static role helpers ────────────────────────────────────────────────────

  static bool isBookingOnlyLevel(String level) =>
      level.trim() == bookingOnlyLevel;

  static bool isSalesActivityAllowedLevel(
    String level, {
    String companyCode = '',
  }) {
    final normalizedLevel = level.trim();
    if (salesActivityLevels.contains(normalizedLevel)) return true;
    return companyCode.trim().toUpperCase() == 'STSJ' &&
        stsjSalesActivityLevels.contains(normalizedLevel);
  }

  static bool isSparepartDashboardAllowedLevel(String level) =>
      level.trim() == sparepartDashboardLevel;

  /// The categories to unlock: those with at least one viewable menu.
  static List<String> allowedCategories(List<ModelUserAccess> access) => access
      .where((e) => e.isAllowView == 1)
      .map((e) => e.category)
      .toSet()
      .toList();

  // ── Computed flags ─────────────────────────────────────────────────────────

  bool get isBookingOnly => isBookingOnlyLevel(entryLevelId);

  /// A Tools menu for anyone working in STSJ. It needs no menu privilege.
  bool get canViewGantiKoordinat => !isBookingOnly && companyCode == 'STSJ';

  bool get canViewSalesActivity => isSalesActivityAllowedLevel(
        entryLevelId,
        companyCode: companyCode,
      );

  bool get isSparepartDashboardLevel =>
      isSparepartDashboardAllowedLevel(entryLevelId) ||
      isSparepartDashboardAllowedLevel(loginEntryLevelId);

  bool get isSampActive => companyCode == 'SAMP';

  bool isRouteOfActiveCompany(String routeName) {
    final owner = companyScopedRoutes[routeName];
    return owner == null || owner == companyCode;
  }

  bool get canViewDashboardSparepartStsj =>
      isSparepartDashboardLevel && companyCode == 'STSJ';

  bool get canViewDashboardSparepartSamp =>
      companyCode == 'SAMP' &&
      (isSparepartDashboardLevel ||
          (!canViewSalesActivity && subHeaderList.contains('121')));

  bool get hasDashboardExtraItems =>
      isSampActive ||
      canViewDashboardSparepartStsj ||
      canViewDashboardSparepartSamp;

  // ── Category visibility ────────────────────────────────────────────────────

  /// Whether a category is unlocked/accessible for the current user. The
  /// sidebar lists every category and shows a lock on the ones that are not.
  bool canViewCategory(String categoryKey) {
    if (isBookingOnly) return categoryKey == 'DASHBOARD';
    if (categoryKey == 'SALES ACTIVITY') {
      return canViewSalesActivity && headerList.contains('SALES ACTIVITY');
    }
    if (categoryKey == 'DASHBOARD') {
      return headerList.contains('DASHBOARD') || hasDashboardExtraItems;
    }
    if (categoryKey == 'TOOLS' && canViewGantiKoordinat) return true;
    return headerList.contains(categoryKey);
  }

  // ── Item visibility ────────────────────────────────────────────────────────

  bool canViewDashboardItem({
    required String routeName,
    required String accessCode,
  }) {
    if (!isRouteOfActiveCompany(routeName)) return false;
    if (isBookingOnly) return routeName == RoutesConstant.bookingService;
    if (routeName == RoutesConstant.bookingService) return true;
    if (accessCode == sampFpmAccessCode) {
      final privilege = fpmDashboardPrivileges[routeName];
      return isSampActive &&
          (privilege == null || subHeaderList.contains(privilege));
    }
    if (accessCode == sparepartStsjAccessCode) {
      return canViewDashboardSparepartStsj;
    }
    if (accessCode == sparepartSampAccessCode) {
      return canViewDashboardSparepartSamp;
    }
    return subHeaderList.contains(accessCode);
  }

  bool _isCodeOfActiveCompany(String accessCode) {
    final owner = _companyScopedCodes[accessCode];
    return owner == null || owner == companyCode;
  }

  bool canViewSalesActivityItem(String accessCode) {
    return canViewSalesActivity &&
        _isCodeOfActiveCompany(accessCode) &&
        subHeaderList.contains(accessCode);
  }

  /// Whether a route may be opened, including by typing its URL. Routes in
  /// neither [companyScopedRoutes] nor [privilegedRoutes] are not restricted.
  bool canOpenRoute(String routeName) {
    final privileged = privilegedRoutes[routeName];
    if (privileged != null) {
      return privileged.accessCodes.any(
        (accessCode) => canViewItem(
          categoryKey: privileged.category,
          routeName: routeName,
          accessCode: accessCode,
        ),
      );
    }
    if (!companyScopedRoutes.containsKey(routeName)) return true;
    if (!isRouteOfActiveCompany(routeName)) return false;

    if (routeName == RoutesConstant.gantiKoordinat) {
      return canViewGantiKoordinat;
    }
    if (routeName == RoutesConstant.dashboardSparepartstsj) {
      return canViewDashboardSparepartStsj || canViewSalesActivityItem('120');
    }
    if (routeName == RoutesConstant.dashboardSparepartsamp) {
      return canViewDashboardSparepartSamp || canViewSalesActivityItem('121');
    }
    return canViewDashboardItem(
      routeName: routeName,
      accessCode: sampFpmAccessCode,
    );
  }

  bool canViewAuthorizationItem(String accessCode) {
    if (isBookingOnly || !_isCodeOfActiveCompany(accessCode)) return false;
    if (accessCode == '202') {
      return subHeaderList.contains('202') || subHeaderList.contains('200');
    }
    return subHeaderList.contains(accessCode);
  }

  bool canViewItem({
    required String categoryKey,
    required String routeName,
    required String accessCode,
  }) {
    switch (categoryKey) {
      case 'DASHBOARD':
        return canViewDashboardItem(
          routeName: routeName,
          accessCode: accessCode,
        );
      case 'SALES ACTIVITY':
        return canViewSalesActivityItem(accessCode);
      case 'AUTHORIZATION':
        return canViewAuthorizationItem(accessCode);
      case 'TOOLS' when accessCode == gantiKoordinatAccessCode:
        return canViewGantiKoordinat;
      default:
        return !isBookingOnly && subHeaderList.contains(accessCode);
    }
  }

  // ── Navigation / active menu resolution ────────────────────────────────────

  /// Resolves the initial category menu value after fetching privileges.
  String resolveInitialMenu(List<ModelUserAccess> access) {
    if (isBookingOnly) return 'dashboard';

    for (final userAccess in access) {
      if (userAccess.isAllowView != 1) continue;
      if (userAccess.category == 'SALES ACTIVITY' && !canViewSalesActivity) {
        continue;
      }
      final menuValue = _categoryToMenuValue[userAccess.category];
      if (menuValue != null) return menuValue;
    }

    if (hasDashboardExtraItems) return 'dashboard';
    return canViewGantiKoordinat ? 'tools' : '';
  }

  /// Normalizes the active menu value so restricted categories never display.
  String resolveActiveMenu(String activeMenu) {
    if (isBookingOnly) return 'dashboard';
    if (activeMenu.isEmpty) return 'dashboard';
    if (activeMenu == 'activity' && !canViewSalesActivity) return 'dashboard';
    return activeMenu;
  }
}
