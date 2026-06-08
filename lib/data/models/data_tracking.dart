class DataTracking {
  final String tanggal;
  final String nokend;
  final String sales;
  final String lokasi;
  final String altitude;
  final String kecepatan;
  final String akurasi;
  final String rotasi;
  final String statMock;
  final String statRoot;
  final String idCust;

  DataTracking({
    this.tanggal = '',
    this.nokend = '',
    this.sales = '',
    this.lokasi = '',
    this.altitude = '',
    this.kecepatan = '',
    this.akurasi = '',
    this.rotasi = '',
    this.statMock = '',
    this.statRoot = '',
    this.idCust = '',
  });

  factory DataTracking.fromJson(Map<String, dynamic> json) {
    return DataTracking(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      lokasi: json['lokasi']?.toString().trim() ?? '',
      altitude: json['altitude']?.toString().trim() ?? '',
      kecepatan: json['kecepatan']?.toString().trim() ?? '',
      akurasi: json['akurasi']?.toString().trim() ?? '',
      rotasi: json['rotasi']?.toString().trim() ?? '',
      statMock: json['stat_mock']?.toString().trim() ?? '',
      statRoot: json['stat_root']?.toString().trim() ?? '',
      idCust: json['id_cust']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'lokasi': lokasi,
        'altitude': altitude,
        'kecepatan': kecepatan,
        'akurasi': akurasi,
        'rotasi': rotasi,
        'stat_mock': statMock,
        'stat_root': statRoot,
        'id_cust': idCust,
      };

  factory DataTracking.fromMap(Map<String, dynamic> map) {
    return DataTracking(
      tanggal: map['tanggal']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      lokasi: map['lokasi']?.toString() ?? '',
      altitude: map['altitude']?.toString() ?? '',
      kecepatan: map['kecepatan']?.toString() ?? '',
      akurasi: map['akurasi']?.toString() ?? '',
      rotasi: map['rotasi']?.toString() ?? '',
      statMock: map['stat_mock']?.toString() ?? '',
      statRoot: map['stat_root']?.toString() ?? '',
      idCust: map['id_cust']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'lokasi': lokasi,
        'altitude': altitude,
        'kecepatan': kecepatan,
        'akurasi': akurasi,
        'rotasi': rotasi,
        'stat_mock': statMock,
        'stat_root': statRoot,
        'id_cust': idCust,
      };
}
