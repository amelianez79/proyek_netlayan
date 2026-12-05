class CatchDetail {
  final String jenisIkan;
  final double beratKg;

  CatchDetail({
    required this.jenisIkan,
    required this.beratKg,
  });

  Map<String, dynamic> toJson() {
    return {
      'jenisIkan': jenisIkan,
      'beratKg': beratKg,
    };
  }

  factory CatchDetail.fromJson(Map<String, dynamic> json) {
    return CatchDetail(
      jenisIkan: json['jenisIkan'] ?? '',
      beratKg: (json['beratKg'] ?? 0.0).toDouble(),
    );
  }
}

class LogbookItem {
  final String id;
  final String userId;
  final String userName;
  final DateTime tanggalPendaratan;
  final String lokasiTpi;
  final String zonaTangkap;
  final String koordinatGps;
  final String namaKapal;
  final List<CatchDetail> listTangkapan;
  final double totalBeratKg;
  final String? fotoTangkapanPath;
  String statusSync; // 'terkirim' or 'menungguSinkron'

  LogbookItem({
    required this.id,
    required this.userId,
    required this.userName,
    required this.tanggalPendaratan,
    required this.lokasiTpi,
    required this.zonaTangkap,
    required this.koordinatGps,
    required this.namaKapal,
    required this.listTangkapan,
    required this.totalBeratKg,
    this.fotoTangkapanPath,
    this.statusSync = 'terkirim',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'tanggalPendaratan': tanggalPendaratan.toIso8601String(),
      'lokasiTpi': lokasiTpi,
      'zonaTangkap': zonaTangkap,
      'koordinatGps': koordinatGps,
      'namaKapal': namaKapal,
      'listTangkapan': listTangkapan.map((e) => e.toJson()).toList(),
      'totalBeratKg': totalBeratKg,
      'fotoTangkapanPath': fotoTangkapanPath,
      'statusSync': statusSync,
    };
  }

  factory LogbookItem.fromJson(Map<String, dynamic> json) {
    return LogbookItem(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      tanggalPendaratan: json['tanggalPendaratan'] != null
          ? DateTime.parse(json['tanggalPendaratan'])
          : DateTime.now(),
      lokasiTpi: json['lokasiTpi'] ?? '',
      zonaTangkap: json['zonaTangkap'] ?? '',
      koordinatGps: json['koordinatGps'] ?? '',
      namaKapal: json['namaKapal'] ?? '',
      listTangkapan: (json['listTangkapan'] as List? ?? [])
          .map((e) => CatchDetail.fromJson(e))
          .toList(),
      totalBeratKg: (json['totalBeratKg'] ?? 0.0).toDouble(),
      fotoTangkapanPath: json['fotoTangkapanPath'],
      statusSync: json['statusSync'] ?? 'terkirim',
    );
  }
}
