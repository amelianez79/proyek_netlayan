import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/izin.dart';
import '../../models/netlayan_models.dart';
import '../../providers/netlayan_store.dart';
import '../../services/izin_service.dart';
import '../../widgets/status_badge.dart';
import 'detail_izin_screen.dart';
import 'form_izin_screen.dart';
import 'kartu_izin_digital_screen.dart';

class DaftarIzinScreen extends StatefulWidget {
  final NetlayanStore store;

  const DaftarIzinScreen({super.key, required this.store});

  @override
  State<DaftarIzinScreen> createState() => _DaftarIzinScreenState();
}

class _DaftarIzinScreenState extends State<DaftarIzinScreen> {
  List<IzinModel> _izins = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = widget.store.currentUser;
    if (user != null) {
      // If kementerian, show all. Otherwise show user's izins.
      if (user.role == UserRole.kementerianPerdagangan || user.role == UserRole.petugasTpi) {
        _izins = await IzinService.getAllIzins();
      } else {
        _izins = await IzinService.getIzinsForUser(user.id);
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser;
    final isOfficial = user?.role == UserRole.kementerianPerdagangan || user?.role == UserRole.petugasTpi;

    return Scaffold(
      appBar: AppBar(
        title: const Text('e-Izin (Perizinan Digital)'),
        backgroundColor: const Color(0xFF005B96),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularIndicator())
          : _izins.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.description_outlined, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada pengajuan izin.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005B96)),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormIzinScreen(store: widget.store),
                            ),
                          );
                          _loadData();
                        },
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text('Ajukan Izin Baru', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _izins.length,
                  itemBuilder: (context, index) {
                    final item = _izins[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item.id,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF005B96),
                                  ),
                                ),
                                StatusBadge(status: item.statusText),
                              ],
                            ),
                            const Divider(height: 20),
                            Text(
                              item.jenisIzin,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.anchor, size: 16, color: Colors.grey),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${item.namaKapalAtauUsaha} (${item.wilayahPelabuhan})',
                                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text(
                                  'Diajukan: ${DateFormat('dd MMM yyyy', 'id_ID').format(item.tanggalPengajuan)}',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                ),
                              ],
                            ),
                            if (item.status == IzinStatus.revisiBerkas && item.catatanRevisi != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.amber.shade300),
                                ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Catatan Revisi dari Petugas:',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.amber),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.catatanRevisi!,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(height: 6),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber.shade800,
                                      minimumSize: const Size(double.infinity, 32),
                                    ),
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => FormIzinScreen(store: widget.store, editItem: item),
                                        ),
                                      );
                                      _loadData();
                                    },
                                    icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                                    label: const Text('Perbaiki & Ajukan Ulang', style: TextStyle(fontSize: 12, color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailIzinScreen(item: item, store: widget.store),
                                      ),
                                    );
                                  },
                                  child: const Text('Detail Status'),
                                ),
                                if (item.status == IzinStatus.disetujui) ...[
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => KartuIzinDigitalScreen(item: item),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.qr_code, size: 16, color: Colors.white),
                                    label: const Text('Kartu Digital', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                                if (isOfficial && item.status == IzinStatus.menungguVerifikasi) ...[
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                                    onPressed: () async {
                                      await IzinService.updateIzinStatus(item.id, IzinStatus.disetujui);
                                      _loadData();
                                    },
                                    child: const Text('Setujui', style: TextStyle(color: Colors.white)),
                                  ),
                                  const SizedBox(width: 6),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
                                    onPressed: () async {
                                      await IzinService.updateIzinStatus(
                                        item.id,
                                        IzinStatus.revisiBerkas,
                                        catatanRevisi: 'Dokumen pendukung kurang jelas. Mohon unggah ulang.',
                                      );
                                      _loadData();
                                    },
                                    child: const Text('Revisi', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: (!isOfficial)
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF005B96),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormIzinScreen(store: widget.store),
                  ),
                );
                _loadData();
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Ajukan Izin', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
}

class CircularIndicator extends StatelessWidget {
  const CircularIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
