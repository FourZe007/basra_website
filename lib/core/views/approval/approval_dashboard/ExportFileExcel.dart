import 'package:flutter/material.dart';

/// Section card: Begin Date | End Date | Jenis Pengajuan | Export
///
/// Saat tombol Export ditekan, [onExport] dipanggil (isi dengan pemanggilan API
/// di halaman pemakai). Tombol otomatis menampilkan loading selama [onExport]
/// berjalan dan dinonaktifkan supaya tidak terkirim berkali-kali.
class FilterExportSection extends StatefulWidget {
  final DateTime? initialBeginDate;
  final DateTime? initialEndDate;
  final String initialJenis;

  /// Dipanggil setiap kali begin date, end date, atau jenis pengajuan berubah.
  final void Function(DateTime? begin, DateTime? end, String jenis)? onChanged;

  /// Dipanggil saat tombol Export ditekan (panggil API di sini).
  /// Lempar exception kalau gagal, pesan error akan ditampilkan di SnackBar.
  final Future<void> Function(DateTime begin, DateTime end, String jenis)? onExport;

  const FilterExportSection({
    super.key,
    this.initialBeginDate,
    this.initialEndDate,
    this.initialJenis = FilterExportSection.customerBaru,
    this.onChanged,
    this.onExport,
  });

  static const String customerBaru = 'Pengajuan Customer Baru';
  static const String upLimit = 'Pengajuan Up Limit';
  static const List<String> opsiJenis = [customerBaru, upLimit];

  @override
  State<FilterExportSection> createState() => _FilterExportSectionState();
}

class _FilterExportSectionState extends State<FilterExportSection> {
  static const Color _biru = Color(0xFF3B6FF5);
  static const Color _hijau = Color(0xFF22A559);
  static const Color _border = Color(0xFFE3E8F0);

  DateTime? _begin;
  DateTime? _end;
  late String _jenis;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _begin = widget.initialBeginDate;
    _end = widget.initialEndDate;
    _jenis = widget.initialJenis;
  }

  String _fmt(DateTime? d) {
    if (d == null) return 'Pilih tanggal';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  void _notify() => widget.onChanged?.call(_begin, _end, _jenis);

  void _snack(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _pilihTanggal({required bool isBegin}) async {
    final now = DateTime.now();
    final initial = (isBegin ? _begin : _end) ?? now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;

    setState(() {
      if (isBegin) {
        _begin = picked;
        // end date tidak boleh lebih kecil dari begin date
        if (_end != null && _end!.isBefore(picked)) _end = picked;
      } else {
        _end = picked;
        // begin date tidak boleh lebih besar dari end date
        if (_begin != null && _begin!.isAfter(picked)) _begin = picked;
      }
    });
    _notify();
  }

  Future<void> _export() async {
    if (_isExporting) return;

    if (_begin == null || _end == null) {
      _snack('Pilih Begin Date dan End Date terlebih dahulu');
      return;
    }

    setState(() => _isExporting = true);
    try {
      await widget.onExport?.call(_begin!, _end!, _jenis);
    } catch (e) {
      _snack('Export gagal: $e');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  InputDecoration _dekorasi(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _biru),
      ),
    );
  }

  Widget _fieldTanggal({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: InputDecorator(
        decoration: _dekorasi(label),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, size: 14, color: _biru),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _fmt(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: value == null ? Colors.grey : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownJenis() {
    return InputDecorator(
      decoration: _dekorasi('Jenis Pengajuan'),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _jenis,
          isDense: true,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: _biru),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _biru,
          ),
          items: FilterExportSection.opsiJenis
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() => _jenis = v);
            _notify();
          },
        ),
      ),
    );
  }

  Widget _tombolExport() {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: _isExporting ? null : _export,
        icon: _isExporting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.download_rounded, size: 18),
        label: Text(
          _isExporting ? 'Memproses...' : 'Export',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _hijau,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _hijau.withOpacity(0.6),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ), // pakai cardDecoration yang sudah ada di project
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 600;

          final beginField = _fieldTanggal(
            label: 'Begin Date',
            value: _begin,
            onTap: () => _pilihTanggal(isBegin: true),
          );
          final endField = _fieldTanggal(
            label: 'End Date',
            value: _end,
            onTap: () => _pilihTanggal(isBegin: false),
          );

          // Layar sempit (HP): ditumpuk supaya tidak overflow
          if (compact) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: beginField),
                    const SizedBox(width: 8),
                    Expanded(child: endField),
                  ],
                ),
                const SizedBox(height: 10),
                _dropdownJenis(),
                const SizedBox(height: 10),
                _tombolExport(),
              ],
            );
          }

          // Layar lebar (tablet/web): satu Row berisi 4 bagian
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 3, child: beginField),
              const SizedBox(width: 8),
              Expanded(flex: 3, child: endField),
              const SizedBox(width: 8),
              Expanded(flex: 4, child: _dropdownJenis()),
              const SizedBox(width: 8),
              _tombolExport(),
            ],
          );
        },
      ),
    );
  }
}
