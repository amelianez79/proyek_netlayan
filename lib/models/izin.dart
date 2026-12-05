enum IzinStatus {
  menungguVerifikasi,
  revisiBerkas,
  disetujui,
  ditolak,
}

class IzinModel {
  final String id;
  final String userId;
  final String userName;
  final String userRole; // 'nelayan' or 'pembudidaya'
  final String jenisIzin; // PAS Kecil, SIPI, SLO, SIUP Perikanan, Izin Usaha Budidaya
  final String nomorNik;
  final String nomorHp;
  final String namaKapalAtauUsaha;
  final String ukuranAtauLuas;
  final String alatAtauJenisBudidaya;
  final String wilayahPelabuhan;
  final String? catatan;
  final List<String> listBerkasPath;
  IzinStatus status;
  String? catatanRevisi;
  final DateTime tanggalPengajuan;
  final DateTime masaBerlaku;

  IzinModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.jenisIzin,
    required this.nomorNik,
    required this.nomorHp,
    required this.namaKapalAtauUsaha,
    required this.ukuranAtauLuas,
    required this.alatAtauJenisBudidaya,
    required this.wilayahPelabuhan,
    this.catatan,
    required this.listBerkasPath,
    this.status = IzinStatus.menungguVerifikasi,
    this.catatanRevisi,
    required this.tanggalPengajuan,
    required this.masaBerlaku,
  });

  String get statusText {
    switch (status) {
      case IzinStatus.menungguVerifikasi:
        return 'Menunggu Verifikasi';
      case IzinStatus.revisiBerkas:
        return 'Revisi Berkas';
      case IzinStatus.disetujui:
        return 'Disetujui (Aktif)';
      case IzinStatus.ditolak:
        return 'Ditolak';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userRole': userRole,
      'jenisIzin': jenisIzin,
      'nomorNik': nomorNik,
      'nomorHp': nomorHp,
      'namaKapalAtauUsaha': namaKapalAtauUsaha,
      'ukuranAtauLuas': ukuranAtauLuas,
      'alatAtauJenisBudidaya': alatAtauJenisBudidaya,
      'wilayahPelabuhan': wilayahPelabuhan,
      'catatan': catatan,
      'listBerkasPath': listBerkasPath,
      'status': status.index,
      'catatanRevisi': catatanRevisi,
      'tanggalPengajuan': tanggalPengajuan.toIso8601String(),
      'masaBerlaku': masaBerlaku.toIso8601String(),
    };
  }

  factory IzinModel.fromJson(Map<String, dynamic> json) {
    return IzinModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userRole: json['userRole'] ?? 'nelayan',
      jenisIzin: json['jenisIzin'] ?? '',
      nomorNik: json['nomorNik'] ?? '',
      nomorHp: json['nomorHp'] ?? '',
      namaKapalAtauUsaha: json['namaKapalAtauUsaha'] ?? '',
      ukuranAtauLuas: json['ukuranAtauLuas'] ?? '',
      alatAtauJenisBudidaya: json['alatAtauJenisBudidaya'] ?? '',
      wilayahPelabuhan: json['wilayahPelabuhan'] ?? '',
      catatan: json['catatan'],
      listBerkasPath: List<String>.from(json['listBerkasPath'] ?? []),
      status: IzinStatus.values[json['status'] ?? 0],
      catatanRevisi: json['catatanRevisi'],
      tanggalPengajuan: json['tanggalPengajuan'] != null
          ? DateTime.parse(json['tanggalPengajuan'])
          : DateTime.now(),
      masaBerlaku: json['masaBerlaku'] != null
          ? DateTime.parse(json['masaBerlaku'])
          : DateTime.now().add(const Duration(days: 365)),
    );
  }
}
