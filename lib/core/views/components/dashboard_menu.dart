import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/service_dialog_filter.dart';
import 'package:stsj/core/config/menu_access_policy.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/dashboard-fixup/pages/fpm_dialog_filter.dart';
import 'package:stsj/dashboard-fixup/utilities/fpm_dashboard.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/router/router_const.dart';

enum _DashboardDialogType { none, serviceFilter, fpmFilter }

class _DashboardMenuEntry {
  final String accessCode;
  final String imagePath;
  final String label;
  final String route;
  final _DashboardDialogType dialogType;
  final FpmDashboard? fpm;

  const _DashboardMenuEntry({
    required this.accessCode,
    required this.imagePath,
    required this.label,
    required this.route,
    this.dialogType = _DashboardDialogType.none,
    this.fpm,
  });
}

_DashboardMenuEntry _fpmEntry(FpmDashboard fpm) => _DashboardMenuEntry(
      accessCode: MenuAccessPolicy.sampFpmAccessCode,
      imagePath: fpm.imagePath,
      label: fpm.label,
      route: fpm.routeName,
      dialogType: fpm.isExport
          ? _DashboardDialogType.fpmFilter
          : _DashboardDialogType.none,
      fpm: fpm,
    );

final List<_DashboardMenuEntry> _dashboardEntries = [
  _DashboardMenuEntry(
    accessCode: '000',
    imagePath: 'assets/images/sales.png',
    label: 'Sales Dashboard',
    route: RoutesConstant.salesDashboard,
  ),
  _DashboardMenuEntry(
    accessCode: '002',
    imagePath: 'assets/images/dashboard.png',
    label: 'Dashboard Service',
    route: RoutesConstant.dashboardService,
    dialogType: _DashboardDialogType.serviceFilter,
  ),
  _DashboardMenuEntry(
    accessCode: '003',
    imagePath: 'assets/images/delivery.png',
    label: 'Delivery',
    route: RoutesConstant.delivery,
  ),
  _DashboardMenuEntry(
    accessCode: '006',
    imagePath: 'assets/images/authorization.png',
    label: 'Delivery Approval',
    route: RoutesConstant.deliveryApproval,
  ),
  _DashboardMenuEntry(
    accessCode: '007',
    imagePath: 'assets/images/delivery_monthly.png',
    label: 'Delivery Monthly',
    route: RoutesConstant.deliveryMonthly,
  ),
  _DashboardMenuEntry(
    accessCode: '004',
    imagePath: 'assets/images/picking.png',
    label: 'Picking',
    route: RoutesConstant.picking,
  ),
  _DashboardMenuEntry(
    accessCode: '005',
    imagePath: 'assets/images/packing.png',
    label: 'Packing',
    route: RoutesConstant.packing,
  ),
  for (final fpm in fpmLeadingDashboards) _fpmEntry(fpm),
  _DashboardMenuEntry(
    accessCode: MenuAccessPolicy.sampFpmAccessCode,
    imagePath: 'assets/images/service.png',
    label: 'Booking Service',
    route: RoutesConstant.bookingService,
  ),
  _DashboardMenuEntry(
    accessCode: MenuAccessPolicy.sampFpmAccessCode,
    imagePath: 'assets/images/upload.png',
    label: 'Import Excel',
    route: RoutesConstant.fpmImportExcel,
  ),
  for (final fpm in fpmTrailingDashboards) _fpmEntry(fpm),
  _DashboardMenuEntry(
    accessCode: MenuAccessPolicy.sparepartStsjAccessCode,
    imagePath: 'assets/images/dashboard-2.png',
    label: 'Dashboard Sparepart STSJ',
    route: RoutesConstant.dashboardSparepartstsj,
  ),
  _DashboardMenuEntry(
    accessCode: MenuAccessPolicy.sparepartSampAccessCode,
    imagePath: 'assets/images/dashboard-2.png',
    label: 'Dashboard Sparepart SAMP',
    route: RoutesConstant.dashboardSparepartsamp,
  ),
];

class DashboardMenuComponent extends HookWidget {
  const DashboardMenuComponent({super.key});

