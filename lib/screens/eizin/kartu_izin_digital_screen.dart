import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/izin.dart';

class KartuIzinDigitalScreen extends StatelessWidget {
  final IzinModel item;

  const KartuIzinDigitalScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final isExpired = item.masaBerlaku.isBefore(DateTime.now());
    final daysLeft = item.masaBerlaku.difference(DateTime.now()).inDays;

    return Scaffold(
      backgroundColor: const Color(0xFF003366),
      appBar: AppBar(
        title: const Text('Kartu Izin Digital (e-Izin)'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isExpired || daysLeft < 30)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isExpired ? Colors.red.shade800 : Colors.orange.shade800,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isExpired
                              ? 'PERINGATAN: Masa berlaku izin ini telah HABIS! Segera lakukan perpanjangan.'
                              : 'PERHATIAN: Masa berlaku izin akan habis dalam $daysLeft hari lagi.',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              // Digital ID Card Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF005B96), Color(0xFF0083B0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black38,
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.verified, color: Colors.amber, size: 28),
                            SizedBox(width: 8),
                            Text(
                              'REPUBLIK INDONESIA\nKEMENTERIAN KKP',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'AKTIF RESMI',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      item.jenisIzin,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No. Reg: ${item.id}',
                      style: const TextStyle(color: Colors.amberAccent, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const Divider(height: 30, color: Colors.white30),

                    // Card Details
                    _buildCardRow('Nama Pemohon', item.userName),
                    _buildCardRow('Nomor NIK', item.nomorNik),
                    _buildCardRow('Kapal / Usaha', item.namaKapalAtauUsaha),
                    _buildCardRow('Spesifikasi', '${item.ukuranAtauLuas} | ${item.alatAtauJenisBudidaya}'),
                    _buildCardRow('Wilayah / TPI', item.wilayahPelabuhan),
                    _buildCardRow('Masa Berlaku', DateFormat('dd MMM yyyy', 'id_ID').format(item.masaBerlaku)),

                    const SizedBox(height: 24),

                    // QR Code
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(
                        data: 'NETLAYAN-IZIN:${item.id}:${item.nomorNik}:${item.namaKapalAtauUsaha}',
                        version: QrVersions.auto,
                        size: 160.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pindai QR untuk verifikasi keaslian oleh Petugas TPI / Syahbandar',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  _showFullscreenQr(context, item);
                },
                icon: const Icon(Icons.fullscreen),
                label: const Text('Tampilkan ke Petugas (Fullscreen QR)', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showFullscreenQr(BuildContext context, IzinModel item) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'QR Code Verifikasi Resmi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
              ),
              const SizedBox(height: 10),
              Text(item.namaKapalAtauUsaha, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('ID: ${item.id}', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              QrImageView(
                data: 'NETLAYAN-IZIN:${item.id}:${item.nomorNik}:${item.namaKapalAtauUsaha}',
                version: QrVersions.auto,
                size: 240.0,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005B96)),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
