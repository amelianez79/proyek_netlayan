import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/izin.dart';

class IzinService {
  static const String _storageKey = 'netlayan_izin_list_v1';

  static Future<List<IzinModel>> getAllIzins() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString == null || jsonString.isEmpty) {
      final defaultList = _getDefaultIzins();
      await saveIzins(defaultList);
      return defaultList;
    }
    try {
      final List decoded = jsonDecode(jsonString);
      return decoded.map((e) => IzinModel.fromJson(e)).toList();
    } catch (e) {
      return _getDefaultIzins();
    }
  }

  static Future<void> saveIzins(List<IzinModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonString);
  }

  static Future<List<IzinModel>> getIzinsForUser(String userId) async {
    final all = await getAllIzins();
    return all.where((item) => item.userId == userId).toList();
  }

  static Future<void> submitIzin(IzinModel izin) async {
    final all = await getAllIzins();
    all.insert(0, izin);
    await saveIzins(all);
  }

  static Future<void> updateIzinStatus(
      String id, IzinStatus status, {String? catatanRevisi}) async {
    final all = await getAllIzins();
    final index = all.indexWhere((item) => item.id == id);
    if (index >= 0) {
      all[index].status = status;
      if (catatanRevisi != null) {
        all[index].catatanRevisi = catatanRevisi;
      }
      await saveIzins(all);
    }
  }

  static Future<IzinModel?> getActiveApprovedLicense(String userId) async {
    final userIzins = await getIzinsForUser(userId);
    try {
      return userIzins.firstWhere(
        (item) => item.status == IzinStatus.disetujui,
      );
    } catch (e) {
      return null;
    }
  }

  static List<IzinModel> _getDefaultIzins() {
    return [
      IzinModel(
        id: 'EIZ-2026-1001',
        userId: 'nelayan_01',
        userName: 'Pak Syamsul (Nelayan)',
        userRole: 'nelayan',
        jenisIzin: 'PAS Kecil (Kapal <  GT 7)',
        nomorNik: '1371012345670001',
        nomorHp: '081267890123',
        namaKapalAtauUsaha: 'KM. Netlayan Jaya 01',
        ukuranAtauLuas: '6.5 GT',
        alatAtauJenisBudidaya: 'Pancing Ulur (Handline)',
        wilayahPelabuhan: 'Pelabuhan Muara Padang',
        catatan: 'Permohonan perpanjangan pas kecil tahunan.',
        listBerkasPath: ['surat_ukur_kapal.pdf', 'pas_lama.pdf'],
        status: IzinStatus.disetujui,
        tanggalPengajuan: DateTime.now().subtract(const Duration(days: 15)),
        masaBerlaku: DateTime.now().add(const Duration(days: 350)),
      ),
      IzinModel(
        id: 'EIZ-2026-2001',
        userId: 'pembudidaya_01',
        userName: 'Ibu Hj. Siti (Pembudidaya)',
        userRole: 'pembudidaya',
        jenisIzin: 'Izin Usaha Budidaya (IUB)',
        nomorNik: '1371059876540002',
        nomorHp: '081389012345',
        namaKapalAtauUsaha: 'Tambak Bioflok Mandiri',
        ukuranAtauLuas: '1,500 m²',
        alatAtauJenisBudidaya: 'Ikan Nila & Lele Bioflok',
        wilayahPelabuhan: 'Danau Maninjau / Kab. Agam',
        catatan: 'Pendaftaran izin budidaya sistem bioflok ramah lingkungan.',
        listBerkasPath: ['sertifikat_lahan.pdf', 'surat_pernyataan_lingkungan.pdf'],
        status: IzinStatus.disetujui,
        tanggalPengajuan: DateTime.now().subtract(const Duration(days: 30)),
        masaBerlaku: DateTime.now().add(const Duration(days: 335)),
      ),
    ];
  }
}
