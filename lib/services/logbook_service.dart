import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/logbook.dart';

class LogbookService {
  static const String _storageKey = 'netlayan_logbook_list_v1';

  static Future<List<LogbookItem>> getAllLogbooks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString == null || jsonString.isEmpty) {
      final defaultList = _getDefaultLogbooks();
      await saveLogbooks(defaultList);
      return defaultList;
    }
    try {
      final List decoded = jsonDecode(jsonString);
      return decoded.map((e) => LogbookItem.fromJson(e)).toList();
    } catch (e) {
      return _getDefaultLogbooks();
    }
  }

  static Future<void> saveLogbooks(List<LogbookItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonString);
  }

  static Future<List<LogbookItem>> getLogbooksForUser(String userId) async {
    final all = await getAllLogbooks();
    return all.where((item) => item.userId == userId).toList();
  }

  static Future<void> addLogbook(LogbookItem item) async {
    final all = await getAllLogbooks();
    all.insert(0, item);
    await saveLogbooks(all);
  }

  static Future<void> syncOfflineQueue() async {
    final all = await getAllLogbooks();
    bool updated = false;
    for (var item in all) {
      if (item.statusSync == 'menungguSinkron') {
        item.statusSync = 'terkirim';
        updated = true;
      }
    }
    if (updated) {
      await saveLogbooks(all);
    }
  }

  static Future<double> getTotalCatchKg({String? userId, int? month, int? year}) async {
    final items = userId != null ? await getLogbooksForUser(userId) : await getAllLogbooks();
    double total = 0;
    for (var item in items) {
      final dt = item.tanggalPendaratan;
      if (month != null && dt.month != month) continue;
      if (year != null && dt.year != year) continue;
      total += item.totalBeratKg;
    }
    return total;
  }

  static Future<int> getTotalTrips({String? userId, int? month, int? year}) async {
    final items = userId != null ? await getLogbooksForUser(userId) : await getAllLogbooks();
    int count = 0;
    for (var item in items) {
      final dt = item.tanggalPendaratan;
      if (month != null && dt.month != month) continue;
      if (year != null && dt.year != year) continue;
      count++;
    }
    return count;
  }

  static Future<List<MapEntry<String, double>>> getTopFish({String? userId, int limit = 3}) async {
    final items = userId != null ? await getLogbooksForUser(userId) : await getAllLogbooks();
    Map<String, double> fishMap = {};
    for (var item in items) {
      for (var t in item.listTangkapan) {
        fishMap[t.jenisIkan] = (fishMap[t.jenisIkan] ?? 0.0) + t.beratKg;
      }
    }
    final sorted = fishMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).toList();
  }

  static Future<double> getQuotaProgress({String? userId}) async {
    // Annual quota limit: e.g. 5,000 kg for regular vessels/farmers
    const annualQuota = 5000.0;
    final now = DateTime.now();
    final totalThisYear = await getTotalCatchKg(userId: userId, year: now.year);
    return totalThisYear / annualQuota;
  }

  static List<LogbookItem> _getDefaultLogbooks() {
    return [
      LogbookItem(
        id: 'LOG-2026-001',
        userId: 'nelayan_01',
        userName: 'Pak Syamsul',
        tanggalPendaratan: DateTime.now().subtract(const Duration(days: 2)),
        lokasiTpi: 'TPI Muara Padang',
        zonaTangkap: 'Zona WPP-572 (Samudera Hindia)',
        koordinatGps: '-0.9471, 100.3542',
        namaKapal: 'KM. Netlayan Jaya 01',
        listTangkapan: [
          CatchDetail(jenisIkan: 'Ikan Tongkol', beratKg: 120.0),
          CatchDetail(jenisIkan: 'Ikan Kakap Merah', beratKg: 45.0),
        ],
        totalBeratKg: 165.0,
        statusSync: 'terkirim',
      ),
      LogbookItem(
        id: 'LOG-2026-002',
        userId: 'nelayan_01',
        userName: 'Pak Syamsul',
        tanggalPendaratan: DateTime.now().subtract(const Duration(days: 5)),
        lokasiTpi: 'TPI Bungus',
        zonaTangkap: 'Zona WPP-571 (Selat Sunda - Samudera Hindia)',
        koordinatGps: '-1.0234, 100.4121',
        namaKapal: 'KM. Netlayan Jaya 01',
        listTangkapan: [
          CatchDetail(jenisIkan: 'Ikan Tuna Sirip Kuning', beratKg: 200.0),
        ],
        totalBeratKg: 200.0,
        statusSync: 'terkirim',
      ),
      LogbookItem(
        id: 'LOG-2026-003',
        userId: 'pembudidaya_01',
        userName: 'Ibu Hj. Siti',
        tanggalPendaratan: DateTime.now().subtract(const Duration(days: 1)),
        lokasiTpi: 'Pasar Ikan Maninjau',
        zonaTangkap: 'Kolam Bioflok Maninjau',
        koordinatGps: '-0.3182, 100.1983',
        namaKapal: 'Tambak Bioflok Mandiri',
        listTangkapan: [
          CatchDetail(jenisIkan: 'Ikan Nila Merah', beratKg: 250.0),
          CatchDetail(jenisIkan: 'Ikan Lele Sangkuriang', beratKg: 150.0),
        ],
        totalBeratKg: 400.0,
        statusSync: 'terkirim',
      ),
    ];
  }
}
