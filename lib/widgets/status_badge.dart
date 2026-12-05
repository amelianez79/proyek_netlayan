import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label = status;

    final lower = status.toLowerCase();

    if (lower.contains('menunggu') && lower.contains('verifikasi')) {
      bgColor = Colors.orange.shade100;
      textColor = Colors.orange.shade800;
      label = 'Menunggu Verifikasi';
    } else if (lower.contains('revisi')) {
      bgColor = Colors.amber.shade100;
      textColor = Colors.amber.shade900;
      label = 'Revisi Berkas';
    } else if (lower.contains('disetujui') || lower.contains('aktif')) {
      bgColor = Colors.green.shade100;
      textColor = Colors.green.shade800;
      label = 'Disetujui / Aktif';
    } else if (lower.contains('ditolak')) {
      bgColor = Colors.red.shade100;
      textColor = Colors.red.shade800;
      label = 'Ditolak';
    } else if (lower.contains('terkirim')) {
      bgColor = Colors.green.shade100;
      textColor = Colors.green.shade800;
      label = 'Terkirim (Online)';
    } else if (lower.contains('sinkron') || lower.contains('offline')) {
      bgColor = Colors.blue.shade100;
      textColor = Colors.blue.shade800;
      label = 'Menunggu Sinkron (Offline)';
    } else {
      bgColor = Colors.grey.shade200;
      textColor = Colors.grey.shade800;
      label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
