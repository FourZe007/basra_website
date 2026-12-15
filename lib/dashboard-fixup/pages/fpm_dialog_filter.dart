import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/core/cleanArc/dashboard_service/widgets/datepicker_custom.dart';
import 'package:stsj/core/cleanArc/dashboard_service/widgets/dropdown_custom.dart';
import 'package:stsj/core/cleanArc/dashboard_service/widgets/snackbar_info.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/dashboard-fixup/utilities/fpm_dashboard.dart';
import 'package:stsj/dashboard-fixup/utilities/utils.dart';
import 'package:url_launcher/url_launcher.dart';

/// Workshop and date filter for the FPM Excel exports.
class FPMDialogFilter extends StatefulWidget {
  const FPMDialogFilter({super.key, required this.dashboard});

  /// Must be an export, i.e. have a [FpmDashboard.reportName].
  final FpmDashboard dashboard;

  @override
  State<FPMDialogFilter> createState() => _FPMDialogFilterState();
}

class _FPMDialogFilterState extends State<FPMDialogFilter> {
  late String bengkel, tgl;

  void setBengkel(String value) => setState(() => bengkel = value);
  void setTgl1(String value) => tgl = value;

  // ~:Excel Export:~
  Future<void> exportExcel(
    String reportName,
    MenuState state,
    ScaffoldMessengerState messenger,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('UserID') ?? '';
      if (userId.isEmpty) {
        throw 'Sesi login tidak ditemukan, silakan login ulang.';
      }
      // Escape the name: it sits in a quoted value inside the query string.
      final user = Uri.encodeComponent(userId.replaceAll("'", r"\'"));

      final baseUrl =
          "https://wsip.yamaha-jatim.co.id:2449/Report/ExportXls?PT=SAMP&Param={'PT':'SAMP','ReportName':'$reportName','UserID':'$user','Branch':'${state.getWorkshopName == '' ? '' : state.getWorkshopName.substring(0, 2)}','Shop':'${state.getWorkshopName == '' ? '' : state.getWorkshopName.substring(2, 4)}','TransNo':'','BeginDate':'','EndDate':'${state.getFpmDateFilter}','Filter1':'','Filter2':'','Filter3':'','Filter4':'','Filter5':'','Filter6':'','Filter7':'','Filter8':'','Filter9':'','Filter10':'','Filter11':'','Filter12':'','Filter13':'','Filter14':''}";

      await launchUrl(Uri.parse(baseUrl));
    } catch (e) {
      messenger.showSnackBar(info(true, e.toString()));
    }
  }

  @override
  void initState() {
    super.initState();

    bengkel = bengkelList[0]['id']!;
    tgl = DateTime.now().toString().substring(0, 10);
  }

  void find(
    BuildContext context,
    MenuState state,
  ) async {
    final reportName = widget.dashboard.reportName!;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);

    state.setWorkshopName(bengkel);
    state.setFpmDateFilter(tgl);

    await exportExcel(reportName, state, messenger);
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<MenuState>(context);

    return Theme(
      data: ThemeData(),
      child: AlertDialog(
        actionsPadding:
            const EdgeInsets.only(bottom: 20, top: 20, left: 20, right: 20),
        contentPadding:
            const EdgeInsets.only(top: 20, right: 20, left: 20, bottom: 5),
        title: Text(widget.dashboard.label,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        actionsAlignment: MainAxisAlignment.center,
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bengkel :',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                DropdownCustom(
                    bengkelList, bengkel, 'Pilih Bengkel', setBengkel),
                const SizedBox(height: 12),
                const Text(
                  'Tanggal :',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                DatepickerCustom(tgl, setTgl1),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => find(context, state),
            style: ButtonStyle(
              padding: const WidgetStatePropertyAll(EdgeInsets.all(10)),
              backgroundColor: const WidgetStatePropertyAll(Colors.indigo),
              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            child: const Text(
              'EXPORT',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
