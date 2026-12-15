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

  /// FPM dashboards that need their own privilege on top of SAMP access.
  /// The other FPM menus only need SAMP access.
  static final Map<String, String> fpmDashboardPrivileges = {
    RoutesConstant.fpm2ndDashboard: '050', // Daily Bengkel
    RoutesConstant.fpm3rdDashboard: '051', // Daily Mekanik
    RoutesConstant.fpm4thDashboard: '052', // Monthly Bengkel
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
  final List<String> companyAuthorization;

  MenuAccessPolicy({
    required String entryLevelId,
    String loginEntryLevelId = '',
    required String companyCode,
    required this.headerList,
    required this.subHeaderList,
    required this.companyAuthorization,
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
      companyAuthorization: state.getCompanyAuthorization,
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

  // ── Computed flags ─────────────────────────────────────────────────────────

  bool get isBookingOnly => isBookingOnlyLevel(entryLevelId);

  bool get canViewSalesActivity => isSalesActivityAllowedLevel(
        entryLevelId,
        companyCode: companyCode,
      );

  bool get isSparepartDashboardLevel =>
      isSparepartDashboardAllowedLevel(entryLevelId) ||
      isSparepartDashboardAllowedLevel(loginEntryLevelId);

  bool get hasSampAccess =>
      companyCode == 'SAMP' ||
      companyAuthorization.any((c) => c.trim().toUpperCase() == 'SAMP');

  bool get canViewDashboardSparepartStsj =>
      isSparepartDashboardLevel && companyCode == 'STSJ';

  bool get canViewDashboardSparepartSamp =>
      companyCode == 'SAMP' &&
      (isSparepartDashboardLevel ||
          (!canViewSalesActivity && subHeaderList.contains('121')));

  bool get hasDashboardExtraItems =>
      isBookingOnly ||
      hasSampAccess ||
      canViewDashboardSparepartStsj ||
      canViewDashboardSparepartSamp;

  // ── Category visibility ────────────────────────────────────────────────────

  /// Whether a category row should be rendered at all in the sidebar
  /// (accessible or locked).
  bool shouldShowCategoryInSidebar(String categoryKey) {
    if (isBookingOnly) return categoryKey == 'DASHBOARD';
    if (categoryKey == 'SALES ACTIVITY') return canViewSalesActivity;
    return true;
  }

  /// Whether a category is unlocked/accessible for the current user.
  bool canViewCategory(String categoryKey) {
    if (isBookingOnly) return categoryKey == 'DASHBOARD';
    if (categoryKey == 'SALES ACTIVITY') {
      return canViewSalesActivity && headerList.contains('SALES ACTIVITY');
    }
    if (categoryKey == 'DASHBOARD') {
      return headerList.contains('DASHBOARD') || hasDashboardExtraItems;
    }
    return headerList.contains(categoryKey);
  }

  // ── Item visibility ────────────────────────────────────────────────────────

  bool canViewDashboardItem({
    required String routeName,
    required String accessCode,
  }) {
    if (isBookingOnly) return routeName == RoutesConstant.bookingService;
    if (routeName == RoutesConstant.bookingService) return hasSampAccess;
    if (accessCode == sampFpmAccessCode) {
      final privilege = fpmDashboardPrivileges[routeName];
      return hasSampAccess &&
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

  bool canViewSalesActivityItem(String accessCode) {
    return canViewSalesActivity && subHeaderList.contains(accessCode);
  }

  bool canViewAuthorizationItem(String accessCode) {
    if (isBookingOnly) return false;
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

    return hasDashboardExtraItems ? 'dashboard' : '';
  }

  /// Normalizes the active menu value so restricted categories never display.
  String resolveActiveMenu(String activeMenu) {
    if (isBookingOnly) return 'dashboard';
    if (activeMenu.isEmpty) return 'dashboard';
    if (activeMenu == 'activity' && !canViewSalesActivity) return 'dashboard';
    return activeMenu;
  }
}
