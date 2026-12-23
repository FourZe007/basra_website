import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/activity_point/pages/filter_page.dart';
import 'package:stsj/activity_point/pages/import_target_dealer.dart';
import 'package:stsj/activity_point/pages/manager_activities_2.dart';
import 'package:stsj/activity_point/pages/point_vs_target.dart';
import 'package:stsj/aktivitas-subdealer/pages/p_subdealer_history.dart';
import 'package:stsj/alokasi-bm/pages/p_koreksi_alokasi_bm.dart';
import 'package:stsj/cetak-qr/page/p_import_cetak_qr.dart';
import 'package:stsj/core/cleanArc/dashboard_service/dashboardmain.dart';
import 'package:stsj/core/cleanArc/dashboard_service/models/dashboard.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/dashboard01.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/dashboard02.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/dashboard03.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/dashboard04.dart';
import 'package:stsj/core/cleanArc/dashboard_service/pages/dashboard05.dart';
import 'package:stsj/core/views/activities/sales_activities.dart';
import 'package:stsj/core/views/activities/carousel_route_details.dart';
import 'package:stsj/core/views/activities/image_preview.dart';
import 'package:stsj/core/views/activities/map.dart';
import 'package:stsj/core/views/activities/route_details.dart';
import 'package:stsj/core/views/activities/weekly_activities_report.dart';
import 'package:stsj/core/views/app_shell.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ApprovalDashboardPage.dart';
import 'package:stsj/core/views/report/absent_history.dart';
import 'package:stsj/core/views/report/bike_history.dart';
import 'package:stsj/core/views/report/browse_salesman.dart';
import 'package:stsj/core/views/report/mds_sparepart_stock.dart';
import 'package:stsj/core/views/report/service_history.dart';
import 'package:stsj/core/views/sales_dashboard/delivery.dart';
import 'package:stsj/core/views/sales_dashboard/delivery_approval.dart';
import 'package:stsj/core/views/sales_dashboard/delivery_map.dart';
import 'package:stsj/core/views/report/branch_free_stock.dart';
import 'package:stsj/core/views/sales_dashboard/delivery_monthly.dart';
import 'package:stsj/core/views/sales_dashboard/packing.dart';
import 'package:stsj/core/views/sales_dashboard/picking.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard1_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard2_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard3_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard4_page.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard5_page.dart';
import 'package:stsj/dashboard-fixup/pages/fpm_browse_pages.dart';
import 'package:stsj/dashboard-fixup/pages/import_excel.dart';
import 'package:stsj/booking-service/booking_service_main.dart';
import 'package:stsj/core/config/menu_access_policy.dart';
import 'package:stsj/ganti-koordinat/pages/ganti_koordinat_page.dart';
import 'package:stsj/dashboard_pemetaan/pages/filter_dashboard.dart';
import 'package:stsj/external_web/pages/monitoring_network.dart';
import 'package:stsj/external_web/pages/p_web_bi_mkt_google_review.dart';
import 'package:stsj/external_web/pages/p_web_bi_mkt_manpower_condition.dart';
import 'package:stsj/external_web/pages/p_web_bi_mkt_network_report.dart';
import 'package:stsj/external_web/pages/p_web_bi_mkt_operational_dealer.dart';
import 'package:stsj/external_web/pages/p_web_bi_mkt_operational_sales_spv.dart';
import 'package:stsj/external_web/pages/p_web_bi_mkt_unit.dart';
import 'package:stsj/external_web/pages/p_web_bi_prt_samp.dart';
import 'package:stsj/external_web/pages/p_web_bi_prt_stsj.dart';
import 'package:stsj/global/globalVar.dart';
import 'package:stsj/alokasi-bm/pages/p_import_alokasi_bm.dart';
import 'package:stsj/router/not_found_page.dart';
import 'package:stsj/router/router_const.dart';
import 'package:stsj/core/views/Akun/akun_pages.dart';
import 'package:stsj/core/views/Sales_Dashboard/subpages/STUbyLeasingArea_pages/STUbyleasingArea_pages.dart';
import 'package:stsj/core/cleanArc/ServiceInput/presentasion/views/ServiceDashboard.dart';
import 'package:stsj/core/views/home_main_pages.dart';
import 'package:stsj/core/views/Login/login_pages.dart';
import 'package:stsj/core/views/Menu/menu_pages.dart';
import 'package:stsj/core/views/Otorisasi/OtorisasiSPK/OtorisasiSPK.dart';
import 'package:stsj/core/views/Otorisasi/otorisasi_mutasi_pages.dart';
import 'package:stsj/core/views/Otorisasi/otorisasi_pages.dart';
import 'package:stsj/core/views/report/report_Mainpages.dart';
import 'package:stsj/core/views/Sales_Dashboard/salesDashboard_mainpages.dart';
import 'package:stsj/core/views/Sales_Dashboard/subpages/STUbyGroupArea_pages/STUbyGroupArea.dart';
import 'package:stsj/core/views/Sales_Dashboard/subpages/STUbyDate_pages/STUbydate_pages.dart';
import 'package:stsj/core/views/Sales_Dashboard/subpages/STUbycategoryTotal_pages/categoryTotal_Pages.dart';
import 'package:stsj/core/views/Sales_Dashboard/subpages/STUkabArea_pages/kabArea_pages.dart';
import 'package:stsj/core/views/sales_dashboard/subpages/STUbyDP+Category_pages/STUbyDPCategoryArea_pages.dart';
import 'package:stsj/core/views/sales_dashboard/subpages/STUbyLeasingGroupCC/STUbyleasingGroupCC_pages.dart';

