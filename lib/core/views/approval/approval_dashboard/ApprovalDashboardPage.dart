import 'dart:convert';
import 'dart:html' as html; // hanya jalan di Flutter web

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:stsj/core/views/approval/approval_customer/browse_customer/ApprovalDashboardItem.dart';
import 'package:stsj/core/views/approval/approval_customer/browse_customer/ListBrowseApprovalCustomer.dart';
import 'package:stsj/core/views/approval/approval_customer/form_customer/ApprovalFormPage.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ApprovalCustomerDashboard.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ApprovalUpLimitDashboard.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ExportFileExcel.dart';
import 'package:stsj/core/views/approval/approval_dashboard/RingkasanApproval.dart';
import 'package:stsj/core/views/approval/approval_up_limit/browse_up_limit/ApprovalUpLimitItem.dart';
import 'package:stsj/core/views/approval/approval_up_limit/browse_up_limit/ListBrowseUpLimit.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/router/router_const.dart';

/// ===== Halaman utama (StatefulWidget) =====
class DashboardApprovalPage extends StatefulWidget {
  int counter = 0;
  String branch = "";
  String shop = "";
  String KodePerusahaan = "";
  String KodeKaryawan = "";
  String UserID = "";

  DashboardApprovalPage(this.counter, this.branch, this.shop, this.KodePerusahaan, this.KodeKaryawan, this.UserID, {super.key});

  @override
  State<DashboardApprovalPage> createState() => _DashboardApprovalPageState();
}

class _DashboardApprovalPageState extends State<DashboardApprovalPage> {
  String _filter = 'Semua Pengajuan';

  bool _isLoading = true;

  int _all = 0;
  int _pending = 0;
  int _approved = 0;
  int _ditolak = 0;

  List<Map> _rawS = [];

  List<Map> _rawS2 = [];

  List<ApprovalItem> _ApprovalCustomerBaru = [
    // PengajuanItemDashboard(kode: 'PGJ-2024-000128', nama: 'Toko Maju Jaya', status: 'Menunggu'),
    // PengajuanItemDashboard(kode: 'PGJ-2024-000127', nama: 'Sentral Motor', status: 'Menunggu'),
    // PengajuanItemDashboard(kode: 'PGJ-2024-000126', nama: 'Aneka Parts', status: 'Disetujui'),
  ];

  List<ApprovalUpLimitItem> _items = [
    // PengajuanItem(nomor: 'PGJ-2024-000128', toko: 'Toko Maju Jaya', salesman: 'Andi Setiawan', tanggal: '15/05/2024', status: 'Menunggu'),
    // PengajuanItem(nomor: 'PGJ-2024-000127', toko: 'Sentral Motor', salesman: 'Budi Santoso', tanggal: '15/05/2024', status: 'Menunggu'),
    // PengajuanItem(nomor: 'PGJ-2024-000126', toko: 'Aneka Parts', salesman: 'Citra Lestari', tanggal: '14/05/2024', status: 'Disetujui'),
    // PengajuanItem(nomor: 'PGJ-2024-000125', toko: 'Jaya Abadi', salesman: 'Dedi Kurniawan', tanggal: '14/05/2024', status: 'Menunggu'),
  ];

  int _LevelAkses = 0;

  void _LevelAccessFunction() {
    final userId = widget.UserID;

    for (final raw in _rawS) {
      _LevelAkses = _getAccessLevel(raw, userId);
    }

    debugPrint("Level akses $_LevelAkses");
  }

