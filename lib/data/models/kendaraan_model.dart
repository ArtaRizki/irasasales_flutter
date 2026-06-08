class KendaraanModel {
  final String nokend;
  final String alias;
  final String bbm;
  final int harga;
  final String cabang;
  final String driver;

  KendaraanModel({
    this.nokend = '',
    this.alias = '',
    this.bbm = '',
    this.harga = 0,
    this.cabang = '',
    this.driver = '',
  });

  factory KendaraanModel.fromJson(Map<String, dynamic> json) {
    return KendaraanModel(
      nokend: json['nokend']?.toString().trim() ?? '',
      alias: json['alias']?.toString().trim() ?? '',
      bbm: json['bbm']?.toString().trim() ?? '',
      harga: _parseInt(json['harga']),
      cabang: json['cabang']?.toString().trim() ?? '',
      driver: json['driver']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'nokend': nokend,
        'alias': alias,
        'bbm': bbm,
        'harga': harga,
        'cabang': cabang,
      };

  factory KendaraanModel.fromMap(Map<String, dynamic> map) {
    return KendaraanModel(
      nokend: map['nokend']?.toString() ?? '',
      alias: map['alias']?.toString() ?? '',
      bbm: map['bbm']?.toString() ?? '',
      harga: _parseInt(map['harga']),
      cabang: map['cabang']?.toString() ?? '',
    );
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() => nokend;
}
