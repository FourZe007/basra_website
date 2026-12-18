import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:stsj/core/views/approval/approval_up_limit/browse_up_limit/ApprovalUpLimitItem.dart';

const _blue = Color(0xFF1E5EFF);
const _orange = Color(0xFFFF9800);
const _green = Color(0xFF2E9E5B);
const _red = Color(0xFFE53935);
const _border = Color(0xFFE6E8EE);

String rupiah(double v) {
  final s = v.round().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

bool _isApproved(String s) => s.toUpperCase() == 'A';

// ======================= HALAMAN =======================
class ApprovalDetailPage extends StatefulWidget {
  final ApprovalUpLimitItem item;
  final String UserName;

  const ApprovalDetailPage({super.key, required this.item, required this.UserName});

  @override
  State<ApprovalDetailPage> createState() => _ApprovalDetailPageState();
}

class _ApprovalDetailPageState extends State<ApprovalDetailPage> {
  // Bangun status tiap step: 2 = done, 1 = current, 0 = pending
  bool _isSubmitting = false;
  bool _isLoading = true;
  CustomerInformation? custinfor;
  List<Map<String, dynamic>> _dataHistoryCustomer = [];
  List<Map<String, dynamic>> _dataPiutangCustomer = [];
  double TOmzet = 0.0;
  double AOmzet = 0.0;

  List<Map<String, dynamic>> _buildSteps() {
    final raw = <Map<String, dynamic>>[
      {'label': 'SALESMAN', 'value': widget.item.StatusName},
      {'label': 'MANAGER\nAREA', 'value': widget.item.StatusA1},
      {'label': 'FINANCE', 'value': widget.item.StatusA2},
      {'label': 'GM I', 'value': widget.item.StatusA3},
      {'label': 'GM II', 'value': widget.item.StatusA4},
      {'label': 'DIREKTUR', 'value': widget.item.StatusA5},
    ];

    final bool isDraft = (widget.item.StatusName ?? '').toString().toUpperCase() == 'DRAFT';

    bool currentSet = false;

    return raw.asMap().entries.map((entry) {
      final int index = entry.key;
      final Map<String, dynamic> r = entry.value;
      final String value = (r['value'] ?? '').toString().toUpperCase();

      int status;

      if (index == 0) {
        // SALESMAN: DRAFT = current, selain itu = approved
        if (isDraft) {
          status = 1;
          currentSet = true;
        } else {
          status = 2;
        }
      } else if (value == 'A') {
        status = 2; // Approved
      } else if (value == 'R') {
        status = 3; // Rejected
        currentSet = true;
      } else if (!currentSet) {
        status = 1; // Current
        currentSet = true;
      } else {
        status = 0; // Pending
      }

      return {
        'label': r['label'],
        'status': status,
      };
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadHistoryCustomer();
    _loadPiutangCustomer();
  }

  Future<void> _loadHistoryCustomer() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final body = jsonEncode({"CompanyID": "STSJ", "CustomerID": widget.item.CustomerID});
      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseCustomerDetail'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 60));

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final List list = decoded['Data'] ?? [];

      if (list.isNotEmpty) {
        final first = list.first as Map<String, dynamic>;
        final List detail = first['Detail'] ?? [];

        if (!mounted) return;
        setState(() {
          TOmzet = first['TOmzet'];
          AOmzet = first['AOmzet'];
          _dataHistoryCustomer =
              detail.map((e) => Map<String, dynamic>.from(e as Map)).where((d) => (d['Bulan'] ?? '').toString().trim().isNotEmpty).toList();
        });
      }
    } catch (e) {
      debugPrint("error load history: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPiutangCustomer() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final body = jsonEncode({"CompanyID": "STSJ", "CustomerID": widget.item.CustomerID});
      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseCustomerAR'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 60));

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final List list = decoded['Data'] ?? [];

      if (list.isNotEmpty) {
        if (!mounted) return;
        setState(() {
          _dataPiutangCustomer =
              list.map((e) => Map<String, dynamic>.from(e as Map)).where((d) => (d['TransNo'] ?? '').toString().trim().isNotEmpty).toList();
        });
      }
      debugPrint("isi list data piutang customer $_dataPiutangCustomer");
    } catch (e) {
      debugPrint("error load Piutang: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    debugPrint("status name ${widget.item.StatusName}");

    try {
      // debugPrint("Masuk load data gambar dengan no numerator ${_noNumerator}");
      final body = jsonEncode({"CompanyID": "STSJ", "EmployeeID": "", "Filter1": widget.item.CustomerID});
      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseCustomer'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 60));
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final List list = decoded['Data'] ?? [];
      // ambil data yang CustomerID-nya cocok, kalau tidak ada pakai yang pertama
      final Map? data = list.cast<Map?>().firstWhere(
            (e) => e?['CustomerID']?.toString() == widget.item.CustomerID,
            orElse: () => list.isNotEmpty ? list.first as Map : null,
          );
      if (data != null) {
        setState(() {
          custinfor = CustomerInformation(
            KodeCustomer: (data['CustomerID'] ?? '').toString(),
            NamaCustomer: (data['CName'] ?? '').toString(),
            AlamatCustomer: (data['CAddress'] ?? '').toString(),
            NoNPWP: (data['CNPWPNo'] ?? '').toString(),
            NoHpCustomer: (data['CPhoneNo'] ?? '').toString(),
          );
        });
      }
      if (!mounted) return;
    } catch (e) {
      debugPrint("error");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitApproval(String Status) async {
    if (_isSubmitting) return; // cegah klik ganda
    setState(() => _isSubmitting = true);

    try {
      final body = jsonEncode({
        "CompanyID": "STSJ",
        "Numerator": widget.item.NomorNumerator,
        "AppLevel": widget.item.ApprovalLevel,
        "AppStatus": Status,
        "UserID": widget.UserName,
      });
      debugPrint("body $body");

      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/ModifyLNewLimitRequest'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw HttpException('Server error (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final List list = decoded['Data'] ?? [];
      debugPrint("response list $list");

      if (!mounted) return;

      // Ambil messenger dulu supaya snackbar tetap tampil setelah halaman ditutup
      final messenger = ScaffoldMessenger.of(context);

      setState(() => _isSubmitting = false);
      Navigator.pop(context, true); // kembali ke menu sebelumnya

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            Status == 'A' ? 'Pengajuan berhasil disetujui' : 'Pengajuan berhasil ditolak',
          ),
        ),
      );
    } on TimeoutException {
      _gagal('Koneksi timeout. Coba lagi.');
    } on SocketException {
      _gagal('Tidak ada koneksi internet.');
    } on HttpException catch (e) {
      _gagal(e.message);
    } catch (e) {
      debugPrint("error $e");
      _gagal('Terjadi kesalahan: $e');
    }
  }

  void _gagal(String pesan) {
    if (!mounted) return;
    setState(() => _isSubmitting = false); // loading hilang, user tetap di halaman ini
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Cegah user menekan tombol back saat request berjalan
      canPop: !_isSubmitting,
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.blue[900],
              foregroundColor: Colors.white,
              elevation: 0,
              title: const Text('Detail Pengajuan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            body: Column(
              children: [
                ApprovalHeader(item: widget.item),
                ApprovalProgress(steps: _buildSteps()),
                Expanded(
                    child: ApprovalTabs(
                  item: widget.item,
                  _isLoading,
                  custinfor: custinfor,
                  dataHistoryCustomer: _dataHistoryCustomer,
                  dataPiutangCustomer: _dataPiutangCustomer,
                  TOmzet: TOmzet,
                  AOmzet: AOmzet,
                )),
                if (widget.item.ApprovalLevel > 0 && widget.item.StatusName == 'SUBMITTED')
                  ApprovalActions(
                    onTolak: () => _submitApproval('R'),
                    onSetujui: () => _submitApproval('A'),
                  ),
              ],
            ),
          ),

          // Overlay loading: menutupi layar dan memblokir sentuhan
          if (_isSubmitting)
            Positioned.fill(
              child: Material(
                color: Colors.black45,
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Mengirim persetujuan...'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ======================= WIDGET 1: HEADER =======================
class ApprovalHeader extends StatelessWidget {
  final ApprovalUpLimitItem item;
  const ApprovalHeader({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.NomorNumerator, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: _color.withOpacity(0.1),
              //     borderRadius: BorderRadius.circular(20),
              //     border: Border.all(color: _color),
              //   ),
              //   child: Text(_label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _color)),
              // ),
            ],
          ),
          const SizedBox(height: 4),
          Text(item.CName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Salesman : ${item.UserID}', style: const TextStyle(fontSize: 15, color: Colors.black54)),
          const SizedBox(height: 2),
          Text(item.SysDate, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}

// ======================= WIDGET 2: PROGRESS =======================
class ApprovalProgress extends StatelessWidget {
  // status: 0 = pending, 1 = current, 2 = done
  final List<Map<String, dynamic>> steps;
  const ApprovalProgress({super.key, required this.steps});

  static const double _size = 26;

  Widget _circle(int status) {
    final done = status == 2;
    final current = status == 1;
    final rejected = status == 3;

    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done
            ? const Color.fromARGB(255, 14, 122, 23)
            : rejected
                ? Colors.red
                : current
                    ? _orange
                    : Colors.white,
        shape: BoxShape.circle,
        border: (!done && !current && !rejected) ? Border.all(color: Colors.grey.shade300, width: 2) : null,
        boxShadow: current
            ? [
                BoxShadow(
                  color: _orange.withOpacity(0.3),
                  spreadRadius: 4,
                )
              ]
            : null,
      ),
      child: done
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : rejected
              ? const Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.white,
                )
              : current
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
    );
  }

  Widget _line(bool visible, bool active) => Container(height: 2, color: !visible ? Colors.transparent : (active ? _blue : Colors.grey.shade300));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length, (i) {
          final String label = steps[i]['label'];
          final int status = steps[i]['status'];
          final first = i == 0;
          final last = i == steps.length - 1;
          return Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: _size + 8,
                  child: Row(
                    children: [
                      Expanded(child: _line(!first, !first && steps[i - 1]['status'] == 2)),
                      _circle(status),
                      Expanded(child: _line(!last, status == 2)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 26,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      height: 1.3,
                      fontWeight: status == 0 ? FontWeight.w500 : FontWeight.w700,
                      color: status == 0
                          ? Colors.black45
                          : status == 1
                              ? _orange
                              : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ======================= WIDGET 3: TAB =======================
// ignore: must_be_immutable
class ApprovalTabs extends StatelessWidget {
  final ApprovalUpLimitItem item;
  final CustomerInformation? custinfor;
  final List<Map<String, dynamic>> dataHistoryCustomer;
  final List<Map<String, dynamic>> dataPiutangCustomer;
  final double TOmzet;
  final double AOmzet;
  bool isLoading;
  ApprovalTabs(this.isLoading,
      {super.key,
      required this.item,
      required this.custinfor,
      required this.dataHistoryCustomer,
      required this.dataPiutangCustomer,
      required this.TOmzet,
      required this.AOmzet});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // 3 -> 4
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _border)),
            ),
            child: const TabBar(
              labelColor: _blue,
              unselectedLabelColor: Colors.black54,
              indicatorColor: _blue,
              labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              tabs: [
                Tab(text: 'Informasi'),
                Tab(text: 'History'),
                Tab(text: 'Pengajuan'),
                Tab(text: 'Approval'), // baru
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _sectionCard(
                  icon: Icons.person_outline,
                  title: 'INFORMASI PELANGGAN',
                  child: _customerInfo(custinfor, isLoading),
                ),
                _historyCard(),

                _pengajuanCard(item),

                _riwayatTab(),
                // baru
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: _blue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _blue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

// ---------- 1. Informasi pelanggan ----------
  Widget _customerInfo(CustomerInformation? item, bool isloading) {
    final c = custinfor;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (c == null) {
      return const Text(
        'Data pelanggan tidak ditemukan',
        style: TextStyle(fontSize: 12, color: Colors.black54),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: _blue, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  c.NamaCustomer,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _infoRow(Icons.badge_outlined, 'Kode Customer', c.KodeCustomer),
        _infoRow(Icons.phone_outlined, 'No. Telepon', c.NoHpCustomer),
        _infoRow(Icons.receipt_long_outlined, 'NPWP', c.NoNPWP),
        _infoRow(Icons.location_on_outlined, 'Alamat', c.AlamatCustomer),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _blue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pengajuanCard(ApprovalUpLimitItem item) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), // 32 bawah supaya tidak mepet
      child: Column(
        children: [
          _sectionCard(
            icon: Icons.trending_up,
            title: 'PENGAJUAN LIMIT BARU & DISKON',
            child: _pengajuanLimit(item),
          ),
        ],
      ),
    );
  }

  Widget _historyCard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), // 32 bawah supaya tidak mepet
      child: Column(
        children: [
          _sectionCard(
            icon: Icons.history,
            title: 'HISTORI TRANSAKSI PENJUALAN',
            child: _historiTable(true),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            icon: Icons.receipt_long_rounded,
            title: 'HISTORI TRANSAKSI PIUTANG',
            child: _historiTable(false),
          ),
        ],
      ),
    );
  }

// ---------- 2. Histori transaksi ----------
  Widget _historiTable(bool isHistory) {
    const head = TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black54);
    const cell = TextStyle(fontSize: 12);

    Widget c(String text, TextStyle style, {TextAlign align = TextAlign.left}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Text(text, style: style, textAlign: align),
        );

    // Flex untuk histori (pas layar), Fixed untuk piutang (bisa digeser)
    final widths = isHistory
        ? const <int, TableColumnWidth>{
            0: FlexColumnWidth(1.2), // Bulan
            1: FlexColumnWidth(1.5), // Omset
            2: FlexColumnWidth(1.2), // Retur
          }
        : const <int, TableColumnWidth>{
            0: FlexColumnWidth(1.3), // No Nota
            1: FlexColumnWidth(1.2), // Piutang
            2: FlexColumnWidth(1.2), // Jatuh tempo
            3: FlexColumnWidth(1.2), // Tanggal Bayar
            4: FlexColumnWidth(0.6), // OD
          };

    final headers = isHistory
        ? [
            c('Bulan', head),
            c('Omset (Rp)', head, align: TextAlign.right),
            c('Retur (Rp)', head, align: TextAlign.right),
          ]
        : [
            c('No Nota', head, align: TextAlign.center),
            c('Piutang', head, align: TextAlign.center),
            c('Jatuh tempo', head, align: TextAlign.center),
            c('Tanggal Bayar', head, align: TextAlign.center),
            c('OD', head, align: TextAlign.center),
          ];

    final table = Table(
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          ),
          children: headers,
        ),
        if (isHistory)
          ...dataHistoryCustomer.map(
            (e) => TableRow(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              children: [
                c(e['Bulan']!, cell),
                c(rupiah(e['Omzet']), cell, align: TextAlign.right),
                c(rupiah(e['Retur']), cell, align: TextAlign.right),
              ],
            ),
          )
        else
          ...dataPiutangCustomer.map(
            (r) => TableRow(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              children: [
                c(r['TransNo'], cell, align: TextAlign.center), // sesuaikan field
                c(rupiah(r['Amount']), cell, align: TextAlign.center),
                c(r['DueDate'], cell, align: TextAlign.center),
                c(r['ReceiveDate'], cell, align: TextAlign.center),
                c(r['OD'].toString(), cell, align: TextAlign.center),
              ],
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        table,
        if (isHistory) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _statBox('TOTAL OMSET', rupiah(TOmzet))),
              const SizedBox(width: 8),
              Expanded(child: _statBox('RATA-RATA OMZET', rupiah(AOmzet))),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ],
    );
  }

  Widget _statBox(String label, String value, {String? sub}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, color: Colors.black54)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _blue)),
          if (sub != null) Text(sub, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.green)),
        ],
      ),
    );
  }

