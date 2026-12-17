import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/dashboard-fixup/models/dashboard1_model.dart';
import 'package:stsj/dashboard-fixup/models/detail_dashboard1_model.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard1_chart.dart';
import 'package:stsj/dashboard-fixup/pages/dashboard1_table.dart';
import 'package:stsj/dashboard-fixup/services/api.dart';
import 'package:stsj/dashboard-fixup/utilities/basepage.dart';
import 'package:stsj/dashboard-fixup/widgets/period_filter.dart';
import 'package:stsj/global/widget/app_bar.dart';
import 'package:stsj/global/widget/fixup_app_bar_title.dart';
import 'package:stsj/router/router_const.dart';

//HASIL DATA BEDA ANTARA BULAN "03" vs "3"
class Dashboard1Page extends StatefulWidget {
  const Dashboard1Page({
    super.key,
  });

  @override
  State<Dashboard1Page> createState() => _Dashboard1PageState();
}

class _Dashboard1PageState extends State<Dashboard1Page> with BasePage, AutomaticKeepAliveClientMixin<Dashboard1Page> {
  late List<Dashboard1> listDashboard1;
  late List<DetailDashboard1> sortDetailOmset;
  /// The selected month, as its first day.
  late DateTime period;
  bool dashboardView = true;

  String get bln => period.month.toString().padLeft(2, '0');
  String get thn => '${period.year}';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    period = DateTime(now.year, now.month);
    loadData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
      error = false;
      listDashboard1 = [];
      sortDetailOmset = [];
    });

    await getListApi();

    if (mounted) setState(() => loading = false);
  }

  void changePeriod(DateTime value) {
    period = value;
    loadData();
  }

  Future getListApi() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      listDashboard1.addAll(await SampApi.getDashboard1(
        prefs.getString("UserID")!,
        bln,
        thn,
      ));
      if (listDashboard1.isEmpty) throw 'DATA NOT FOUND';

      //*SORT OMSET
      sortDetailOmset.addAll(listDashboard1[0].detail);
      sortDetailOmset.sort((a, b) => b.omsetTmBS.compareTo(a.omsetTmBS));
    } catch (e) {
      error = true;
      txtError = e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.blue[50]!.withAlpha(200),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: CustomAppBar(
          goBack: RoutesConstant.menu,
          title: const FixUpAppBarTitle(
            title: 'FPM Dashboard',
            icon: Icons.analytics_outlined,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: startUpPage(
              onRefresh: loadData,
              child: dashboardView ? Dashboard1Chart(listDashboard1, sortDetailOmset, bln) : Dashboard1Table(listDashboard1, bln),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                //*PERIOD FILTER
                Container(
                  color: Colors.white.withValues(alpha: 0.7),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PeriodFilterButton(
                        period: period,
                        onChanged: loading ? null : changePeriod,
                      ),
                      if (!loading && !error) ...[
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: () {
                            setState(() => dashboardView = !dashboardView);
                          },
                          style: const ButtonStyle(
                            padding: WidgetStatePropertyAll(EdgeInsets.zero),
                            overlayColor: WidgetStatePropertyAll(Colors.transparent),
                            minimumSize: WidgetStatePropertyAll(Size(50, 20)),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            dashboardView ? '🔁Switch Table' : '🔁Switch Dashboard',
                            style: const TextStyle(
                              fontSize: 10,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                //*FOOTER (shrinks instead of overlapping the filter on phones)
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        color: Colors.white.withValues(alpha: 0.7),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [Text('\u00a9 ', style: TextStyle(fontSize: 10)), Text(' 2025 IT Basra Corporation', style: TextStyle(fontSize: 10))],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
