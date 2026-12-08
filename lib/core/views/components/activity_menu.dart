import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/activity_point/pages/filter_page.dart';
import 'package:stsj/activity_point/pages/point_vs_target.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/service_dialog_filter.dart';
import 'package:stsj/core/config/menu_access_policy.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/dashboard_pemetaan/pages/filter_dashboard.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/router/router_const.dart';

class _ActivityMenuEntry {
  final String accessCode;
  final String imagePath;
  final String label;
  final String route;

  const _ActivityMenuEntry({
    required this.accessCode,
    required this.imagePath,
    required this.label,
    required this.route,
  });
}

final List<_ActivityMenuEntry> _activityEntries = [
  _ActivityMenuEntry(
    accessCode: '100',
    imagePath: 'assets/images/maps.png',
    label: 'Peta',
    route: RoutesConstant.map,
  ),
  _ActivityMenuEntry(
    accessCode: '101',
    imagePath: 'assets/images/destination.png',
    label: 'Aktivitas Sales',
    route: RoutesConstant.salesActivities,
  ),
  _ActivityMenuEntry(
    accessCode: '110',
    imagePath: 'assets/images/activity.png',
    label: 'Aktivitas Manager',
    route: RoutesConstant.managerActivities,
  ),
  _ActivityMenuEntry(
    accessCode: '110',
    imagePath: 'assets/images/destination.png',
    label: 'Dashboard Pemetaan',
    route: RoutesConstant.filterPemetaan,
  ),
  _ActivityMenuEntry(
    accessCode: '111',
    imagePath: 'assets/images/weekly.png',
    label: 'Aktivitas Mingguan',
    route: RoutesConstant.weeklyActivitiesReport,
  ),
  _ActivityMenuEntry(
    accessCode: '113',
    imagePath: 'assets/images/subdealer.png',
    label: 'Aktivitas SubDealer',
    route: RoutesConstant.historyAktivitasSubDealer,
  ),
  _ActivityMenuEntry(
    accessCode: '112',
    imagePath: 'assets/images/coin.png',
    label: 'Points',
    route: RoutesConstant.filterPoint,
  ),
  _ActivityMenuEntry(
    accessCode: '110',
    imagePath: 'assets/images/goal.png',
    label: 'Import Target',
    route: RoutesConstant.importTargetActivities,
  ),
  _ActivityMenuEntry(
    accessCode: '110',
    imagePath: 'assets/images/progress-report.png',
    label: 'Target VS Result',
    route: RoutesConstant.targetResult,
  ),
  _ActivityMenuEntry(
    accessCode: '114',
    imagePath: 'assets/images/dashboard.png',
    label: 'Dashboard Sales',
    route: RoutesConstant.dashboardsales,
  ),
  _ActivityMenuEntry(
    accessCode: '115',
    imagePath: 'assets/images/operation-dealer.png',
    label: 'Operational Dealer',
    route: RoutesConstant.operationaldealer,
  ),
  _ActivityMenuEntry(
    accessCode: '116',
    imagePath: 'assets/images/dashboard-3.png',
    label: 'Dashboard Google Review',
    route: RoutesConstant.dashboardgooglereview,
  ),
  _ActivityMenuEntry(
    accessCode: '117',
    imagePath: 'assets/images/operational-sales-spv.png',
    label: 'Operational Sales Supervisor',
    route: RoutesConstant.operationalsalessupervisor,
  ),
  _ActivityMenuEntry(
    accessCode: '118',
    imagePath: 'assets/images/manpower-condition.png',
    label: 'Manpower Condition',
    route: RoutesConstant.manpowercondition,
  ),
  _ActivityMenuEntry(
    accessCode: '119',
    imagePath: 'assets/images/network-report.png',
    label: 'Network Report',
    route: RoutesConstant.networkreport,
  ),
  _ActivityMenuEntry(
    accessCode: '120',
    imagePath: 'assets/images/dashboard-2.png',
    label: 'Dashboard Sparepart STSJ',
    route: RoutesConstant.dashboardSparepartstsj,
  ),
  _ActivityMenuEntry(
    accessCode: '121',
    imagePath: 'assets/images/dashboard-2.png',
    label: 'Dashboard Sparepart SAMP',
    route: RoutesConstant.dashboardSparepartsamp,
  ),
];

class ActivityMenuComponent extends HookWidget {
  const ActivityMenuComponent({super.key});

  @override
  Widget build(BuildContext context) {
    useEffect(() => null);
    final state = Provider.of<MenuState>(context);
    final loginpt = Provider.of<PtModel>(context);
    final prefsFuture = useMemoized(() async {
      final prefs = await SharedPreferences.getInstance();
      return (
        level: prefs.getString('EntryLevelID') ?? '',
        company: prefs.getString('CompanyName') ?? '',
      );
    });
    final prefsSnapshot = useFuture(prefsFuture);
    final fallbackCompany = loginpt.getPT.isNotEmpty
        ? loginpt.getPT
        : (prefsSnapshot.data?.company ?? '');
    final policy = MenuAccessPolicy.fromState(
      state,
      fallbackLevel: prefsSnapshot.data?.level ?? '',
      fallbackCompany: fallbackCompany,
    );

    if (!policy.canViewSalesActivity) {
      return const SizedBox.shrink();
    }

    final visibleEntries = _activityEntries
        .where((entry) => policy.canViewSalesActivityItem(entry.accessCode))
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
                      entry.imagePath,
                      entry.label,
                      entry.route,
                      state,
                      itemWidth: itemWidth,
                      iconSize: iconSize,
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    String imagePath,
    String tooltip,
    String route,
    MenuState state, {
    required double itemWidth,
    required double iconSize,
  }) {
    return SizedBox(
      width: itemWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildMenuIcon(context, imagePath, tooltip, route, state, iconSize: iconSize),
          const SizedBox(height: 10),
          Text(
            tooltip,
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
    BuildContext context,
    String imagePath,
    String tooltip,
    String route,
    MenuState state, {
    required double iconSize,
  }) {
    final isHovered = ValueNotifier<bool>(false);

    Future<void> handleTap() async {
      if (tooltip == 'Dashboard Service') {
        showDialog(
          context: context,
          builder: (BuildContext context) => ServiceDialogFilter(),
        );
      } else if (tooltip == 'Aktivitas Manager') {
        await state.fetchProvinces().then((_) {
          if (context.mounted) context.goNamed(route);
        });
      } else if (tooltip == 'Dashboard Pemetaan') {
        await state.fetchProvinces().then((_) {
          if (context.mounted) {
            showDialog(
              context: context,
              builder: (BuildContext context) => FilterDashboard(),
            );
          }
        });
      } else if (tooltip == 'Points') {
        showDialog(
          context: context,
          builder: (BuildContext context) => FilterPage(),
        );
      } else if (tooltip == 'Target VS Result') {
        showDialog(
          context: context,
          builder: (BuildContext context) => PointVsTarget(),
        );
      } else {
        context.goNamed(route);
      }
    }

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
                onTap: handleTap,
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
