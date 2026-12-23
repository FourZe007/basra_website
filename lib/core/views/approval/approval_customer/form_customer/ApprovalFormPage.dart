import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:stsj/core/views/approval/approval_customer/browse_customer/ApprovalDashboardItem.dart';

const _blue = Color(0xFF1E5EFF);
const _orange = Color(0xFFFF9800);
const _green = Color(0xFF2E9E5B);
const _red = Color(0xFFE53935);
const _border = Color(0xFFE6E8EE);

String _rupiah(double v) {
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
  final ApprovalItem item;
  final String UserName;

  const ApprovalDetailPage({super.key, required this.item, required this.UserName});

  @override
  State<ApprovalDetailPage> createState() => _ApprovalDetailPageState();
}

class _ApprovalDetailPageState extends State<ApprovalDetailPage> {
  // Bangun status tiap step: 2 = done, 1 = current, 0 = pending
  bool _isSubmitting = false;
  bool _isLoading = true;
  List<Map<String, dynamic>> _buildSteps() {
    final raw = <Map<String, dynamic>>[
      {'label': 'SALESMAN', 'value': widget.item.StatusName},
      {'label': 'MANAGER\nAREA', 'value': widget.item.StatusManagerArea},
      {'label': 'FINANCE', 'value': widget.item.StatusFinance},
      {'label': 'GM I', 'value': widget.item.StatusGM1},
      {'label': 'GM II', 'value': widget.item.StatusGM2},
      {'label': 'DIREKTUR', 'value': widget.item.StatusDirektur},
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
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    debugPrint("status name ${widget.item.StatusName}");

    try {
      // debugPrint("Masuk load data gambar dengan no numerator ${_noNumerator}");
      final body = jsonEncode({"CompanyID": "STSJ", "Numerator": widget.item.NomorNumerator});
      final response = await http
          .post(
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/BrowseNewRequestImage'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 60));
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final List list = decoded['Data'] ?? [];
      if (!mounted) return;

      setState(() {
        for (final data in list) {
          widget.item.FotoKTPBase64 = (data['OwnerIDImage'] ?? '').toString();
          widget.item.FotoNPWPBase64 = (data['OwnerNPWPImage'] ?? '').toString();
          widget.item.FotoTokoBase64 = (data['ShopImage'] ?? '').toString();
        }
      });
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
            Uri.parse('https://wsip.yamaha-jatim.co.id:2448/SIS/CustomerMT/ModifyLNewRequest'),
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
        const SnackBar(content: Text('Pengajuan berhasil disetujui')),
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
                Expanded(child: ApprovalTabs(item: widget.item, _isLoading)),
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
  final ApprovalItem item;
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
          Text(item.NamaToko, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Salesman : ${item.UserIDPengajuan}', style: const TextStyle(fontSize: 15, color: Colors.black54)),
          const SizedBox(height: 2),
          Text(item.TanggalDibuat, style: const TextStyle(fontSize: 12, color: Colors.black54)),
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
  final ApprovalItem item;
  bool isLoading;
  ApprovalTabs(this.isLoading, {super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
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
              tabs: [Tab(text: 'Informasi'), Tab(text: 'Dokumen'), Tab(text: 'Riwayat')],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _infoTab(),
                _dokumenTab(context),
                _riwayatTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Tab Informasi ----------
  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 120, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54))),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
          ],
        ),
      );

  Widget _alamatRow(
    String label,
    String province,
    String district,
    String subDistrict,
    String village,
    String alamat,
  ) {
    String pre(String prefix, String v) => v.trim().isEmpty ? '' : '$prefix ${v.trim()}';

    final value = [
      alamat.trim(),
      pre('Kel.', village),
      pre('Kec.', subDistrict),
      pre('Kab./Kota', district),
      pre('Prov.', province),
    ].where((e) => e.isNotEmpty).join(', ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTab() {
    final metode = item.C_TOP > 0 ? 'CASH (${item.C_TOP} Hari)' : 'CASH';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Informasi Pelanggan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        _row('Nama Pemilik', item.NamaOwner),
        _row('Nama Toko', item.NamaToko),
        _alamatRow('Alamat toko', item.ShopProvince, item.ShopDistrict, item.ShopDistrict, item.ShopVillage, item.AlamatToko),
        _row('No. Telepon', item.NoTelepon),
        _row('NPWP', item.NPWP),
        _row('Target YGP', _rupiah(item.TargetYGP)),
        _row('Target OLI', _rupiah(item.TargetOil)),
        _row('Metode Pembayaran', metode),
        _row('Diskon Baru', '${item.BasicDisc.toStringAsFixed(item.BasicDisc % 1 == 0 ? 0 : 1)}%'),
      ],
    );
  }