  @override
  Widget build(BuildContext context) {
    useEffect(() => null);
    final state = Provider.of<MenuState>(context);
    final loginpt = Provider.of<PtModel>(context, listen: false);

    // Fallback to SharedPreferences on hard refresh before state is populated
    final prefsFuture = useMemoized(() async {
      final prefs = await SharedPreferences.getInstance();
      return (
        level: prefs.getString('EntryLevelID') ?? '',
        loginLevel: prefs.getString('LoginEntryLevelID') ?? '',
        company: prefs.getString('CompanyName') ?? '',
      );
    });
    final prefsSnapshot = useFuture(prefsFuture);
    final savedLevel = prefsSnapshot.data?.level ?? '';
    final savedLoginLevel = prefsSnapshot.data?.loginLevel ?? '';
    final savedCompany = prefsSnapshot.data?.company ?? '';
    final fallbackCompany =
        loginpt.getPT.isNotEmpty ? loginpt.getPT : savedCompany;

    final policy = MenuAccessPolicy.fromState(
      state,
      fallbackLevel: savedLevel,
      fallbackLoginLevel: savedLoginLevel,
      fallbackCompany: fallbackCompany,
    );

    final visibleEntries = _dashboardEntries
        .where(
          (entry) => policy.canViewDashboardItem(
            routeName: entry.route,
            accessCode: entry.accessCode,
          ),
        )
        .toList();

    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 450;
            final spacing = isNarrow ? 16.0 : 24.0;
            final itemWidth = isNarrow ? 96.0 : 104.0;
            final iconSize = isNarrow ? 80.0 : 88.0;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.start,
              children: visibleEntries
                  .map(
                    (entry) => _buildMenuItem(
                      context,
                      imagePath: entry.imagePath,
                      label: entry.label,
                      route: entry.route,
                      itemWidth: itemWidth,
                      iconSize: iconSize,
                      badge: (entry.fpm?.isExport ?? false)
                          ? _buildExcelBadge()
                          : null,
                      onTapOverride: _resolveDialogHandler(context, entry),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ),
    );
  }

  VoidCallback? _resolveDialogHandler(
    BuildContext context,
    _DashboardMenuEntry entry,
  ) {
    switch (entry.dialogType) {
      case _DashboardDialogType.serviceFilter:
        return () => showDialog(
              context: context,
              builder: (BuildContext context) => ServiceDialogFilter(),
            );
      case _DashboardDialogType.fpmFilter:
        return () => showDialog(
              context: context,
              builder: (BuildContext context) =>
                  FPMDialogFilter(dashboard: entry.fpm!),
            );
      case _DashboardDialogType.none:
        return null;
    }
  }

  /// Marks a tile that downloads an Excel file instead of opening a page.
  Widget _buildExcelBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.accentGreen,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: const Text(
        'XLS',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String imagePath,
    required String label,
    required String route,
    required double itemWidth,
    required double iconSize,
    Widget? badge,
    VoidCallback? onTapOverride,
  }) {
    return SizedBox(
      width: itemWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            children: [
              _buildMenuIcon(
                context,
                imagePath: imagePath,
                route: route,
                iconSize: iconSize,
                onTapOverride: onTapOverride,
              ),
              if (badge != null)
                Positioned(
                  top: 5,
                  right: 5,
                  child: IgnorePointer(child: badge),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuIcon(
    BuildContext context, {
    required String imagePath,
    required String route,
    required double iconSize,
    VoidCallback? onTapOverride,
  }) {
    final isHovered = ValueNotifier<bool>(false);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => isHovered.value = true,
      onExit: (_) => isHovered.value = false,
      child: ValueListenableBuilder<bool>(
        valueListenable: isHovered,
        builder: (context, hovered, child) {
          return AnimatedContainer(
            width: iconSize,
            height: iconSize,
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: hovered ? AppColors.secondaryMaroon : AppColors.darkGrey,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hovered ? AppColors.accentYellow : AppColors.border,
                width: hovered ? 1.5 : 1.0,
              ),
              boxShadow: hovered
                  ? [
                      BoxShadow(
                        color: AppColors.accentYellow.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (onTapOverride != null) {
                    onTapOverride();
                  } else {
                    context.goNamed(route);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Image.asset(imagePath, fit: BoxFit.contain),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
