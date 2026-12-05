import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/logbook.dart';
import '../../models/netlayan_models.dart';
import '../../providers/netlayan_store.dart';
import '../../services/logbook_service.dart';
import '../../widgets/status_badge.dart';
import 'form_logbook_screen.dart';

class DaftarLogbookScreen extends StatefulWidget {
  final NetlayanStore store;

  const DaftarLogbookScreen({super.key, required this.store});

  @override
  State<DaftarLogbookScreen> createState() => _DaftarLogbookScreenState();
}

class _DaftarLogbookScreenState extends State<DaftarLogbookScreen> {
  List<LogbookItem> _logbooks = [];
  bool _isLoading = true;
  int? _selectedMonth; // null = Semua Bulan
  double _totalCatchKg = 0;
  int _totalTrips = 0;
  double _quotaProgress = 0;
  List<MapEntry<String, double>> _topFish = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = widget.store.currentUser;
    if (user != null) {
      if (user.role == UserRole.kementerianPerdagangan || user.role == UserRole.petugasTpi) {
        _logbooks = await LogbookService.getAllLogbooks();
      } else {
        _logbooks = await LogbookService.getLogbooksForUser(user.id);
      }
      _totalCatchKg = await LogbookService.getTotalCatchKg(userId: user.id, month: _selectedMonth);
      _totalTrips = await LogbookService.getTotalTrips(userId: user.id, month: _selectedMonth);
      _quotaProgress = await LogbookService.getQuotaProgress(userId: user.id);
      _topFish = await LogbookService.getTopFish(userId: user.id);
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _syncOffline() async {
    await LogbookService.syncOfflineQueue();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sinkronisasi offline berhasil! Semua logbook terkirim ke server KKP.')),
    );
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final hasPendingOffline = _logbooks.any((element) => element.statusSync == 'menungguSinkron');

    return Scaffold(
      appBar: AppBar(
        title: const Text('e-Logbook (Laporan Tangkapan)'),
        backgroundColor: const Color(0xFF005B96),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sinkronisasi Data Offline',
            onPressed: _syncOffline,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Offline Sync Indicator Banner
                  if (hasPendingOffline)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_off, color: Colors.blue),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Ada laporan tersimpan secara offline. Tekan tombol sinkronisasi untuk mengirim.',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size(60, 30)),
                          onPressed: _syncOffline,
                            child: const Text('Sinkron', style: TextStyle(fontSize: 12, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),

                  // Quota Progress Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF005B96), Color(0xFF0083B0)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Kuota Tangkapan Tahunan (KKP)',
                              style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${(_quotaProgress * 100).toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: _quotaProgress >= 1.0
                                    ? Colors.redAccent
                                    : _quotaProgress >= 0.8
                                        ? Colors.amberAccent
                                        : Colors.greenAccent,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _quotaProgress > 1.0 ? 1.0 : _quotaProgress,
                            minHeight: 10,
                            backgroundColor: Colors.white24,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _quotaProgress >= 1.0
                                  ? Colors.red
                                  : _quotaProgress >= 0.8
                                      ? Colors.amber
                                      : Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Batas kuota aman: 5,000 Kg / Tahun. Sisa kuota: ${((5000.0 - (_totalCatchKg * 12)) < 0 ? 0 : 5000.0 - (_totalCatchKg * 12)).toStringAsFixed(1)} Kg',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Summary Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          title: 'Total Tangkapan',
                          value: '${_totalCatchKg.toStringAsFixed(0)} Kg',
                          icon: Icons.scale,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          title: 'Jumlah Trip',
                          value: '$_totalTrips Trip',
                          icon: Icons.directions_boat,
                          color: Colors.teal.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Top Fish Card
                  if (_topFish.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.emoji_events, color: Colors.amber, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Jenis Ikan Dominan', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                                Text(
                                  _topFish.map((e) => '${e.key} (${e.value.toStringAsFixed(0)} Kg)').join(', '),
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Filter & Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat Laporan Logbook',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
                      ),
                      DropdownButton<int?>(
                        value: _selectedMonth,
                        hint: const Text('Semua Bulan'),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('Semua Bulan')),
                          ...List.generate(12, (index) {
                            return DropdownMenuItem(
                              value: index + 1,
                              child: Text(DateFormat('MMMM', 'id_ID').format(DateTime(2026, index + 1))),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedMonth = val);
                          _loadData();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // List of Logbooks
                  _logbooks.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(child: Text('Belum ada data logbook.', style: TextStyle(color: Colors.grey))),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _logbooks.length,
                          itemBuilder: (context, index) {
                            final item = _logbooks[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
                                        ),
                                        StatusBadge(status: item.statusSync),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    Text(
                                      'Kapal/Usaha: ${item.namaKapal}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text('${item.lokasiTpi} (${item.zonaTangkap})', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Pendaratan: ${DateFormat('dd MMM yyyy', 'id_ID').format(item.tanggalPendaratan)}',
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    const Text('Rincian Tangkapan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    ...item.listTangkapan.map((t) => Padding(
                                      padding: const EdgeInsets.only(left: 8, top: 2),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('• ${t.jenisIkan}', style: const TextStyle(fontSize: 13)),
                                          Text('${t.beratKg} Kg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        ],
                                      ),
                                    )),
                                    const Divider(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Total Berat:', style: TextStyle(fontWeight: FontWeight.bold)),
                                        Text('${item.totalBeratKg} Kg', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 15)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF005B96),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FormLogbookScreen(store: widget.store),
            ),
          );
          _loadData();
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Logbook Baru', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildSummaryCard({required String title, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
