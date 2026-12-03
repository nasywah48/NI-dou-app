import 'package:flutter/material.dart';

enum ReportCategory {
  kerusakan('Kerusakan', Icons.build_outlined),
  kebersihan('Kebersihan', Icons.auto_awesome_outlined),
  keamanan('Keamanan', Icons.shield_outlined),
  fasilitas('Fasilitas', Icons.grid_view_rounded),
  saran('Saran', Icons.chat_bubble_outline),
  lainnya('Lainnya', Icons.more_horiz);

  const ReportCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum ReportStatus {
  sent('Dikirim'),
  read('Dibaca Oleh Admin'),
  repairing('Sedang Diperbaiki'),
  done('Selesai');

  const ReportStatus(this.label);
  final String label;
}

class Report {
  const Report({
    required this.id,
    required this.facilityName,
    required this.category,
    required this.description,
    required this.createdAt,
    required this.status,
    required this.times,
  });
  final String id, facilityName, description;
  final ReportCategory category;
  final DateTime createdAt;
  final ReportStatus status;
  final Map<ReportStatus, DateTime> times;
}