// ---------- 3. Pengajuan limit & diskon ----------
  Widget _pengajuanLimit(ApprovalUpLimitItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _groupLabel('Credit Limit YGP'),
        _currentVsNew('Limit Saat ini', rupiah(item.CurrentYGPLimit), 'Usulan Limit Baru', rupiah(item.NewYGPLimit)),
        const SizedBox(height: 14),
        _groupLabel('Credit Limit Oli'),
        _currentVsNew('Limit Saat ini', rupiah(item.CurrentOilLimit), 'Usulan Limit Baru', rupiah(item.NewOilLimit)),
        const SizedBox(height: 14),
        _groupLabel('Diskon (%)'),
        _currentVsNew('Diskon Saat ini', item.CurrentBasicDisc.toString(), 'Usulan Diskon Baru', item.NewBasicDisc.toString()),
      ],
    );
  }

  Widget _groupLabel(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Widget _currentVsNew(String l1, String v1, String l2, String v2) {
    Widget box(String label, String value, Color bg) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                const SizedBox(height: 6),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _blue)),
              ],
            ),
          ),
        );

    return Row(
      children: [
        box(l1, v1, const Color(0xFFF3F4F8)),
        const SizedBox(width: 10),
        box(l2, v2, const Color(0xFFE8EEFC)),
      ],
    );
  }

