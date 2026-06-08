class DataBiayaRiderRinci {
  final String tanggal;
  final String nokend;
  final String sales;
  final String idbiaya;
  final String createdAt;
  final String jenis;
  final String catatan;
  final String cBayar;
  final int nominal;

  DataBiayaRiderRinci({
    this.tanggal = '',
    this.nokend = '',
    this.sales = '',
    this.idbiaya = '',
    this.createdAt = '',
    this.jenis = '',
    this.catatan = '',
    this.cBayar = '',
    this.nominal = 0,
  });

  factory DataBiayaRiderRinci.fromJson(Map<String, dynamic> json) {
    return DataBiayaRiderRinci(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      idbiaya: json['idbiaya']?.toString().trim() ?? '',
      createdAt: json['created_at']?.toString().trim() ?? '',
      jenis: json['jenis']?.toString().trim() ?? '',
      catatan: json['catatan']?.toString().trim() ?? '',
      cBayar: json['c_bayar']?.toString().trim() ?? '',
      nominal: _parseInt(json['nominal']),
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'idbiaya': idbiaya,
        'created_at': createdAt,
        'jenis': jenis,
        'catatan': catatan,
        'c_bayar': cBayar,
        'nominal': nominal,
      };

  factory DataBiayaRiderRinci.fromMap(Map<String, dynamic> map) {
    return DataBiayaRiderRinci(
      tanggal: map['tanggal']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      idbiaya: map['idbiaya']?.toString() ?? '',
      createdAt: map['created_at']?.toString() ?? '',
      jenis: map['jenis']?.toString() ?? '',
      catatan: map['catatan']?.toString() ?? '',
      cBayar: map['c_bayar']?.toString() ?? '',
      nominal: _parseInt(map['nominal']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'idbiaya': idbiaya,
        'created_at': createdAt,
        'jenis': jenis,
        'catatan': catatan,
        'c_bayar': cBayar,
        'nominal': nominal,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