class RouterSettings {
  static Future<String?> redirect(BuildContext context, GoRouterState state) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (prefs.getBool("Status") == true) {
      GlobalVar.username = prefs.getString("UserID") ?? '';
      GlobalVar.CompanyID = prefs.getString("PT") ?? '';
      GlobalVar.userid = prefs.getString("EmployeeID") ?? '';
      return null;
    }

    return state.namedLocation(RoutesConstant.login);
  }

  /// Sends the user back to the menu when a page is opened under the wrong
  /// PT or without the privilege for it.
  static GoRouterRedirect _guard(String routeName) {
    return (context, state) async {
      final prefs = await SharedPreferences.getInstance();
      final policy = MenuAccessPolicy(
        entryLevelId: prefs.getString('EntryLevelID') ?? '',
        loginEntryLevelId: prefs.getString('LoginEntryLevelID') ?? '',
        companyCode: prefs.getString('CompanyName') ?? '',
        headerList: prefs.getStringList('header') ?? const [],
        subHeaderList: prefs.getStringList('subheader') ?? const [],
      );

      if (policy.canOpenRoute(routeName) || !context.mounted) return null;
      return state.namedLocation(RoutesConstant.menu);
    };
  }

  static final router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: redirect,
    routes: <RouteBase>[
      GoRoute(
        name: RoutesConstant.login,
        path: '/login',
        pageBuilder: (context, state) {
          return const MaterialPage(child: LoginPages());
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            name: RoutesConstant.homepage,
            path: '/',
            builder: (context, state) => HomePages(),
            routes: [
              GoRoute(
                name: RoutesConstant.account,
                path: 'account',
                pageBuilder: (context, state) {
                  return MaterialPage(child: AkunPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.report,
                redirect: _guard(RoutesConstant.report),
                path: 'report',
                pageBuilder: (context, state) {
                  return MaterialPage(child: ReportPages());
                },
              ),
              // ~:NEW:~
              GoRoute(
                name: RoutesConstant.fpm1stDashboard,
                redirect: _guard(RoutesConstant.fpm1stDashboard),
                path: 'dashboard',
                pageBuilder: (context, state) {
                  return MaterialPage(child: Dashboard1Page());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpm2ndDashboard,
                redirect: _guard(RoutesConstant.fpm2ndDashboard),
                path: 'dailyBengkel',
                pageBuilder: (context, state) {
                  return MaterialPage(child: Dashboard2Page());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpm3rdDashboard,
                redirect: _guard(RoutesConstant.fpm3rdDashboard),
                path: 'dailyMekanik',
                pageBuilder: (context, state) {
                  return MaterialPage(child: Dashboard3Page());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpm4thDashboard,
                redirect: _guard(RoutesConstant.fpm4thDashboard),
                path: 'bengkelBulanan',
                pageBuilder: (context, state) {
                  return MaterialPage(child: Dashboard4Page());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpmImportExcel,
                redirect: _guard(RoutesConstant.fpmImportExcel),
                path: 'importExcel',
                pageBuilder: (context, state) {
                  return MaterialPage(child: ImportExcel());
                },
              ),
              GoRoute(
                name: RoutesConstant.bookingService,
                redirect: _guard(RoutesConstant.bookingService),
                path: 'bookingService',
                pageBuilder: (context, state) {
                  return const MaterialPage(child: BookingServiceMainPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.branchFreeStock,
                redirect: _guard(RoutesConstant.branchFreeStock),
                path: 'branchFreeStock',
                pageBuilder: (context, state) {
                  return MaterialPage(child: BranchFreeStockPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.approvaldashboard,
                redirect: _guard(RoutesConstant.approvaldashboard),
                path: 'approvaldashboard',
                pageBuilder: (context, state) {
                  return MaterialPage(child: DashboardApprovalPage(0, GlobalVar.branch, "98", "STSJ", GlobalVar.userid, GlobalVar.username));
                },
              ),
              GoRoute(
                name: RoutesConstant.fpm5thDashboard,
                redirect: _guard(RoutesConstant.fpm5thDashboard),
                path: 'memberReport',
                pageBuilder: (context, state) {
                  return MaterialPage(child: Dashboard5Page());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpmReminderService,
                redirect: _guard(RoutesConstant.fpmReminderService),
                path: 'reminderService',
                pageBuilder: (context, state) {
                  return const MaterialPage(child: ReminderServicePage());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpmSurveyKepuasan,
                redirect: _guard(RoutesConstant.fpmSurveyKepuasan),
                path: 'surveyKepuasan',
                pageBuilder: (context, state) {
                  return const MaterialPage(child: SurveyKepuasanPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.fpmRedeemedVoucher,
                redirect: _guard(RoutesConstant.fpmRedeemedVoucher),
                path: 'redeemedVoucher',
                pageBuilder: (context, state) {
                  return const MaterialPage(child: RedeemedVoucherPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.absentHistory,
                redirect: _guard(RoutesConstant.absentHistory),
                path: 'absentHistory',
                pageBuilder: (context, state) {
                  return MaterialPage(child: AbsentHistoryPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.browseSalesman,
                redirect: _guard(RoutesConstant.browseSalesman),
                path: 'browseSalesman',
                pageBuilder: (context, state) {
                  return MaterialPage(child: BrowseSalesmanPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.bikesHistory,
                redirect: _guard(RoutesConstant.bikesHistory),
                path: 'bikesHistory',
                pageBuilder: (context, state) {
                  return MaterialPage(child: BikesHistoryPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.serviceHistory,
                redirect: _guard(RoutesConstant.serviceHistory),
                path: 'serviceHistory',
                pageBuilder: (context, state) {
                  return MaterialPage(child: ServiceHistoryPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.mdsSparepartStock,
                redirect: _guard(RoutesConstant.mdsSparepartStock),
                path: 'mdsSparepartStock',
                pageBuilder: (context, state) {
                  return MaterialPage(child: MdsSparepartStockPage());
                },
              ),
              // ~:NEW:~
              GoRoute(
                name: RoutesConstant.menu,
                path: 'menu',
                pageBuilder: (context, state) {
                  return MaterialPage(child: MenuPages());
                },
              ),
              GoRoute(
                name: RoutesConstant.otorisasiMutasi,
                redirect: _guard(RoutesConstant.otorisasiMutasi),
                path: 'otorisasiMutasi',
                pageBuilder: (context, state) {
                  return MaterialPage(child: OtorisasiMutasiPages());
                },
              ),
              GoRoute(
                name: RoutesConstant.otorisasi,
                redirect: _guard(RoutesConstant.otorisasi),
                path: 'authorization',
                pageBuilder: (context, state) {
                  return MaterialPage(child: OtoriasiPages());
                },
              ),
              GoRoute(
                name: RoutesConstant.dashboardService,
                redirect: _guard(RoutesConstant.dashboardService),
                path: 'dashboardService',
                pageBuilder: (context, state) {
                  return MaterialPage(child: DashboardServiceMain());
                },
              ),
              GoRoute(
                name: RoutesConstant.delivery,
                redirect: _guard(RoutesConstant.delivery),
                path: 'delivery',
                pageBuilder: (context, state) {
                  return MaterialPage(child: DeliveryPage());
                },
                routes: [
                  GoRoute(
                    name: RoutesConstant.mapDelivery,
                    redirect: _guard(RoutesConstant.mapDelivery),
                    path: 'detilMap',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: DeliveryMap());
                    },
                  ),
                ],
              ),
              GoRoute(
                name: RoutesConstant.deliveryApproval,
                redirect: _guard(RoutesConstant.deliveryApproval),
                path: 'deliveryApproval',
                pageBuilder: (context, state) {
                  return MaterialPage(child: DeliveryApproval());
                },
              ),
              GoRoute(
                name: RoutesConstant.deliveryMonthly,
                redirect: _guard(RoutesConstant.deliveryMonthly),
                path: 'deliveryMonthly',
                pageBuilder: (context, state) {
                  return MaterialPage(child: DeliveryMonthly());
                },
              ),
              GoRoute(
                name: RoutesConstant.picking,
                redirect: _guard(RoutesConstant.picking),
                path: 'picking',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PickingPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.packing,
                redirect: _guard(RoutesConstant.packing),
                path: 'packing',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PackingPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.service,
                redirect: _guard(RoutesConstant.service),
                path: 'service',
                pageBuilder: (context, state) {
                  return MaterialPage(child: ServiceInput());
                },
              ),
              GoRoute(
                name: RoutesConstant.authorizationSPK,
                redirect: _guard(RoutesConstant.authorizationSPK),
                path: 'otorisasiSPK',
                pageBuilder: (context, state) {
                  return MaterialPage(child: OtorisasiSPK());
                },
              ),
              GoRoute(
                name: RoutesConstant.salesDashboard,
                redirect: _guard(RoutesConstant.salesDashboard),
                path: 'salesDashboard',
                builder: (context, state) => SalesPages(),
                routes: [
                  GoRoute(
                    name: RoutesConstant.salesDashboardkab,
                    path: 'areakab',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: ListKabAreaPages());
                    },
                  ),
                  GoRoute(
                    name: RoutesConstant.salesDashboardleasingArea,
                    path: 'leasingArea',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: ListAreaPages());
                    },
                  ),
                  GoRoute(
                    name: RoutesConstant.salesDashboardareaGroup,
                    path: 'areaGroup',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: GroupAreaPages());
                    },
                  ),
                  GoRoute(
                    name: RoutesConstant.salesDashboardleasingDP,
                    path: 'leasing-area-dp-category',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: DPwithCategoryPages());
                    },
                  ),
                  GoRoute(
                    name: RoutesConstant.salesDashboardleasingGroupCC,
                    path: 'leasingGroupCC',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: GroupLeasingCCAreaPages());
                    },
                  ),
                  GoRoute(
                    name: RoutesConstant.salesDashboardtipe,
                    path: 'kategoriTipe',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: ListCategoryTotal());
                    },
                  ),
                  GoRoute(
                    name: RoutesConstant.salesDashboardtipeDaily,
                    path: 'kategoriDaily',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: ListSTUbyDate());
                    },
                  ),
                ],
              ),
              // ~:NEW:~
              // Maps
              GoRoute(
                name: RoutesConstant.map,
                redirect: _guard(RoutesConstant.map),
                path: 'map',
                pageBuilder: (context, state) {
                  return MaterialPage(child: MapPage());
                },
                routes: [
                  GoRoute(
                    name: RoutesConstant.carouselRouteDetails,
                    path: 'carouselRouteDetails',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: CarouselRouteDetailsPage());
                    },
                    routes: [
                      GoRoute(
                        name: RoutesConstant.carouselImageView,
                        path: 'carouselImageView',
                        pageBuilder: (context, state) {
                          return MaterialPage(child: ImageView());
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    name: RoutesConstant.routeDetails,
                    path: 'routeDetails',
                    pageBuilder: (context, state) {
                      return MaterialPage(child: RouteDetailsPage());
                    },
                    routes: [
                      GoRoute(
                        name: RoutesConstant.routeImageView,
                        path: 'routeImageView',
                        pageBuilder: (context, state) {
                          return MaterialPage(child: ImageView());
                        },
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                name: RoutesConstant.salesActivities,
                redirect: _guard(RoutesConstant.salesActivities),
                path: 'salesActivities',
                pageBuilder: (context, state) {
                  return MaterialPage(child: SalesActivitiesPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.managerActivities,
                redirect: _guard(RoutesConstant.managerActivities),
                path: 'managerActivities',
                pageBuilder: (context, state) {
                  //return MaterialPage(child: ManagerActivitiesPage());
                  return MaterialPage(child: ManagerActivities2());
                },
                // routes: [
                //   GoRoute(
                //     name: RoutesConstant.managerActivitiesInMap,
                //     path: 'managerActivitiesInMap',
                //     pageBuilder: (context, state) {
                //       return MaterialPage(child: OpenMap());
                //     },
                //   ),
                // ],
              ),
              GoRoute(
                name: RoutesConstant.filterPemetaan,
                redirect: _guard(RoutesConstant.filterPemetaan),
                path: 'filterPemetaan',
                pageBuilder: (context, state) {
                  return MaterialPage(child: FilterDashboard());
                },
              ),
              GoRoute(
                name: RoutesConstant.filterPoint,
                redirect: _guard(RoutesConstant.filterPoint),
                path: 'filterPoint',
                pageBuilder: (context, state) {
                  return MaterialPage(child: FilterPage());
                },
              ),
              GoRoute(
                name: RoutesConstant.targetResult,
                redirect: _guard(RoutesConstant.targetResult),
                path: 'targetResult',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PointVsTarget());
                },
              ),
              // GoRoute(
              //   name: RoutesConstant.activitiesPoint,
              //   path: 'activitiesPoint',
              //   pageBuilder: (context, state) {
              //     return MaterialPage(child: FilterPage());
              //   },
              // routes: [
              //   GoRoute(
              //     name: RoutesConstant.editActivitiesPoint,
              //     path: 'editActivitiesPoint',
              //     pageBuilder: (context, state) {
              //       return MaterialPage(child: EditActivitiesPoint());
              //     },
              //   ),
              // ],
              //),
              GoRoute(
                name: RoutesConstant.importTargetActivities,
                redirect: _guard(RoutesConstant.importTargetActivities),
                path: 'importTargetActivites',
                pageBuilder: (context, state) {
                  return MaterialPage(child: ImportTargetDealer());
                },
              ),
              GoRoute(
                name: RoutesConstant.pdcaNetwork,
                path: 'network',
                pageBuilder: (context, state) {
                  return MaterialPage(child: MonitoringNetwork());
                },
              ),
              GoRoute(
                name: RoutesConstant.pdcaNetwork1,
                path: 'network1',
                pageBuilder: (context, state) {
                  return MaterialPage(child: MonitoringNetwork());
                },
              ),
              GoRoute(
                name: RoutesConstant.pdcaNetwork2,
                path: 'network2',
                pageBuilder: (context, state) {
                  return MaterialPage(child: MonitoringNetwork());
                },
              ),
              GoRoute(
                name: RoutesConstant.weeklyActivitiesReport,
                redirect: _guard(RoutesConstant.weeklyActivitiesReport),
                path: 'weeklyActivitiesReport',
                pageBuilder: (context, state) {
                  return MaterialPage(child: WeeklyActivitiesReport());
                },
              ),
              GoRoute(
                name: RoutesConstant.importAlokasiBM,
                redirect: _guard(RoutesConstant.importAlokasiBM),
                path: 'importAlokasiBM',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PImportAlokasiBM());
                },
              ),
              GoRoute(
                name: RoutesConstant.koreksiAlokasiBM,
                redirect: _guard(RoutesConstant.koreksiAlokasiBM),
                path: 'koreksiAlokasiBM',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PKoreksiAlokasiBM());
                },
              ),
              GoRoute(
                name: RoutesConstant.historyAktivitasSubDealer,
                redirect: _guard(RoutesConstant.historyAktivitasSubDealer),
                path: 'historyAktivitasSubDealer',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PSubDealerHistory());
                },
              ),
              GoRoute(
                name: RoutesConstant.importCetakQR,
                redirect: _guard(RoutesConstant.importCetakQR),
                path: 'importCetakQR',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PImportCetakQR());
                },
              ),
              GoRoute(
                name: RoutesConstant.dashboardsales,
                redirect: _guard(RoutesConstant.dashboardsales),
                path: 'dashboardsales',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBIMktUnit());
                },
              ),
              GoRoute(
                name: RoutesConstant.operationaldealer,
                redirect: _guard(RoutesConstant.operationaldealer),
                path: 'operationaldealer',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBiMktOperationalDealer());
                },
              ),
              GoRoute(
                name: RoutesConstant.dashboardgooglereview,
                redirect: _guard(RoutesConstant.dashboardgooglereview),
                path: 'dashboardgooglereview',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBIMktGoogleReview());
                },
              ),
              GoRoute(
                name: RoutesConstant.operationalsalessupervisor,
                redirect: _guard(RoutesConstant.operationalsalessupervisor),
                path: 'operationalsalessupervisor',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBiMktOperationalSalesSpv());
                },
              ),
              GoRoute(
                name: RoutesConstant.manpowercondition,
                redirect: _guard(RoutesConstant.manpowercondition),
                path: 'manpowercondition',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBiMktManpowerCondition());
                },
              ),
              GoRoute(
                name: RoutesConstant.networkreport,
                redirect: _guard(RoutesConstant.networkreport),
                path: 'networkreport',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBiMktNetworkReport());
                },
              ),
              GoRoute(
                name: RoutesConstant.dashboardSparepartstsj,
                redirect: _guard(RoutesConstant.dashboardSparepartstsj),
                path: 'dashboardSparepartSTSJ',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBIPartSTSJ());
                },
              ),
              GoRoute(
                name: RoutesConstant.dashboardSparepartsamp,
                redirect: _guard(RoutesConstant.dashboardSparepartsamp),
                path: 'dashboardSparepartSAMP',
                pageBuilder: (context, state) {
                  return MaterialPage(child: PWebBIPartSAMP());
                },
              ),
              GoRoute(
                name: RoutesConstant.gantiKoordinat,
                redirect: _guard(RoutesConstant.gantiKoordinat),
                path: 'gantiKoordinat',
                pageBuilder: (context, state) {
                  return const MaterialPage(child: GantiKoordinatPage());
                },
              ),
              // ~:NEW:~
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );

  // static Future<String?> redirect(
  //     BuildContext context, GoRouterState state) async {
  //   // akses Provider di luar widget tree
  //   // LoginModel loginModel = Provider.of<LoginModel>(context, listen: false);
  //   // bool isLogin = loginModel.islogin;

  //   SharedPreferences prefs = await SharedPreferences.getInstance();

  //   if (prefs.getBool("Status") != true) {
  //     // User is already logged in, return null to stay on the current route.
  //     return '/';
  //   } else {
  //     // Fluttertoast.showToast(
  //     //     msg: "Anda belum login. Silahkan login terlebih dahulu", // message
  //     //     toastLength: Toast.LENGTH_LONG, // length
  //     //     gravity: ToastGravity.CENTER, // location
  //     //     webPosition: "center",
  //     //     webBgColor: "linear-gradient(to right, #dc1c13, #dc1c13)",
  //     //     timeInSecForIosWeb: 2 // duration
  //     //     );
  //   }
  // }
}

class DashboardSelector extends StatelessWidget {
  final String dashboard;
  final List<Dashboard> value;

  DashboardSelector({required this.dashboard, required this.value});

  @override
  Widget build(BuildContext context) {
    switch (dashboard) {
      case 'Dashboard01':
        return Dashboard01(value);
      case 'Dashboard02':
        return Dashboard02(value);
      case 'Dashboard03':
        return Dashboard03(value);
      case 'Dashboard04':
        return Dashboard04(value);
      case 'Dashboard05':
        return Dashboard05(value);
      default:
        throw 'HALAMAN TIDAK DITEMUKAN';
    }
  }
}
