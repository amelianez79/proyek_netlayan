import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/izin.dart';
import '../../providers/netlayan_store.dart';
import '../../widgets/status_badge.dart';
import 'kartu_izin_digital_screen.dart';

class DetailIzinScreen extends StatelessWidget {
  final IzinModel item;
  final NetlayanStore store;

  const DetailIzinScreen({super.key, required this.item, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Izin: ${item.id}'),
        backgroundColor: const Color(0xFF005B96),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.jenisIzin,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
                ),
                StatusBadge(status: item.statusText),
              ],
            ),
            const Divider(height: 24),

            _buildDetailRow('Nomor Registrasi ID', item.id),
            _buildDetailRow('Nama Pemohon', item.userName),
            _buildDetailRow('Nomor NIK', item.nomorNik),
            _buildDetailRow('Nomor Telepon / WA', item.nomorHp),
            _buildDetailRow('Nama Kapal / Usaha', item.namaKapalAtauUsaha),
            _buildDetailRow('Ukuran / Luas', item.ukuranAtauLuas),
            _buildDetailRow('Alat Tangkap / Jenis Budidaya', item.alatAtauJenisBudidaya),
            _buildDetailRow('Wilayah Pelabuhan / Lokasi', item.wilayahPelabuhan),
            _buildDetailRow('Tanggal Pengajuan', DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(item.tanggalPengajuan)),
            _buildDetailRow('Masa Berlaku S/D', DateFormat('dd MMMM yyyy', 'id_ID').format(item.masaBerlaku)),

            if (item.catatan != null && item.catatan!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Catatan Pemohon:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(item.catatan!),
            ],

            const SizedBox(height: 20),
            const Text('Berkas Lampiran:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ...item.listBerkasPath.map((b) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text(b, style: const TextStyle(fontSize: 14)),
                ],
              ),
            )),

            const SizedBox(height: 24),
            const Text('Timeline Status Verifikasi:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),

            _buildTimelineStep(
              title: 'Pengajuan Dikirim',
              subtitle: 'Data perizinan telah masuk sistem KKP / Dinas Perikanan',
              isCompleted: true,
            ),
            _buildTimelineStep(
              title: 'Verifikasi Dokumen Administrasi',
              subtitle: 'Pemeriksaan NIK, Surat Ukur, dan Syarat Teknis',
              isCompleted: item.status != IzinStatus.menungguVerifikasi,
            ),
            _buildTimelineStep(
              title: 'Pemeriksaan Lapangan / TPI',
              subtitle: 'Inspeksi kesesuaian armada atau kolam budidaya',
              isCompleted: item.status == IzinStatus.disetujui,
            ),
            _buildTimelineStep(
              title: 'Penerbitan Kartu Izin Digital',
              subtitle: 'Sertifikat resmi ber-QR Code untuk verifikasi petugas',
              isCompleted: item.status == IzinStatus.disetujui,
            ),

            const SizedBox(height: 30),
            if (item.status == IzinStatus.disetujui)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KartuIzinDigitalScreen(item: item),
                      ),
                    );
                  },
                  icon: const Icon(Icons.qr_code_2, color: Colors.white),
                  label: const Text('Buka Kartu Izin Digital', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
          ),
          const Text(': ', style: TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({required String title, required String subtitle, required bool isCompleted}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted ? Colors.green : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check : Icons.circle,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              Container(width: 2, height: 30, color: Colors.grey.shade300),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isCompleted ? Colors.black87 : Colors.grey)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
