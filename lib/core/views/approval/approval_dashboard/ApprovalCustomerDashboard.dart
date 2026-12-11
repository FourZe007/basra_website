import 'package:flutter/material.dart';

import 'package:stsj/core/views/approval/approval_customer/browse_customer/ApprovalDashboardItem.dart';
import 'package:stsj/core/views/approval/approval_customer/browse_customer/WidgetApprovalCustomerCard.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ApprovalItemDashboard.dart';

/// =====================================================
/// WIDGET 2: PENGAJUAN TERBARU
/// =====================================================
class ApprovalCustomerSection extends StatefulWidget {
  final List<ApprovalItem>? items; // nullable
  final VoidCallback? onLihatSemua;
  final int levelAkses;
  final ValueChanged<ApprovalItem>? onItemTap;

  const ApprovalCustomerSection(
      {super.key,
      this.items, // tidak wajib lagi
      this.onLihatSemua,
      this.onItemTap,
      required this.levelAkses});

  @override
  State<ApprovalCustomerSection> createState() => _ApprovalCustomerSectionState();
}

class _ApprovalCustomerSectionState extends State<ApprovalCustomerSection> {
  @override
  Widget build(BuildContext context) {
    final shownItems = (widget.items ?? []).take(2).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Approval Customer Baru',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: widget.onLihatSemua,
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3B6FF5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (shownItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada data yang ditemukan',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                ),
              ),
            )
          else
            for (var i = 0; i < shownItems.length; i++) ...[
              ApprovalCard(
                item: shownItems[i],
                levelAccess: widget.levelAkses,
                onTap: () => widget.onItemTap?.call(shownItems[i]),
              ),
              if (i < shownItems.length - 1) const Divider(height: 24, thickness: 4, color: Color(0xFFE8EBF2)),
            ],
        ],
      ),
    );
  }
}
