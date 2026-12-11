import 'package:flutter/material.dart';
import 'package:stsj/core/views/approval/approval_dashboard/ApprovalItemDashboard.dart';
import 'package:stsj/core/views/approval/approval_up_limit/browse_up_limit/ApprovalUpLimitItem.dart';
import 'package:stsj/core/views/approval/approval_up_limit/browse_up_limit/WidgetApprovalUpLimitCard.dart';

class ApprovalLimitDashboardSection extends StatefulWidget {
  final List<ApprovalUpLimitItem>? items; // nullable
  final VoidCallback? onLihatSemua;
  final ValueChanged<ApprovalUpLimitItem>? onItemTap;
  final int levelAkses;

  const ApprovalLimitDashboardSection(
      {super.key,
      this.items, // tidak wajib lagi
      this.onLihatSemua,
      this.onItemTap,
      required this.levelAkses});

  @override
  State<ApprovalLimitDashboardSection> createState() => _ApprovalLimitDashboardSectionState();
}

class _ApprovalLimitDashboardSectionState extends State<ApprovalLimitDashboardSection> {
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
                'Approval Up Limit Customer',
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
              ApprovalUpLimitCard(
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
// /// Tile satu baris pengajuan
// class PengajuanTile extends StatefulWidget {
//   final PengajuanItemDashboard item;
//   final VoidCallback? onTap;

//   const PengajuanTile({super.key, required this.item, this.onTap});

//   @override
//   State<PengajuanTile> createState() => _PengajuanTileState();
// }

// class _PengajuanTileState extends State<PengajuanTile> {
//   /// Mengembalikan [background, teks] sesuai status
//   List<Color> get _warnaStatus {
//     switch (widget.item.status) {
//       case 'Disetujui':
//         return const [Color(0xFFD9F5E3), Color(0xFF1E8E4E)];
//       case 'Ditolak':
//         return const [Color(0xFFFFE1E2), Color(0xFFD13438)];
//       default: // Menunggu
//         return const [Color(0xFFFFEBC7), Color(0xFFD97706)];
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bg = _warnaStatus[0];
//     final fg = _warnaStatus[1];

//     return InkWell(
//       onTap: widget.onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFFE8EBF2)),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     widget.item.kode,
//                     style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     widget.item.nama,
//                     style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: bg,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 widget.item.status,
//                 style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
