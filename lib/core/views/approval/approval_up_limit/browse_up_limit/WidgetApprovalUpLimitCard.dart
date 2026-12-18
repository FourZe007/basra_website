import 'package:flutter/material.dart';
import 'ApprovalUpLimitItem.dart';
import 'StatusBadge.dart';

class ApprovalUpLimitCard extends StatefulWidget {
  final ApprovalUpLimitItem item;
  final VoidCallback? onTap;
  final int levelAccess;

  const ApprovalUpLimitCard({required this.item, required this.levelAccess, this.onTap, super.key});

  @override
  State<ApprovalUpLimitCard> createState() => _ApprovalUpLimitCardState();
}

class _ApprovalUpLimitCardState extends State<ApprovalUpLimitCard> {
  bool _pressed = false;

  void _setPressed(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    String? _getStatusByLevel(ApprovalUpLimitItem item, int levelAkses) {
      switch (levelAkses) {
        case 1:
          return item.StatusA1;
        case 2:
          return item.StatusA2;
        case 3:
          return item.StatusA3;
        case 4:
          return item.StatusA4;
        case 5:
          return item.StatusA5;
        default:
          return null; // level tidak dikenal / tidak punya akses
      }
    }

    final getStatuslevelApproval = _getStatusByLevel(item, widget.levelAccess);

    final style = StatusStyle.fromStatus(item.StatusName, getStatuslevelApproval);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Material(
        color: style.background,
        elevation: 1.5,
        shadowColor: const Color.fromRGBO(0, 0, 0, 0.122),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: style.border, width: 0.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.NomorNumerator, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    StatusBadge(status: item.StatusName, getStatusbyLevel: _getStatusByLevel(widget.item, widget.levelAccess)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(item.CName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _info('Nama Owner', item.CustomerID)),
                    Expanded(child: _info('Tanggal Diajukan', item.SubmitDate)),
                    const Icon(Icons.chevron_right, color: Colors.black45),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
