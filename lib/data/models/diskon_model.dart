class DiskonModel {
  final int poinDari;
  final int poinSampai;
  final double diskon;
  final String mulai;
  final String akhir;
  final int isDoublePoin;

  DiskonModel({
    this.poinDari = 0,
    this.poinSampai = 0,
    this.diskon = 0.0,
    this.mulai = '',
    this.akhir = '',
    this.isDoublePoin = 0,
  });

  factory DiskonModel.fromJson(Map<String, dynamic> json) {
    return DiskonModel(
      poinDari: _parseInt(json['poindari']),
      poinSampai: _parseInt(json['poinsampai']),
      diskon: _parseDouble(json['diskon']),
      mulai: json['mulai']?.toString().trim() ?? '',
      akhir: json['akhir']?.toString().trim() ?? '',
      isDoublePoin: _parseInt(json['is_doublepoin']),
    );
  }

  Map<String, dynamic> toMap() => {
        'poindari': poinDari,
        'poinsampai': poinSampai,
        'diskon': diskon,
        'mulai': mulai,
        'akhir': akhir,
        'is_doublepoin': isDoublePoin,
      };

  factory DiskonModel.fromMap(Map<String, dynamic> map) {
    return DiskonModel(
      poinDari: _parseInt(map['poindari']),
      poinSampai: _parseInt(map['poinsampai']),
      diskon: _parseDouble(map['diskon']),
      mulai: map['mulai']?.toString() ?? '',
      akhir: map['akhir']?.toString() ?? '',
      isDoublePoin: _parseInt(map['is_doublepoin']),
    );
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  static double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString().trim()) ?? 0.0;
  }
}
