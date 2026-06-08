class DataBiayaRider {
  final String tanggal;
  final String nokend;
  final String sales;
  final String idbiaya;
  final String createdAt;
  final int total;
  final String kunciAt;

  DataBiayaRider({
    this.tanggal = '',
    this.nokend = '',
    this.sales = '',
    this.idbiaya = '',
    this.createdAt = '',
    this.total = 0,
    this.kunciAt = '',
  });

  factory DataBiayaRider.fromJson(Map<String, dynamic> json) {
    return DataBiayaRider(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      idbiaya: json['idbiaya']?.toString().trim() ?? '',
      createdAt: json['created_at']?.toString().trim() ?? '',
      total: _parseInt(json['total']),
      kunciAt: json['kunci_at']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'idbiaya': idbiaya,
        'created_at': createdAt,
        'total': total,
        'kunci_at': kunciAt,
      };

  factory DataBiayaRider.fromMap(Map<String, dynamic> map) {
    return DataBiayaRider(
      tanggal: map['tanggal']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      idbiaya: map['idbiaya']?.toString() ?? '',
      createdAt: map['created_at']?.toString() ?? '',
      total: _parseInt(map['total']),
      kunciAt: map['kunci_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'idbiaya': idbiaya,
        'created_at': createdAt,
        'total': total,
        'kunci_at': kunciAt,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
