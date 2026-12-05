import 'package:flutter/material.dart';
import '../models/netlayan_models.dart';
import '../providers/netlayan_store.dart';
import '../utils/format_rupiah.dart';
import 'eizin/daftar_izin_screen.dart';
import 'elogbook/daftar_logbook_screen.dart';

class PembudidayaDashboard extends StatefulWidget {
  final NetlayanStore store;
  final VoidCallback onLogout;

  const PembudidayaDashboard({
    super.key,
    required this.store,
    required this.onLogout,
  });

  @override
  State<PembudidayaDashboard> createState() => _PembudidayaDashboardState();
}

class _PembudidayaDashboardState extends State<PembudidayaDashboard> {
  int _currentIndex = 0;

  void _showSellFishDialog() {
    final titleCtrl = TextEditingController();
    String selectedCategory = 'Ikan Air Tawar';
    final priceCtrl = TextEditingController(text: '32000');
    final stockCtrl = TextEditingController(text: '100');
    final pondCtrl = TextEditingController(text: widget.store.currentUser?.portLocation ?? 'Kolam Bioflok Maninjau');
    final descCtrl = TextEditingController(text: 'Ikan budidaya air tawar segar, pakan pelet alami berkualitas tinggi, bebas bau lumpur.');
    String selectedSampleImg = 'https://images.unsplash.com/photo-1534483509719-3feaee7c30da?w=600&auto=format&fit=crop&q=80';

    final categories = ['Ikan Air Tawar', 'Ikan Laut', 'Ikan Karang', 'Udang & Cumi'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final maxAllowed = widget.store.getMaxPriceForCategory(selectedCategory);

            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.storefront, color: Color(0xFF005B96), size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Fitur Jual Ikan Tambak',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 10),

                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama / Jenis Ikan Dagangan',
                        hintText: 'Contoh: Ikan Nila Merah Segar / Lele Sangkuriang',
                        prefixIcon: Icon(Icons.set_meal, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Ikan',
                        prefixIcon: Icon(Icons.category, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            selectedCategory = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Batas Maksimal Harga Kemendag ($selectedCategory): ${formatRupiah(maxAllowed)} / Kg',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Harga Jual / Kg (Rp)',
                              prefixIcon: Icon(Icons.payments, color: Color(0xFF005B96)),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: stockCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Stok Tersedia (Kg)',
                              prefixIcon: Icon(Icons.scale, color: Color(0xFF005B96)),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: pondCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi Kolam / Tambak',
                        prefixIcon: Icon(Icons.water, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Kualitas Ikan Tambak',
                        prefixIcon: Icon(Icons.description, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF005B96),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty) return;
                          final price = double.tryParse(priceCtrl.text) ?? 0;

                          if (price > maxAllowed) {
                            showDialog(
                              context: ctx,
                              builder: (warningCtx) {
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  title: Row(
                                    children: const [
                                      Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
                                      SizedBox(width: 8),
                                      Text('Peringatan Kemendag', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  content: Text(
                                    'Harga yang Anda masukkan (${formatRupiah(price)}) melebihi Batas Harga Maksimal Kementerian Perdagangan untuk kategori "$selectedCategory" (Maksimal ${formatRupiah(maxAllowed)} / Kg).\n\nSilakan sesuaikan harga jual.',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                      onPressed: () => Navigator.pop(warningCtx),
                                      child: const Text('Mengerti & Sesuaikan'),
                                    ),
                                  ],
                                );
                              },
                            );
                            return;
                          }

                          final newFish = FishItem(
                            id: 'fish_pond_${DateTime.now().millisecondsSinceEpoch}',
                            fishermanId: widget.store.currentUser?.id ?? 'pembudidaya_01',
                            fishermanName: widget.store.currentUser?.name ?? 'Pak Budi Tambak',
                            fishermanCity: widget.store.currentUser?.city ?? 'Kab. Agam',
                            title: titleCtrl.text.trim(),
                            category: selectedCategory,
                            pricePerKg: price,
                            stockKg: double.tryParse(stockCtrl.text) ?? 50,
                            imageUrl: selectedSampleImg,
                            catchDate: DateTime.now(),
                            portLocation: pondCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            isFresh: true,
                            freshnessScore: 100,
                            qualityGrade: 'Grade A - Panen Segar Tambak',
                            vesselName: 'Kolam Budidaya Mandiri',
                            fishingZone: 'Zona Air Tawar / Darat',
                          );

                          widget.store.addFish(newFish);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Dagangan ikan tambak berhasil diposting ke aplikasi!'),
                              backgroundColor: Color(0xFF005B96),
                            ),
                          );
                        },
                        child: const Text('Publikasikan Dagangan Ikan Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddFinancialRecordDialog() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    FinancialType selectedType = FinancialType.pengeluaran;
    String selectedCategory = 'Pakan Ikan';
    final categories = ['Pakan Ikan', 'Bibit Ikan', 'Obat & Vitamin', 'Pemeliharaan Kolam', 'Penjualan Hasil Panen', 'Lain-lain'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Catat Keuangan Tambak',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Modal / Pengeluaran'),
                            selected: selectedType == FinancialType.pengeluaran,
                            selectedColor: Colors.red.shade100,
                            onSelected: (val) {
                              setModalState(() {
                                selectedType = FinancialType.pengeluaran;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Pemasukan Panen'),
                            selected: selectedType == FinancialType.pemasukan,
                            selectedColor: Colors.green.shade100,
                            onSelected: (val) {
                              setModalState(() {
                                selectedType = FinancialType.pemasukan;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Keterangan',
                        hintText: 'Contoh: Beli pelet ikan 5 sak / bibit nila',
                        prefixIcon: Icon(Icons.receipt_long, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal (Rp)',
                        prefixIcon: Icon(Icons.payments, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        prefixIcon: Icon(Icons.category, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            selectedCategory = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF005B96),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty || amountCtrl.text.trim().isEmpty) return;
                          final amount = double.tryParse(amountCtrl.text) ?? 0;

                          final record = FinancialRecord(
                            id: 'fin_pond_${DateTime.now().millisecondsSinceEpoch}',
                            title: titleCtrl.text.trim(),
                            amount: amount,
                            type: selectedType,
                            date: DateTime.now(),
                            category: selectedCategory,
                          );

                          widget.store.addFinancialRecord(record);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Catatan keuangan tambak berhasil disimpan!'),
                              backgroundColor: Color(0xFF005B96),
                            ),
                          );
                        },
                        child: const Text('Simpan Catatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user?.name ?? 'Dashboard Pembudidaya', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Lokasi Tambak: ${user?.portLocation ?? "Maninjau"}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF005B96),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
            tooltip: 'Ganti Peran / Keluar',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          if (_currentIndex == 0) {
            return _buildFishListTab();
          } else if (_currentIndex == 1) {
            return _buildWaterQualityTab();
          } else if (_currentIndex == 2) {
            return _buildFinancialTab();
          } else {
            return _buildOrdersTab();
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF005B96),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Dagangan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.water_drop),
            label: 'Kualitas Air',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Keuangan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Pesanan',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _showSellFishDialog,
              backgroundColor: const Color(0xFF005B96),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Jual Ikan (Posting)'),
            )
          : (_currentIndex == 2
              ? FloatingActionButton.extended(
                  onPressed: _showAddFinancialRecordDialog,
                  backgroundColor: const Color(0xFF005B96),
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Catat Keuangan'),
                )
              : null),
    );
  }

  Widget _buildFishListTab() {
    final store = widget.store;
    final myFish = store.fishList.where((f) => f.fishermanId == (store.currentUser?.id ?? 'pembudidaya_01') || f.fishingZone.contains('Air Tawar') || f.vesselName.contains('Kolam')).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Access e-Izin & e-Logbook
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DaftarIzinScreen(store: widget.store)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF005B96),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.assignment, color: Colors.white, size: 28),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('e-Izin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('Perizinan Budidaya', style: TextStyle(color: Colors.white70, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DaftarLogbookScreen(store: widget.store)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0083B0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.menu_book, color: Colors.white, size: 28),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('e-Logbook', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('Laporan Panen', style: TextStyle(color: Colors.white70, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Card(
            color: const Color(0xFFE0F7FA),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  const Icon(Icons.eco, color: Color(0xFF005B96), size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Fitur Jual Ikan Pembudidaya Tambak',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF005B96), fontSize: 15),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Posting dagangan ikan kolam Anda agar langsung terlihat oleh pembeli, restoran, dan swalayan di seluruh aplikasi.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF083D6B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Dagangan Ikan Tambak Saya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF005B96))),
              Text('${myFish.length} Postingan', style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),

          if (myFish.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    const Icon(Icons.set_meal, size: 64, color: Colors.grey),
                    const SizedBox(height: 12),
                    const Text('Belum ada dagangan ikan yang diposting.', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005B96), foregroundColor: Colors.white),
                      onPressed: _showSellFishDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Jual Ikan Sekarang'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...myFish.map((fish) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          fish.imageUrl,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            width: 90,
                            height: 90,
                            color: Colors.blue.shade50,
                            child: const Icon(Icons.set_meal, size: 40, color: Color(0xFF005B96)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(fish.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('${formatRupiah(fish.pricePerKg)} / Kg', style: const TextStyle(color: Color(0xFF005B96), fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text('Stok: ${fish.stockKg} Kg • ${fish.portLocation}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F7FA),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('Aktif & Ditampilkan ke Pembeli', style: TextStyle(fontSize: 11, color: Color(0xFF00A8CC), fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => store.removeFish(fish.id),
                        tooltip: 'Hapus Postingan',
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildWaterQualityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Monitoring Kualitas Air & Kolam', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96))),
          const SizedBox(height: 4),
          const Text('Pantau kesehatan air tambak secara berkala untuk hasil panen terbaik.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [
              _buildWaterMetricCard('pH Air Kolam', '7.2 pH', 'Normal (Optimal 6.5 - 8.0)', Icons.science, Colors.blue),
              _buildWaterMetricCard('Suhu Air', '28.5 °C', 'Sangat Baik untuk Ikan', Icons.thermostat, Colors.orange),
              _buildWaterMetricCard('Oksigen Terlarut (DO)', '6.8 mg/L', 'Kadar Oksigen Cukup Tinggi', Icons.air, Colors.blue),
              _buildWaterMetricCard('Kekeruhan (Turbidity)', '25 NTU', 'Air Jernih Terkontrol', Icons.water_drop, Colors.green),
            ],
          ),
          const SizedBox(height: 20),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Jadwal Pemberian Pakan Otomatis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF005B96))),
                  SizedBox(height: 12),
                  ListTile(
                    leading: Icon(Icons.alarm, color: Color(0xFF005B96)),
                    title: Text('Pakan Pagi (08:00 WIB)'),
                    subtitle: Text('Pelet Protein Tinggi 32% (Status: Selesai Diberikan)'),
                    trailing: Icon(Icons.check_circle, color: Colors.green),
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.alarm, color: Color(0xFF005B96)),
                    title: Text('Pakan Sore (16:30 WIB)'),
                    subtitle: Text('Pelet Apung Berkualitas (Status: Menunggu Jadwal)'),
                    trailing: Icon(Icons.schedule, color: Colors.orange),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterMetricCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialTab() {
    final store = widget.store;
    final records = store.financialRecords;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pembukuan Keuangan Tambak', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96))),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005B96), foregroundColor: Colors.white),
                onPressed: _showAddFinancialRecordDialog,
                icon: const Icon(Icons.add),
                label: const Text('Catat'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...records.map((rec) {
            final isIncome = rec.type == FinancialType.pemasukan;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isIncome ? Colors.green.shade100 : Colors.red.shade100,
                  child: Icon(
                    isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(rec.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${rec.category} • ${rec.date.day}/${rec.date.month}/${rec.date.year}', style: const TextStyle(fontSize: 12)),
                trailing: Text(
                  '${isIncome ? "+" : "-"}${formatRupiah(rec.amount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    final orders = widget.store.orders;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pesanan Masuk dari Pembeli', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005B96))),
          const SizedBox(height: 4),
          const Text('Kelola pesanan ikan tambak yang masuk dari swalayan, restoran, atau pembeli.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 16),

          if (orders.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada pesanan masuk.', style: TextStyle(color: Colors.grey))))
          else
            ...orders.map((order) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order.id, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF005B96))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              order.status.name.toUpperCase(),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF005B96)),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Text('Pembeli: ${order.buyerName} (${order.buyerCity})', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('Alamat: ${order.deliveryAddress}', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                      const SizedBox(height: 8),
                      ...order.items.map((item) => Text('• ${item.fish.title} (${item.quantityKg} Kg) - ${formatRupiah(item.totalPrice)}', style: const TextStyle(fontSize: 13))),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Pendapatan:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(formatRupiah(order.itemsTotalPrice), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF005B96), fontSize: 15)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
