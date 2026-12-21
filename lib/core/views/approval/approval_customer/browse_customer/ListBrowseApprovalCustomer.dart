import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:stsj/core/views/approval/approval_customer/form_customer/ApprovalFormPage.dart';
import 'WidgetApprovalCustomerCard.dart';
import 'ApprovalDashboardItem.dart';

// ignore: must_be_immutable
class ApprovalListCustomerPage extends StatefulWidget {
  final int counter;
  final String branch;
  final String shop;
  final String KodePerusahaan;
  String UserID;
  String UserName;
  ApprovalListCustomerPage(this.counter, this.branch, this.shop, this.KodePerusahaan, this.UserID, this.UserName, {super.key});

  @override
  State<ApprovalListCustomerPage> createState() => _ApprovalListCustomerPageState();
}

class _ApprovalListCustomerPageState extends State<ApprovalListCustomerPage> {
  // Data mentah dari server yang sudah lolos Status == 'S' (dasar semua tab)
  final List<Map> _rawS = [];

  // Data yang ditampilkan sesuai tab aktif
  final List<ApprovalItem> _items = [];

  bool _isLoading = true;

  int _LevelAkses = 0;

  // 0 = Semua, 1 = Belum Approved, 2 = Approved, 3 = Tolak
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ===== helper konversi aman (karena field model non-nullable) =====
  String _s(dynamic v) => v?.toString() ?? '';
  double _d(dynamic v) => v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? 0.0);
  int _i(dynamic v) => v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? 0);

  String get _userId => widget.UserName.trim().toUpperCase();

  int _getAccessLevel(Map item, String userId) {
    if (userId.isEmpty) return 0;
    for (int i = 1; i <= 5; i++) {
      final approverId = _s(item['A${i}UserID']).trim().toUpperCase();
      debugPrint("approverID $approverId");
      debugPrint("UserID $_userId");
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
        debugPrint("UserID $_userId");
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
        debugPrint("UserID $_userId");
        if (approverId != userId) continue;

        final StatusName = _s(item['StatusNameA$i']);
        debugPrint("StatusName $StatusName");

        final status = _s(item['StatusA$i']).trim().toUpperCase();
        debugPrint("status $status");

        if (StatusName == "REJECTED") return i;
      }
    }

    return 0;
  }

  void _LevelAccessFunction() {
    final userId = _userId;
    final result = <ApprovalItem>[];

    for (final raw in _rawS) {
      _LevelAkses = _getAccessLevel(raw, userId);
    }

    debugPrint("Level akses $_LevelAkses");
  }

  /// Terapkan filter sesuai tab aktif ke data _rawS (semuanya sudah Status 'S').
  void _applyFilter() {
    final userId = _userId;
    final result = <ApprovalItem>[];

    // _rawS[0]['Status'] = 'R';

    for (final raw in _rawS) {
      debugPrint("raw loop $raw");
      final pendingLevel = _getPendingLevel(raw, userId);
      debugPrint("Pending Level $pendingLevel");
      final approvedLevel = _getApprovedLevel(raw, userId);
      debugPrint("Approved Level $approvedLevel");
      final rejectedLevel = _getRejectedLevel(raw, userId);
      debugPrint("Rejected level $rejectedLevel");

      bool ok;
      switch (_tabIndex) {
        case 1: // Belum Approved
          ok = pendingLevel > 0;
          break;
        case 2: // Approved
          ok = approvedLevel > 0;
          break;
        case 3:
          ok = rejectedLevel > 0;
          break;
        default: // Semua -> semua data raw yang Status 'S'
          ok = true;
      }
      if (!ok) continue;

      final level = pendingLevel > 0 ? pendingLevel : 0;
      result.add(_toItem(raw, level));
    }

    _items
      ..clear()
      ..addAll(result);
  }

  ApprovalItem _toItem(Map item, int level) {
    return ApprovalItem(
        NomorNumerator: _s(item['Numerator']),
        NamaToko: _s(item['ShopName']),
        NamaOwner: _s(item['OwnerName']),
        TanggalDibuat: _s(item['SysDate']),
        SubmitDate: _s(item['SubmitDate']),
        StatusName: _s(item['StatusName']),
        NoPelanggan: 'PATEN',
        NoTelepon: _s(item['PhoneNo']),
        NPWP: _s(item['NPWPNo']),
        StatusToko: item['ShopOwnerStatusName'] == 'KONTRAKAN' ? 'Kontrakan' : 'Milik Sendiri',
        FotoKTPBase64: '',
        FotoNPWPBase64: '',
        FotoTokoBase64: '',
        AlamatToko: _s(item['ShopAddress']),
        AlamatRumah: _s(item['OwnerHomeAddress']),
        StatusRumah: item['HomeOwnerStatusName'] == 'KONTRAKAN' ? 'Kontrakan' : 'Milik Sendiri',
        OmzetYGP: _d(item['YGPOmzet']),
        OmzetOil: _d(item['OilOmzet']),
        TargetYGP: _d(item['YGPTarget']),
        TargetOil: _d(item['OilTarget']),
        BasicDisc: _d(item['BasicDisc']),
        LimitYGP: _d(item['YGPLimit']),
        LimitOli: _d(item['OilLimit']),
        FootNotes: _s(item['Footnotes']),
        C_TOP: _i(item['C_TOP']),
        Status: _s(item['Status']),
        StatusManagerArea: _s(item['StatusA1']),
        StatusFinance: _s(item['StatusA2']),
        StatusGM1: _s(item['StatusA3']),
        StatusGM2: _s(item['StatusA4']),
        StatusDirektur: _s(item['StatusA5']),
        A1UserID: _s(item['A1UserID']),
        A2UserID: _s(item['A2UserID']),
        A3UserID: _s(item['A3UserID']),
        A4UserID: _s(item['A4UserID']),
        A5UserID: _s(item['A5UserID']),
        FlagA1: _i(item['FlagA1']),
        FlagA2: _i(item['FlagA2']),
        FlagA3: _i(item['FlagA3']),
        FlagA4: _i(item['FlagA4']),
        FlagA5: _i(item['FlagA5']),
        UserIDPengajuan: item['UserID'],
        StatusDateA1: item['StatusDateA1'],
        StatusDateA2: item['StatusDateA2'],
        StatusDateA3: item['StatusDateA3'],
        StatusDateA4: item['StatusDateA4'],
        StatusDateA5: item['StatusDateA5'],
        ShopProvince: item['ShopProvince'],
        ShopDistrict: item['ShopDistrict'],
        ShopSubDistrict: item['ShopSubDistrict'],
        ShopVillage: item['ShopVillage'],
        ShopPostalCode: item['ShopPostalCode'],
        ApprovalLevel: level);
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // widget.UserName = 'LAURENTIUS PANTORO';
      debugPrint("Branch ${widget.branch}");
      debugPrint("Shop ${widget.shop}");
      debugPrint("username ${widget.UserName}");

      String branch = widget.branch;
      if (widget.UserName == 'MULYONO' || widget.UserName == 'CAHYA SUNJAYA' || widget.UserName == 'LUIS') {
        branch = '';
      }

      final body = jsonEncode({
        'CompanyID': widget.KodePerusahaan,
        'Branch': branch,
        'Shop': '98',
        'UserID': widget.UserName,
        'BeginDate': '',
        'EndDate': '',
        'Status': ''
      });

      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseNewRequest'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw HttpException('Server error (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final List list = decoded['Data'] ?? [];
      debugPrint("raw response $list");

      // Filter dasar untuk SEMUA tab: Status utama hanya 'S'
      // final onlyS = list.where((item) => _s(item['Status']).trim().toUpperCase() == 'S').cast<Map>().toList();

      final selainD = list.where((item) => _s(item['Status']).trim().toUpperCase() != 'D').cast<Map>().toList();

      final listPending = selainD.where((raw) => _getPendingLevel(raw, _userId) > 0).toList();

      final listApproved = selainD.where((raw) => _getApprovedLevel(raw, _userId) > 0).toList();

      final listRejected = selainD.where((raw) => _getRejectedLevel(raw, _userId) > 0).toList();

// Gabungkan hasil ketiganya
      final gabungan = <Map>[
        ...listPending,
        ...listApproved,
        ...listRejected,
      ];

      setState(() {
        _rawS
          ..clear()
          ..addAll(gabungan);
        _applyFilter();
        _LevelAccessFunction();
      });
    } on TimeoutException {
      _showError('Koneksi timeout. Server tidak merespons, coba lagi.');
    } on SocketException {
      _showError('Tidak ada koneksi internet atau server tidak bisa dijangkau.');
    } on HttpException catch (e) {
      _showError(e.message);
    } on FormatException {
      _showError('Format data dari server tidak valid.');
    } catch (e) {
      _showError('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Coba lagi', onPressed: _loadData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          title: const Text(
            'List Pengajuan Approval  Customer',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: Colors.blue[900],
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTabBar(),
              const SizedBox(height: 8),
              Expanded(
                child: _isLoading ? const Center(child: CircularProgressIndicator()) : _buildList(_items),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE6E8EE))),
      ),
      child: TabBar(
        isScrollable: false,
        tabAlignment: TabAlignment.fill, // biar mulai dari kiri (Flutter 3.13+)
        labelColor: const Color(0xFF2F6BFF),
        unselectedLabelColor: Colors.black54,
        indicatorColor: const Color(0xFF2F6BFF),
        indicatorWeight: 2,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        onTap: (i) {
          setState(() {
            _tabIndex = i;
            _applyFilter();
          });
        },
        tabs: const [
          Tab(text: 'SEMUA'),
          Tab(text: 'TUGAS SAYA'),
          Tab(text: 'SUDAH DIAPPROVED'),
          Tab(text: 'DITOLAK'),
        ],
      ),
    );
  }

  Widget _buildList(List<ApprovalItem> list) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: list.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 200),
                Center(child: Text('Tidak ada data', style: TextStyle(color: Colors.black45))),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final item = list[i];
                return ApprovalCard(
                  item: item,
                  levelAccess: _LevelAkses,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ApprovalDetailPage(item: item, UserName: widget.UserName)),
                    );
                    _loadData();
                  },
                );
              },
            ),
    );
  }
}
