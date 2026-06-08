class DataUbahkunjung {
  final String tanggal;
  final String nokend;
  final String nopkh;
  final String keterangan;
  final String sales;
  final String cetakjam;
  final String statsync;

  DataUbahkunjung({
    this.tanggal = '',
    this.nokend = '',
    this.nopkh = '',
    this.keterangan = '',
    this.sales = '',
    this.cetakjam = '',
    this.statsync = '',
  });

  factory DataUbahkunjung.fromJson(Map<String, dynamic> json) {
    return DataUbahkunjung(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      nopkh: json['nopkh']?.toString().trim() ?? '',
      keterangan: json['keterangan']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      cetakjam: json['cetakjam']?.toString().trim() ?? '',
      statsync: json['statsync']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'nopkh': nopkh,
        'keterangan': keterangan,
        'sales': sales,
        'cetakjam': cetakjam,
        'statsync': statsync,
      };

  factory DataUbahkunjung.fromMap(Map<String, dynamic> map) {
    return DataUbahkunjung(
      tanggal: map['tanggal']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      nopkh: map['nopkh']?.toString() ?? '',
      keterangan: map['keterangan']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      cetakjam: map['cetakjam']?.toString() ?? '',
      statsync: map['statsync']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'nopkh': nopkh,
        'keterangan': keterangan,
        'sales': sales,
        'cetakjam': cetakjam,
        'statsync': statsync,
      };
}