  // ---------- Tab Dokumen ----------
  Widget _foto(BuildContext context, String title, String? base64Str) {
    final kosong = base64Str == null || base64Str.isEmpty;

    void _showImagePreview(BuildContext context, String base64Str) {
      Uint8List bytes;
      try {
        final clean = base64Str.contains(',') ? base64Str.split(',').last : base64Str;
        bytes = base64Decode(clean.trim());
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto tidak valid')),
        );
        return;
      }

      showDialog(
        context: context,
        builder: (dialogContext) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: InteractiveViewer(
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => Navigator.pop(dialogContext),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    void _showFotoSheet(BuildContext context, String base64Str) {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (sheetContext) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.visibility),
                title: const Text('Lihat Foto'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showImagePreview(context, base64Str);
                },
              ),
            ],
          ),
        ),
      );
    }

    Widget isi;
    if (isLoading) {
      // Sedang mengambil data
      isi = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(height: 8),
            Text('Memuat foto...', style: TextStyle(color: Colors.black38, fontSize: 12)),
          ],
        ),
      );
    } else if (kosong) {
      isi = Center(
        child: Text('Belum ada foto', style: TextStyle(color: Colors.black38, fontSize: 12)),
      );
    } else {
      isi = Image.memory(
        base64Decode(base64Str),
        fit: BoxFit.cover,
        // Kalau data base64 rusak, tampilkan pesan, bukan crash
        errorBuilder: (_, __, ___) => const Center(
          child: Text('Foto tidak valid', style: TextStyle(color: Colors.black38, fontSize: 12)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6FA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: (isLoading || kosong) ? null : () => _showFotoSheet(context, base64Str),
              child: isi,
            ),
          ),
        ),
      ],
    );
  }

  Widget _dokumenTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _foto(context, 'Foto KTP', item.FotoKTPBase64),
        const SizedBox(height: 16),
        _foto(context, 'Foto NPWP', item.FotoNPWPBase64),
        const SizedBox(height: 16),
        _foto(context, 'Foto Toko', item.FotoTokoBase64),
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
        'subtitle': item.NamaOwner,
        'date': item.TanggalDibuat,
        'done': item.StatusName != 'DRAFT',
        'rejected': false,
      },
      {
        'title': 'Review Manager Area',
        'subtitle': item.A1UserID,
        'date': item.StatusDateA1,
        'done': _isApproved(item.StatusManagerArea),
        'rejected': _isRejected(item.StatusManagerArea),
      },
      {
        'title': 'Review Finance',
        'subtitle': item.A2UserID,
        'date': item.StatusDateA2,
        'done': _isApproved(item.StatusFinance),
        'rejected': _isRejected(item.StatusFinance),
      },
      {
        'title': 'Review GM I',
        'subtitle': item.A3UserID,
        'date': item.StatusDateA3,
        'done': _isApproved(item.StatusGM1),
        'rejected': _isRejected(item.StatusGM1),
      },
      {
        'title': 'Review GM II',
        'subtitle': item.A4UserID,
        'date': item.StatusDateA4,
        'done': _isApproved(item.StatusGM2),
        'rejected': _isRejected(item.StatusGM2),
      },
      {
        'title': 'Final Review Direktur',
        'subtitle': item.A5UserID,
        'date': item.StatusDateA5,
        'done': _isApproved(item.StatusDirektur),
        'rejected': _isRejected(item.StatusDirektur),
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