// Helper: taruh di dekat _isApproved. Sesuaikan kalau _isApproved kamu
// membaca nilai selain 'A' (misalnya 'APPROVED').
  bool _isRejected(dynamic v) {
    final s = (v ?? '').toString().toUpperCase();
    return s == 'R' || s == 'REJECTED';
  }

// ---------- Tab Riwayat (timeline) ----------
  Widget _riwayatTab() {
    final raw = <Map<String, dynamic>>[
      {
        'title': 'Diajukan oleh Salesman',
        'subtitle': item.CName,
        'date': item.SysDate,
        'done': item.StatusName != 'DRAFT',
        'rejected': false,
      },
      {
        'title': 'Review Manager Area',
        'subtitle': item.A1UserID,
        'date': item.StatusDateA1,
        'done': _isApproved(item.StatusA1),
        'rejected': _isRejected(item.StatusA1),
      },
      {
        'title': 'Review Finance',
        'subtitle': item.A2UserID,
        'date': item.StatusDateA2,
        'done': _isApproved(item.StatusA2),
        'rejected': _isRejected(item.StatusA2),
      },
      {
        'title': 'Review GM I',
        'subtitle': item.A3UserID,
        'date': item.StatusDateA3,
        'done': _isApproved(item.StatusA3),
        'rejected': _isRejected(item.StatusA3),
      },
      {
        'title': 'Review GM II',
        'subtitle': item.A4UserID,
        'date': item.StatusDateA4,
        'done': _isApproved(item.StatusA4),
        'rejected': _isRejected(item.StatusA4),
      },
      {
        'title': 'Final Review Direktur',
        'subtitle': item.A5UserID,
        'date': item.StatusDateA5,
        'done': _isApproved(item.StatusA5),
        'rejected': _isRejected(item.StatusA5),
      },
    ];

    // status: 3 = ditolak, 2 = selesai, 1 = proses, 0 = menunggu
    bool currentSet = false;
    final steps = <Map<String, dynamic>>[];
    for (final r in raw) {
      int status;
      if (r['rejected'] == true) {
        status = 3;
        // step setelah rejected tidak boleh jadi "Proses"
        currentSet = true;
      } else if (r['done'] == true) {
        status = 2;
      } else if (!currentSet) {
        status = 1;
        currentSet = true;
      } else {
        status = 0;
      }
      steps.add({...r, 'status': status});
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      itemCount: steps.length,
      itemBuilder: (_, i) {
        final s = steps[i];
        final int status = s['status'];
        final bool first = i == 0;
        final bool last = i == steps.length - 1;

        final Color color = status == 3
            ? Colors.red
            : status == 2
                ? _blue
                : (status == 1 ? _orange : Colors.grey.shade400);

        final bool done = s['done'] == true;

        final String subtitle = first
            ? (s['subtitle'] ?? '-')
            : status == 3
                ? 'Ditolak oleh ${s['subtitle']}'
                : (done ? 'Disetujui oleh ${s['subtitle']}' : 'Menunggu');
        final String date = s['date'] ?? '-';

        // badge untuk step selesai / proses / ditolak
        Widget? badge;
        if (status != 0) {
          final String badgeText = status == 3
              ? 'Ditolak'
              : status == 2
                  ? 'Selesai'
                  : 'Proses';
          badge = Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badgeText,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          );
        }

        IconData icon;
        if (status == 3) {
          icon = Icons.close;
        } else if (first) {
          icon = Icons.send;
        } else if (status == 2) {
          icon = Icons.check;
        } else {
          icon = Icons.person;
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      child: Icon(icon, size: 16, color: Colors.white),
                    ),
                    if (!last)
                      Expanded(
                        child: Container(
                          width: 2,
                          // biru kalau selesai, abu-abu kalau lainnya
                          color: status == 2 ? _blue : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: last ? 0 : 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                s['title'],
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          if (badge != null) badge,
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          // teks Rejected dibuat merah
                          color: status == 3 ? Colors.red : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(date, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================= WIDGET 4: TOMBOL =======================
class ApprovalActions extends StatelessWidget {
  final VoidCallback onTolak;
  final VoidCallback onSetujui;
  const ApprovalActions({super.key, required this.onTolak, required this.onSetujui});

  Widget _btn(String text, Color color, VoidCallback onTap) => Expanded(
        child: SizedBox(
          height: 46,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _btn('Tolak', _red, onTolak),
            const SizedBox(width: 12),
            _btn('Setujui', _green, onSetujui),
          ],
        ),
      ),
    );
  }
}
