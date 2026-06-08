class DataAbsen {
  final String tanggal;
  final String waktu;
  final String nokend;
  final String sales;
  final String lokasi;
  final String altitude;
  final String kecepatan;
  final String akurasi;
  final String statMock;
  final String statRoot;
  final String statusSync;

  DataAbsen({
    this.tanggal = '',
    this.waktu = '',
    this.nokend = '',
    this.sales = '',
    this.lokasi = '',
    this.altitude = '',
    this.kecepatan = '',
    this.akurasi = '',
    this.statMock = '',
    this.statRoot = '',
    this.statusSync = '',
  });

  factory DataAbsen.fromJson(Map<String, dynamic> json) {
    return DataAbsen(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      waktu: json['waktu']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      lokasi: json['lokasi']?.toString().trim() ?? '',
      altitude: json['altitude']?.toString().trim() ?? '',
      kecepatan: json['kecepatan']?.toString().trim() ?? '',
      akurasi: json['akurasi']?.toString().trim() ?? '',
      statMock: json['stat_mock']?.toString().trim() ?? '',
      statRoot: json['stat_root']?.toString().trim() ?? '',
      statusSync: json['status_sync']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'waktu': waktu,
        'nokend': nokend,
        'sales': sales,
        'lokasi': lokasi,
        'altitude': altitude,
        'kecepatan': kecepatan,
        'akurasi': akurasi,
        'stat_mock': statMock,
        'stat_root': statRoot,
        'status_sync': statusSync,
      };

  factory DataAbsen.fromMap(Map<String, dynamic> map) {
    return DataAbsen(
      tanggal: map['tanggal']?.toString() ?? '',
      waktu: map['waktu']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      lokasi: map['lokasi']?.toString() ?? '',
      altitude: map['altitude']?.toString() ?? '',
      kecepatan: map['kecepatan']?.toString() ?? '',
      akurasi: map['akurasi']?.toString() ?? '',
      statMock: map['stat_mock']?.toString() ?? '',
      statRoot: map['stat_root']?.toString() ?? '',
      statusSync: map['status_sync']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'waktu': waktu,
        'nokend': nokend,
        'sales': sales,
        'lokasi': lokasi,
        'altitude': altitude,
        'kecepatan': kecepatan,
        'akurasi': akurasi,
        'stat_mock': statMock,
        'stat_root': statRoot,
        'status_sync': statusSync,
      };
}
