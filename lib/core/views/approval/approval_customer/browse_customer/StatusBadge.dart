import 'package:flutter/material.dart';

class StatusStyle {
  final Color background; // warna container card
  final Color border; // border card
  final Color badge; // warna badge
  const StatusStyle(this.background, this.border, this.badge);

  static StatusStyle fromStatus(String status, [String? getStatusApproval]) {
    // Tentukan status efektif
    String effective = status.toUpperCase().trim();

    if (effective != 'DRAFT') {
      switch (getStatusApproval?.toUpperCase().trim()) {
        case 'P':
          if (status != 'REJECTED') {
            effective = 'SUBMITTED';
          } else {
            effective = 'REJECTED';
          }

          break;
        case 'A':
          effective = 'APPROVED';
          break;
        case 'R':
          effective = 'REJECTED';
          break;
      }
    }

    switch (effective) {
      case 'DRAFT':
        return const StatusStyle(
          Color(0xFFD6E6FF), // background biru
          Color(0xFF9BBFF5), // border
          Color(0xFF2563EB), // badge
        );
      case 'SUBMITTED':
        return const StatusStyle(
          Color(0xFFFFEFC7), // background kuning-oranye
          Color(0xFFF5D283), // border
          Color(0xFFE8890C), // badge
        );
      case 'APPROVED':
        return const StatusStyle(
          Color(0xFFD1F5DC), // background hijau
          Color(0xFF8FD8A9), // border
          Color(0xFF15803D), // badge
        );
      case 'REJECTED':
        return const StatusStyle(
          Color(0xFFFDE2E2), // background merah muda
          Color(0xFFF7B4B4), // border
          Color(0xFFDC2626), // badge
        );
      default:
        return const StatusStyle(
            Color(0xFFF3F4F6), Color(0xFFE5E7EB), Color(0xFF6B7280));
    }
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  final String? getStatusbyLevel;
  const StatusBadge(
      {super.key, required this.status, required this.getStatusbyLevel});

  String get _label {
    final s = status.toUpperCase();
    return s == 'SUBMITTED' ? 'PENDING' : s;
  }

  @override
  Widget build(BuildContext context) {
    final style = StatusStyle.fromStatus(status, getStatusbyLevel);

    final currentStatus = {
          'A': 'APPROVED',
          'R': 'REJECTED',
          'P': 'PENDING',
        }[getStatusbyLevel] ??
        '';

    debugPrint("get status by LEVEL $getStatusbyLevel");

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: style.badge,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        currentStatus,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
