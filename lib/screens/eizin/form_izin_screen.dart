import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/izin.dart';
import '../../models/netlayan_models.dart';
import '../../providers/netlayan_store.dart';
import '../../services/izin_service.dart';

class FormIzinScreen extends StatefulWidget {
  final NetlayanStore store;
  final IzinModel? editItem;

  const FormIzinScreen({super.key, required this.store, this.editItem});

  @override
  State<FormIzinScreen> createState() => _FormIzinScreenState();
}

class _FormIzinScreenState extends State<FormIzinScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nikCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _namaKapalCtrl;
  late TextEditingController _ukuranCtrl;
  late TextEditingController _alatCtrl;
  late TextEditingController _wilayahCtrl;
  late TextEditingController _catatanCtrl;

  String _selectedJenisIzin = 'PAS Kecil (Kapal < GT 7)';
  final List<String> _berkasList = [];

  @override
  void initState() {
    super.initState();
    final user = widget.store.currentUser;
    final item = widget.editItem;

    _nikCtrl = TextEditingController(text: item?.nomorNik ?? '1371012345670001');
    _phoneCtrl = TextEditingController(text: item?.nomorHp ?? user?.phone ?? '081267890123');
    _namaKapalCtrl = TextEditingController(text: item?.namaKapalAtauUsaha ?? user?.portLocation ?? 'KM. Netlayan Jaya 02');
    _ukuranCtrl = TextEditingController(text: item?.ukuranAtauLuas ?? '7.0 GT');
    _alatCtrl = TextEditingController(text: item?.alatAtauJenisBudidaya ?? 'Pancing Ulur & Jaring Insang');
    _wilayahCtrl = TextEditingController(text: item?.wilayahPelabuhan ?? user?.portLocation ?? 'Pelabuhan Muara Padang');
    _catatanCtrl = TextEditingController(text: item?.catatan ?? '');

    if (item != null) {
      _selectedJenisIzin = item.jenisIzin;
      _berkasList.addAll(item.listBerkasPath);
    } else {
      if (user?.role == UserRole.pembudidaya) {
        _selectedJenisIzin = 'Izin Usaha Budidaya (IUB)';
        _namaKapalCtrl.text = 'Tambak Air Tawar Sejahtera';
        _ukuranCtrl.text = '2,000 m²';
        _alatCtrl.text = 'Ikan Nila & Gurame';
      }
    }
  }

  List<String> get _availableJenisIzin {
    final user = widget.store.currentUser;
    if (user?.role == UserRole.pembudidaya) {
      return ['SIUP Perikanan Budidaya', 'Izin Usaha Budidaya (IUB)', 'Surat Keterangan Lahan Air Tawar'];
    }
    return ['PAS Kecil (Kapal < GT 7)', 'SIPI (Surat Izin Penangkapan Ikan)', 'SLO (Surat Laik Operasi)'];
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: false);
      if (result != null && result.files.isNotEmpty) {
        final fileName = result.files.first.name;
        setState(() {
          _berkasList.add(fileName);
        });
      }
    } catch (e) {
      // Fallback simulation if file_picker has platform issues on web/desktop
      setState(() {
        _berkasList.add('dokumen_pendukung_${_berkasList.length + 1}.pdf');
      });
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_nikCtrl.text.trim().length != 16) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor NIK harus persis 16 digit.')),
      );
      return;
    }

    final user = widget.store.currentUser;
    final newId = widget.editItem?.id ?? 'EIZ-2026-${DateTime.now().millisecond + 1000}';

    final model = IzinModel(
      id: newId,
      userId: user?.id ?? 'nelayan_01',
      userName: user?.name ?? 'Pak Nelayan',
      userRole: user?.role == UserRole.pembudidaya ? 'pembudidaya' : 'nelayan',
      jenisIzin: _selectedJenisIzin,
      nomorNik: _nikCtrl.text.trim(),
      nomorHp: _phoneCtrl.text.trim(),
      namaKapalAtauUsaha: _namaKapalCtrl.text.trim(),
      ukuranAtauLuas: _ukuranCtrl.text.trim(),
      alatAtauJenisBudidaya: _alatCtrl.text.trim(),
      wilayahPelabuhan: _wilayahCtrl.text.trim(),
      catatan: _catatanCtrl.text.trim().isEmpty ? null : _catatanCtrl.text.trim(),
      listBerkasPath: _berkasList.isEmpty ? ['surat_pernyataan.pdf'] : _berkasList,
      status: IzinStatus.menungguVerifikasi,
      tanggalPengajuan: DateTime.now(),
      masaBerlaku: DateTime.now().add(const Duration(days: 365)),
    );

    if (widget.editItem != null) {
      // update/replace
      await IzinService.updateIzinStatus(widget.editItem!.id, IzinStatus.menungguVerifikasi);
    } else {
      await IzinService.submitIzin(model);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengajuan e-Izin berhasil dikirim dan menunggu verifikasi petugas!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final jenisList = _availableJenisIzin;
    if (!jenisList.contains(_selectedJenisIzin)) {
      _selectedJenisIzin = jenisList.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editItem != null ? 'Perbaiki & Ajukan Ulang e-Izin' : 'Formulir Pengajuan e-Izin'),
        backgroundColor: const Color(0xFF005B96),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Jenis Perizinan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF005B96)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedJenisIzin,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment, color: Color(0xFF005B96)),
                ),
                items: jenisList.map((j) {
                  return DropdownMenuItem(value: j, child: Text(j));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedJenisIzin = val);
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nikCtrl,
                keyboardType: TextInputType.number,
                maxLength: 16,
                decoration: const InputDecoration(
                  labelText: 'Nomor NIK (16 Digit)',
                  prefixIcon: Icon(Icons.badge, color: Color(0xFF005B96)),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().length != 16) {
                    return 'NIK wajib 16 digit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon / WhatsApp',
                  prefixIcon: Icon(Icons.phone, color: Color(0xFF005B96)),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Nomor telepon wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _namaKapalCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Kapal atau Nama Usaha',
                  prefixIcon: Icon(Icons.anchor, color: Color(0xFF005B96)),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ukuranCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Ukuran / Luas (GT / m²)',
                        prefixIcon: Icon(Icons.aspect_ratio, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _alatCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Alat Tangkap / Jenis Budidaya',
                        prefixIcon: Icon(Icons.set_meal, color: Color(0xFF005B96)),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _wilayahCtrl,
                decoration: const InputDecoration(
                  labelText: 'Wilayah Pelabuhan / Lokasi Tambak',
                  prefixIcon: Icon(Icons.location_on, color: Color(0xFF005B96)),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _catatanCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Keterangan Tambahan (Opsional)',
                  prefixIcon: Icon(Icons.note, color: Color(0xFF005B96)),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Unggah Dokumen Persyaratan (Surat Ukur, Pas Lama, KTP, dll.)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Pilih Berkas PDF / Gambar'),
              ),
              const SizedBox(height: 8),
              if (_berkasList.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _berkasList.map((b) => Row(
                    children: [
                      const Icon(Icons.insert_drive_file, size: 16, color: Colors.blue),
                      const SizedBox(width: 6),
                      Text(b, style: const TextStyle(fontSize: 13)),
                    ],
                  )).toList(),
                ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005B96),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _submitForm,
                  child: const Text(
                    'Kirim Pengajuan e-Izin',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


