import 'package:flutter/material.dart';

/// ===== Model sederhana =====
class ApprovalItemDashboard {
  final String kode;
  final String nama;
  final String status; // 'Menunggu' | 'Disetujui' | 'Ditolak'

  const ApprovalItemDashboard({
    required this.kode,
    required this.nama,
    required this.status,
  });
}

/// Dekorasi card dipakai bersama oleh kedua section
final BoxDecoration cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: const Color(0xFFE8EBF2)),
);