  int _i(dynamic v) => v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? 0);

  int _getAccessLevel(Map item, String userId) {
    if (userId.isEmpty) return 0;
    for (int i = 1; i <= 5; i++) {
      final approverId = _s(item['A${i}UserID']).trim().toUpperCase();
      debugPrint("approverID $approverId");

      if (approverId == userId) {
        return i;
      }
    }
    return 0;
  }

  /// Level (1..5) milik user dengan Flag == '1' dan Status == 'P' (pending). 0 jika tidak ada.
  int _getPendingLevel(Map item, String userId) {
    if (userId.isEmpty) return 0;

    if (item['StatusName'] == 'SUBMITTED') {
      for (int i = 1; i <= 5; i++) {
        final approverId = _s(item['A${i}UserID']).trim().toUpperCase();
        debugPrint("approverID $approverId");
        // debugPrint("UserID $_userId");
        if (approverId != userId) continue;

        final flag = _i(item['FlagA$i']);
        debugPrint("flag $flag");

        final status = _s(item['StatusA$i']).trim().toUpperCase();
        debugPrint("status $status");

        if (flag == 1 && status == 'P') return i;
      }
    }

    return 0;
  }

  /// Level (1..5) milik user dengan Status == 'A' (sudah approve). 0 jika tidak ada.
  int _getApprovedLevel(Map item, String userId) {
    if (userId.isEmpty) return 0;

    for (int i = 1; i <= 5; i++) {
      debugPrint("masuk get approved level");
      final approverId = _s(item['A${i}UserID']).trim().toUpperCase();
      if (approverId != userId) continue;

      final status = _s(item['StatusA$i']).trim().toUpperCase();
      if (status == 'A') return i;
    }
    return 0;
  }

  int _getRejectedLevel(Map item, String userId) {
    if (userId.isEmpty) return 0;

    if (item['StatusName'] == 'REJECTED') {
      for (int i = 1; i <= 5; i++) {
        final approverId = _s(item['A${i}UserID']).trim().toUpperCase();
        debugPrint("approverID $approverId");
        // debugPrint("UserID $_userId");
        if (approverId != userId) continue;

        final StatusName = _s(item['StatusNameA$i']);
        debugPrint("StatusName $StatusName");

        final status = _s(item['StatusA$i']).trim().toUpperCase();
        debugPrint("status $status");

        if (StatusName == "REJECTED") return i;
      }
    }

    // for (int i = 1; i <= 5; i++) {
    //   debugPrint("masuk get approved level");
    //   final approverId = _s(item['A${i}UserID']).trim().toUpperCase();
    //   if (approverId != userId) continue;

    //   final status = _s(item['StatusA$i']).trim().toUpperCase();
    //   if (status == 'R') return i;
    // }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    debugPrint("Login karyawan Username ${widget.UserID}");
    debugPrint("Kode karyawan  ${widget.KodeKaryawan}");
    debugPrint("Kode Perusahaan  ${widget.KodePerusahaan}");

    _fetchDataAll();
  }

  List<DetailOmzet> _toDetailList(dynamic raw) {
    if (raw is! List) return [];

    return raw
        .whereType<Map>()
        .map((d) => DetailOmzet(
              Bulan: _s(d['Bulan']),
              NamaBulan: _s(d['NamaBulan']).trim(),
              Omzet: _d(d['Omzet']),
              Retur: _d(d['Retur']),
            ))
        .where((d) => d.Bulan.trim().isNotEmpty) // buang baris kosong
        .toList();
  }

  Future<void> _fetchDataUpLimit() async {
    try {
      // TODO: ganti dengan URL API kamu
      String branch = widget.branch;
      if (widget.UserID == 'MULYONO' || widget.UserID == 'CAHYA SUNJAYA' || widget.UserID == 'LUIS') {
        branch = '';
      }
      debugPrint("Kode Perusahaan dashboard fetch data up limit ${widget.KodePerusahaan}");
      final body = jsonEncode({
        "CompanyID": widget.KodePerusahaan,
        "Branch": branch,
        "Shop": "98",
        "UserID": widget.UserID,
        "BeginDate": "",
        "EndDate": "",
        "Status": ""
      });

      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseNewLimitRequest'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        final List list = data['Data'] ?? [];
        debugPrint("isi List $list");

        final selainD = list.where((item) => _s(item['Status']).trim().toUpperCase() != 'D').cast<Map>().toList();

        List<Map> _rawUpLimit = [];

        final listPending = selainD.where((raw) => _getPendingLevel(raw, widget.UserID) > 0).toList();

        final listApproved = selainD.where((raw) => _getApprovedLevel(raw, widget.UserID) > 0).toList();

        final listRejected = selainD.where((raw) => _getRejectedLevel(raw, widget.UserID) > 0).toList();

        final gabungan = <Map>[
          ...listPending,
          ...listApproved,
          ...listRejected,
        ];

        _rawUpLimit
          ..clear()
          ..addAll(gabungan);

        if (!mounted) return;
        setState(() {
          _items = _rawUpLimit
              .map((e) => ApprovalUpLimitItem(
                    NomorNumerator: (e['Numerator'] ?? '').toString(),
                    CustomerID: (e['CustomerID'] ?? '').toString(),
                    CName: (e['CName'] ?? '').toString(),
                    CurrentBasicDisc: (e['CurrentBasicDisc']),
                    CurrentYGPLimit: (e['CurrentYGPLimit']),
                    CurrentOilLimit: (e['CurrentOilLimit']),
                    NewBasicDisc: (e['NewBasicDisc']),
                    NewYGPLimit: (e['NewYGPLimit'] ?? 0),
                    NewOilLimit: (e['NewOilLimit'] ?? 0),
                    TOmzet: (e['TOmzet'] ?? 0),
                    AOmzet: (e['AOmzet'] ?? 0),
                    Footnotes: e['Footnotes'],
                    UserID: e['UserID'],
                    SysDate: e['SysDate'],
                    Status: e['Status'],
                    StatusName: e['StatusName'],
                    SubmitDate: e['SubmitDate'],
                    StatusA1: e['StatusA1'],
                    StatusA2: e['StatusA2'],
                    StatusA3: e['StatusA3'],
                    StatusA4: e['StatusA4'],
                    StatusA5: e['StatusA5'],
                    A1UserID: e['A1UserID'],
                    A2UserID: e['A2UserID'],
                    A3UserID: e['A3UserID'],
                    A4UserID: e['A4UserID'],
                    A5UserID: e['A5UserID'],
                    FlagA1: e['FlagA1'],
                    FlagA2: e['FlagA2'],
                    FlagA3: e['FlagA3'],
                    FlagA4: e['FlagA4'],
                    FlagA5: e['FlagA5'],
                    StatusDateA1: e['StatusDateA1'],
                    StatusDateA2: e['StatusDateA2'],
                    StatusDateA3: e['StatusDateA3'],
                    StatusDateA4: e['StatusDateA4'],
                    StatusDateA5: e['StatusDateA5'],
                    Detail: _toDetailList(e['Detail']),
                  ))
              .toList();
        });
      } else {
        if (!mounted) return;
      }
    } catch (e) {
      if (!mounted) return;
      // setState(() {
      //   _isLoading = false;
      // });
    }
  }

  void _hitungRingkasan(String? filter) {
    // Ambil status dari masing-masing list
    debugPrint("Value filter $filter");
    // final statusUpLimit = _items.map((e) => e.StatusName.toString());
    final statusUpLimit = _items.map((e) {
      debugPrint("level  akses $_LevelAkses");
      switch (_LevelAkses) {
        case 1:
          return e.StatusA1 ?? '';
        case 2:
          return e.StatusA2 ?? '';
        case 3:
          return e.StatusA3 ?? '';
        case 4:
          return e.StatusA4 ?? '';
        case 5:
          return e.StatusA5 ?? '';
        default:
          return '';
      }
    }).toList();
    debugPrint("isi statusUpLimit $statusUpLimit");
    // final statusBaru =
    //     _ApprovalCustomerBaru.map((e) => (e.StatusName ?? '').toString());
    // debugPrint("statusBaru ${statusBaru}");
    final statusBaru = _ApprovalCustomerBaru.map((e) {
      switch (_LevelAkses) {
        case 1:
          return e.StatusManagerArea ?? '';
        case 2:
          return e.StatusFinance ?? '';
        case 3:
          return e.StatusGM1 ?? '';
        case 4:
          return e.StatusGM2 ?? '';
        case 5:
          return e.StatusDirektur ?? '';
        default:
          return '';
      }
    }).toList();
    debugPrint("isi statusBaru $statusBaru");

    // Pilih sumber data sesuai filter
    final Iterable<String> sumber;
    if (filter == 'Approval Up Limit Customer') {
      sumber = statusUpLimit;
    } else if (filter == 'Approval Customer Baru') {
      sumber = statusBaru;
    } else {
      sumber = [...statusBaru, ...statusUpLimit];
    }

    final semuaStatus = sumber.map((s) => s.trim().toUpperCase()).toList();

    setState(() {
      _pending = semuaStatus.where((s) => s == 'P').length;
      _approved = semuaStatus.where((s) => s == 'A').length;
      _ditolak = semuaStatus.where((s) => s == 'R' || s == 'D').length;
      _all = _pending + _approved + _ditolak;
    });

    debugPrint(
      "Ringkasan -> all: $_all, pending: $_pending, "
      "approved: $_approved, ditolak: $_ditolak",
    );
  }

  Future<void> _fetchDataAll() async {
    await Future.wait([
      _fetchDataNewCustomer(),
      _fetchDataUpLimit(),
    ]);

    if (!mounted) return;
    _hitungRingkasan("Semua Pengajuan");
    // setState(() {
    //   _hitungRingkasan();
    // });
  }

  String _s(dynamic v) => v?.toString() ?? '';
  double _d(dynamic v) => v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? 0.0);

  Future<void> _fetchDataNewCustomer() async {
    try {
      // TODO: ganti dengan URL API kamu
      debugPrint("Kode Perusahaan dashboard ${widget.KodePerusahaan}");
      debugPrint("widget branch ${widget.branch}");

      String branch = widget.branch;
      if (widget.UserID == 'MULYONO' || widget.UserID == 'CAHYA SUNJAYA' || widget.UserID == 'LUIS') {
        branch = '';
      }
      final body = jsonEncode({
        "CompanyID": widget.KodePerusahaan,
        "Branch": branch,
        "Shop": "98",
        "UserID": widget.UserID,
        "BeginDate": "",
        "EndDate": "",
        "Status": ""
      });

      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseNewRequest'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("Isi response data dashboard $data");

        // TODO: sesuaikan key dengan response API kamu

        final List list = data['Data'] ?? [];

        final selainD = list.where((item) => _s(item['Status']).trim().toUpperCase() != 'D').cast<Map>().toList();

        _rawS = selainD;
        _LevelAccessFunction();

        final listPending = selainD.where((raw) => _getPendingLevel(raw, widget.UserID) > 0).toList();

        final listApproved = selainD.where((raw) => _getApprovedLevel(raw, widget.UserID) > 0).toList();

        final listRejected = selainD.where((raw) => _getRejectedLevel(raw, widget.UserID) > 0).toList();

// Gabungkan hasil ketiganya
        final gabungan = <Map>[
          ...listPending,
          ...listApproved,
          ...listRejected,
        ]; // hitung level akses

        _rawS
          ..clear()
          ..addAll(gabungan);

        if (!mounted) return;
        setState(() {
          _ApprovalCustomerBaru = _rawS
              .map((e) => ApprovalItem(
                  NomorNumerator: e['Numerator'],
                  NamaToko: e['ShopName'],
                  NamaOwner: e['OwnerName'],
                  TanggalDibuat: e['SysDate'],
                  SubmitDate: e['SubmitDate'],
                  StatusName: e['StatusName'],
                  NoPelanggan: 'PATEN',
                  NoTelepon: e['PhoneNo'],
                  NPWP: e['NPWPNo'],
                  StatusToko: e['ShopOwnerStatusName'] == 'KONTRAKAN' ? 'Kontrakan' : 'Milik Sendiri',
                  FotoKTPBase64: '',
                  FotoNPWPBase64: '',
                  FotoTokoBase64: '',
                  AlamatToko: e['ShopAddress'],
                  AlamatRumah: e['OwnerHomeAddress'],
                  StatusRumah: e['HomeOwnerStatusName'] == 'KONTRAKAN' ? 'Kontrakan' : 'Milik Sendiri',
                  OmzetYGP: e['YGPOmzet'],
                  OmzetOil: e['OilOmzet'],
                  TargetYGP: e['YGPTarget'],
                  TargetOil: e['OilTarget'],
                  BasicDisc: e['BasicDisc'],
                  LimitYGP: e['YGPLimit'],
                  LimitOli: e['OilLimit'],
                  FootNotes: e['Footnotes'],
                  C_TOP: e['C_TOP'],
                  Status: e['Status'],
                  StatusManagerArea: e['StatusA1'],
                  StatusFinance: e['StatusA2'],
                  StatusGM1: e['StatusA3'],
                  StatusGM2: e['StatusA4'],
                  StatusDirektur: e['StatusA5'],
                  A1UserID: e['A1UserID'],
                  A2UserID: e['A2UserID'],
                  A3UserID: e['A3UserID'],
                  A4UserID: e['A4UserID'],
                  A5UserID: e['A5UserID'],
                  FlagA1: e['FlagA1'],
                  FlagA2: e['FlagA2'],
                  FlagA3: e['FlagA3'],
                  FlagA4: e['FlagA4'],
                  FlagA5: e['FlagA5'],
                  UserIDPengajuan: e['UserID'],
                  StatusDateA1: e['StatusDateA1'],
                  StatusDateA2: e['StatusDateA2'],
                  StatusDateA3: e['StatusDateA3'],
                  StatusDateA4: e['StatusDateA4'],
                  StatusDateA5: e['StatusDateA5'],
                  ApprovalLevel: 0,
                  ShopProvince: e['ShopProvince'],
                  ShopDistrict: e['ShopDistrict'],
                  ShopSubDistrict: e['ShopSubDistrict'],
                  ShopVillage: e['ShopVillage'],
                  ShopPostalCode: e['ShopPostalCode']))
              .toList();
        });
      } else {
        if (!mounted) return;
      }
    } catch (e) {
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: AppColors.softCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1.0),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          tooltip: 'Kembali ke Menu',
          onPressed: () => context.goNamed(RoutesConstant.menu),
        ),
        title: const Text(
          'Dashboard Approval Page',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => Future.wait([_fetchDataAll()]),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                FilterExportSection(
                  onChanged: (begin, end, jenis) {
                    // opsional: simpan filter ke state
                  },
                  onExport: (begin, end, jenis) async {
                    String tgl(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

                    String branch = widget.branch;
                    if (widget.UserID == 'MULYONO' || widget.UserID == 'CAHYA SUNJAYA' || widget.UserID == 'LUIS') {
                      branch = '';
                    }
                    final param = {
                      'PT': 'STSJ',
                      'ReportName': jenis == FilterExportSection.customerBaru
                          ? 'REKAP PENGAJUAN CUSTOMER' // sesuaikan nama report-nya
                          : 'REKAP PENGAJUAN LIMIT KREDIT CUSTOMER',
                      'UserID': '',
                      'Filter1': 'STSJ',
                      'Filter2': branch,
                      'Filter3': widget.shop,
                      'Filter4': '', // asumsi: begin date
                      'Filter5': tgl(begin), // asumsi: end date
                      'Filter6': tgl(end),
                      'Filter7': ''
                    };

                    final uri = Uri.https('basra.yamaha-jatim.co.id:2449', '/Report/ExportXls', {
                      'PT': 'SIS',
                      'Param': jsonEncode(param),
                    });

                    html.window.location.href = uri.toString();
                  },
                ),
                const SizedBox(height: 16),
                RingkasanApprovalSection(
                  filter: _filter,
                  all: _all,
                  pending: _pending,
                  approved: _approved,
                  ditolak: _ditolak,
                  onFilterChanged: (v) {
                    setState(() => _filter = v);
                    _hitungRingkasan(v);
                  },
                ),
                const SizedBox(height: 16),
                ApprovalCustomerSection(
                  items: _ApprovalCustomerBaru,
                  levelAkses: _LevelAkses,
                  onLihatSemua: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ApprovalListCustomerPage(0, widget.branch, widget.shop, widget.KodePerusahaan, widget.KodeKaryawan, widget.UserID),
                      ),
                    );
                  },
                  onItemTap: (item) async {
                    // TODO: navigasi ke detail
                    debugPrint("ontap ditekan");
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ApprovalDetailPage(item: item, UserName: widget.UserID)),
                    );
                    // await Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (_) => PengajuanPage(
                    //       widget.branch,
                    //       widget.shop,
                    //       widget.KodePerusahaan,
                    //       widget.UserID,
                    //       isAdd: false,
                    //       item: item, // data dari card yang ditekan
                    //     ),
                    //   ),
                    // );
                  },
                ),
                const SizedBox(height: 16),
                ApprovalLimitDashboardSection(
                  items: _items,
                  levelAkses: _LevelAkses,
                  onLihatSemua: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ApprovalListUpLimitPage(0, widget.branch, widget.shop, widget.KodePerusahaan, widget.KodeKaryawan, widget.UserID),
                      ),
                    );
                  },
                  onItemTap: (item) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
