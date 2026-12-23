import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stsj/ganti-koordinat/models/koordinat.dart';
import 'package:stsj/ganti-koordinat/services/koordinat_service.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

/// A Customer ID search bar, then the store found: its details with the two
/// coordinate fields, followed by the salesman visits.
class KoordinatList extends StatefulWidget {
  const KoordinatList({super.key, this.service = const KoordinatService()});

  final KoordinatService service;

  @override
  State<KoordinatList> createState() => _KoordinatListState();
}

/// The edit state of one location. Owned by the list so typed values survive
/// their card scrolling out of view.
class _Row {
  _Row(this.saved)
      : latitude =
            TextEditingController(text: saved.latitude?.toString() ?? ''),
        longitude =
            TextEditingController(text: saved.longitude?.toString() ?? '');

  Koordinat saved;
  final TextEditingController latitude;
  final TextEditingController longitude;
  bool isSaving = false;

  static double? _parse(String text, double limit) {
    final value = double.tryParse(text.trim());
    return value != null && value.abs() <= limit ? value : null;
  }

  double? get newLatitude => _parse(latitude.text, 90);
  double? get newLongitude => _parse(longitude.text, 180);

  bool get canSave =>
      !isSaving &&
      newLatitude != null &&
      newLongitude != null &&
      (newLatitude != saved.latitude || newLongitude != saved.longitude);

  void dispose() {
    latitude.dispose();
    longitude.dispose();
  }
}

const _headingStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);
const _detailStyle = TextStyle(fontSize: 11, color: AppColors.textSecondary);

class _KoordinatListState extends State<KoordinatList> {
  final TextEditingController _search = TextEditingController();
  _Row? _row;

  /// The Customer ID of the last search. Empty before the first one.
  String _searched = '';
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void dispose() {
    _search.dispose();
    _row?.dispose();
    super.dispose();
  }

  Future<void> _load(String input) async {
    final customerId = input.trim().toUpperCase();
    if (customerId.isEmpty || _isLoading) return;

    _row?.dispose();
    setState(() {
      _row = null;
      _searched = customerId;
      _isLoading = true;
      _hasError = false;
    });

    try {
      final store = await widget.service.fetch(customerId);
      if (!mounted) return;
      setState(() {
        _row = store == null ? null : _Row(store);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Ganti Koordinat load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _save(_Row row) async {
    final updated = row.saved.moveTo(row.newLatitude!, row.newLongitude!);
    setState(() => row.isSaving = true);

    var message = 'Koordinat ${updated.name} disimpan.';
    try {
      final stored = await widget.service.save(updated);
      row.saved = stored;
      // The row is disposed if another store was searched in the meantime.
      if (mounted && row == _row) {
        row.latitude.text = '${stored.latitude}';
        row.longitude.text = '${stored.longitude}';
      }
    } catch (e) {
      debugPrint('Ganti Koordinat save error: $e');
      message = e is UnverifiedSaveException
          ? 'Koordinat ${updated.name} belum dapat dipastikan tersimpan. '
              'Cari ulang toko untuk memeriksa.'
          : 'Gagal menyimpan koordinat ${updated.name}.';
    }

    if (!mounted) return;
    setState(() => row.isSaving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: _buildSearchBar(),
        ),
        Expanded(child: _buildResult()),
      ],
    );
  }

  Widget _buildResult() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentYellow),
      );
    }

    if (_hasError) {
      return Center(
        child: TextButton.icon(
          onPressed: () => _load(_searched),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Gagal memuat data. Coba lagi'),
        ),
      );
    }

    final row = _row;
    if (row == null) {
      return Center(
        child: Text(
          _searched.isEmpty
              ? 'Masukkan Customer ID untuk mencari toko.'
              : 'Toko $_searched tidak ditemukan.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _buildCard(row),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      key: const Key('searchStore'),
      controller: _search,
      onSubmitted: _load,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Customer ID, contoh: R0000001',
        prefixIcon: const Icon(Icons.storefront_outlined),
        suffixIcon: IconButton(
          tooltip: 'Cari',
          icon: const Icon(Icons.search_rounded),
          onPressed: () => _load(_search.text),
        ),
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildCard(_Row row) {
    return Container(
      key: ValueKey(row.saved.id),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final store = row.saved;
          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row.saved.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${store.id} • ${store.address}',
                style: _detailStyle,
              ),
              // The API can repeat the full address as the city.
              if (store.city.isNotEmpty && store.city != store.address)
                Text(store.city, style: _detailStyle),
              _buildMapLink(store.mapUrl),
            ],
          );
          final latitude = _buildField(
            label: 'Latitude',
            controller: row.latitude,
            readOnly: row.isSaving,
            isValid: row.newLatitude != null,
          );
          final longitude = _buildField(
            label: 'Longitude',
            controller: row.longitude,
            readOnly: row.isSaving,
            isValid: row.newLongitude != null,
          );
          final button = FilledButton(
            onPressed: row.canSave ? () => _save(row) : null,
            child: Text(row.isSaving ? 'Menyimpan...' : 'Simpan'),
          );

          final isNarrow = constraints.maxWidth < 700;
          final Widget details;
          if (isNarrow) {
            details = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                info,
                const SizedBox(height: 12),
                latitude,
                const SizedBox(height: 8),
                longitude,
                const SizedBox(height: 12),
                button,
              ],
            );
          } else {
            details = Row(
              children: [
                Expanded(flex: 3, child: info),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: latitude),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: longitude),
                const SizedBox(width: 12),
                button,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              details,
              const Divider(height: 24, color: AppColors.border),
              Text(
                'Kunjungan Salesman (${store.visits.length})',
                style: _headingStyle,
              ),
              if (store.visits.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Belum ada kunjungan.', style: _detailStyle),
                ),
              for (final visit in store.visits) _buildVisit(visit, isNarrow),
            ],
          );
        },
      ),
    );
  }

  Widget _buildVisit(KunjunganSales visit, bool isNarrow) {
    String orDash(String value) => value.isEmpty ? '-' : value;

    final salesman = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(visit.name, style: _headingStyle),
        Text(visit.employeeId, style: _detailStyle),
      ],
    );
    final time = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(orDash(visit.date), style: _detailStyle),
        Text(
          'Check in ${orDash(visit.checkIn)} • '
          'Check out ${orDash(visit.checkOut)}',
          style: _detailStyle,
        ),
      ],
    );
    final location = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${visit.latitude ?? '-'}, ${visit.longitude ?? '-'}',
          style: _detailStyle,
        ),
        _buildMapLink(visit.mapUrl),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [salesman, time, location],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: salesman),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: time),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: location),
              ],
            ),
    );
  }

  Widget _buildMapLink(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return const SizedBox.shrink();

    return TextButton.icon(
      onPressed: () => launchUrl(uri, mode: LaunchMode.externalApplication),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        foregroundColor: AppColors.accentYellow,
        textStyle: const TextStyle(fontSize: 11),
      ),
      icon: const Icon(Icons.map_outlined, size: 14),
      label: const Text('Buka Google Maps'),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required bool isValid,
    required bool readOnly,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onChanged: (_) => setState(() {}),
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
      ],
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        errorText: isValid ? null : '$label tidak valid',
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
