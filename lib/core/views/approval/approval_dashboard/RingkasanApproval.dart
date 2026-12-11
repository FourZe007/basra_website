import 'package:flutter/material.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ApprovalItemDashboard.dart';

/// =====================================================
/// WIDGET 1: RINGKASAN PENGAJUAN
/// =====================================================
class RingkasanApprovalSection extends StatefulWidget {
  final String filter;
  final int all;
  final int pending;
  final int approved;
  final int ditolak;
  final ValueChanged<String> onFilterChanged;

  const RingkasanApprovalSection({
    super.key,
    required this.filter,
    required this.all,
    required this.pending,
    required this.approved,
    required this.ditolak,
    required this.onFilterChanged,
  });

  @override
  State<RingkasanApprovalSection> createState() => _RingkasanApprovalSectionState();
}

class _RingkasanApprovalSectionState extends State<RingkasanApprovalSection> {
  static const _opsiFilter = [
    'Semua Pengajuan',
    'Approval Customer Baru',
    'Approval Up Limit Customer',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // ikut lebar parent
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // lebar yang tersedia di dalam card (setelah padding)
          final compact = constraints.maxWidth < 300;

          final judul = const Text(
            'Ringkasan Approval',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          );

          final dropdown = DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: widget.filter,
              isDense: true,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: Color(0xFF3B6FF5),
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3B6FF5),
              ),
              selectedItemBuilder: (_) => _opsiFilter
                  .map((e) => Align(
                        alignment: compact ? Alignment.centerLeft : Alignment.centerRight,
                        child: Text(
                          e,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              items: _opsiFilter
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) widget.onFilterChanged(v);
              },
            ),
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Row jika cukup lebar, ditumpuk jika sempit
              if (compact) ...[
                judul,
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: dropdown),
              ] else
                Row(
                  children: [
                    Expanded(flex: 4, child: judul),
                    const SizedBox(width: 8),
                    Expanded(flex: 5, child: dropdown),
                  ],
                ),
              const SizedBox(height: 14),

              // Tile statistik: tanpa `stretch`, tiap tile Expanded
              Row(
                children: [
                  StatTile(
                    icon: Icons.send_rounded,
                    color: const Color(0xFF3B6FF5),
                    bg: const Color(0xFFEAF0FF),
                    jumlah: widget.all,
                    label: 'ALL',
                  ),
                  const SizedBox(width: 8),
                  StatTile(
                    icon: Icons.access_time_rounded,
                    color: const Color(0xFFF59E0B),
                    bg: const Color(0xFFFFF4DD),
                    jumlah: widget.pending,
                    label: 'PENDING',
                  ),
                  const SizedBox(width: 8),
                  StatTile(
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF22A559),
                    bg: const Color(0xFFE5F7EC),
                    jumlah: widget.approved,
                    label: 'Approved',
                  ),
                  const SizedBox(width: 8),
                  StatTile(
                    icon: Icons.cancel_outlined,
                    color: const Color(0xFFE5484D),
                    bg: const Color(0xFFFFE9EA),
                    jumlah: widget.ditolak,
                    label: 'Rejected',
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tile statistik (Draft / Submitted / Approved / Ditolak)
class StatTile extends StatefulWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final int jumlah;
  final String label;

  const StatTile({
    super.key,
    required this.icon,
    required this.color,
    required this.bg,
    required this.jumlah,
    required this.label,
  });

  @override
  State<StatTile> createState() => _StatTileState();
}

class _StatTileState extends State<StatTile> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: widget.bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.icon, color: widget.color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.jumlah}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              widget.label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }
}
