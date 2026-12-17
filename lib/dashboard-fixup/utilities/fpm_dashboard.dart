import 'package:flutter/material.dart';
import 'package:stsj/router/router_const.dart';

/// One FPM dashboard, shown as its own menu in the grid and the sidebar.
///
/// A dashboard with a [reportName] downloads an Excel file from the report
/// server (`:2449/Report/ExportXls`). One without displays live data from the
/// API (`:2448/DBapi/DBFUMoto/...`).
class FpmDashboard {
  const FpmDashboard({
    required this.routeName,
    required this.label,
    required this.imagePath,
    required this.icon,
    this.reportName,
  });

  /// Unique menu key. Live dashboards also navigate to this route.
  final String routeName;
  final String label;

  /// Menu grid image.
  final String imagePath;

  /// Sidebar icon.
  final IconData icon;

  /// `ReportName` sent to the Excel export, or null for a live dashboard.
  /// Exports ask for filters in a dialog first; live dashboards just open.
  final String? reportName;

  bool get isExport => reportName != null;
}

/// Every FPM dashboard, in menu order.
final List<FpmDashboard> fpmDashboards = [
  ...fpmLeadingDashboards,
  ...fpmTrailingDashboards,
];

/// Listed before the Booking Service and Import Excel menus.
final List<FpmDashboard> fpmLeadingDashboards = [
  FpmDashboard(
    routeName: RoutesConstant.fpm1stDashboard,
    label: 'FPM Dashboard',
    imagePath: 'assets/images/dashboard-2.png',
    icon: Icons.analytics_outlined,
  ),
  FpmDashboard(
    routeName: RoutesConstant.fpm5thDashboard,
    label: 'FPM Member Report',
    imagePath: 'assets/images/salesman.png',
    icon: Icons.card_membership_outlined,
  ),
];

/// Listed after the Booking Service and Import Excel menus.
final List<FpmDashboard> fpmTrailingDashboards = [
  FpmDashboard(
    routeName: RoutesConstant.fpmReminderService,
    label: 'Reminder Service',
    imagePath: 'assets/images/weekly.png',
    icon: Icons.notifications_active_outlined,
  ),
  FpmDashboard(
    routeName: RoutesConstant.fpmSurveyKepuasan,
    label: 'Survey Kepuasan',
    imagePath: 'assets/images/accept.png',
    icon: Icons.sentiment_satisfied_alt_outlined,
  ),
  FpmDashboard(
    routeName: RoutesConstant.fpmRedeemedVoucher,
    label: 'Redeemed Voucher',
    imagePath: 'assets/images/coin.png',
    icon: Icons.confirmation_number_outlined,
  ),
  FpmDashboard(
    routeName: RoutesConstant.fpm2ndDashboard,
    label: 'Daily Bengkel',
    imagePath: 'assets/images/fpm_daily.png',
    icon: Icons.file_download_outlined,
    reportName: 'DASHBOARD FIXUPMOTO DAILY',
  ),
  FpmDashboard(
    routeName: RoutesConstant.fpm3rdDashboard,
    label: 'Daily Mekanik',
    imagePath: 'assets/images/progress-report.png',
    icon: Icons.file_download_outlined,
    reportName: 'DASHBOARD FIXUPMOTO DAILY MEKANIK',
  ),
  FpmDashboard(
    routeName: RoutesConstant.fpm4thDashboard,
    label: 'Monthly Bengkel',
    imagePath: 'assets/images/fpm_monthly.png',
    icon: Icons.file_download_outlined,
    reportName: 'DASHBOARD FIXUPMOTO MONTHLY',
  ),
];
