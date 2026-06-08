class DataRataAmbil {
  final String idprod;
  final String lastDate;
  final int totalQty;
  final double avgQty;

  DataRataAmbil({
    this.idprod = '',
    this.lastDate = '',
    this.totalQty = 0,
    this.avgQty = 0.0,
  });

  factory DataRataAmbil.fromJson(Map<String, dynamic> json) {
    return DataRataAmbil(
      idprod: json['idprod']?.toString().trim() ?? '',
      lastDate: json['last_date']?.toString().trim() ?? '',
      totalQty: _parseInt(json['total_qty']),
      avgQty: _parseDouble(json['avg_qty']),
    );
  }

  Map<String, dynamic> toJson() => {
        'idprod': idprod,
        'last_date': lastDate,
        'total_qty': totalQty,
        'avg_qty': avgQty,
      };

  factory DataRataAmbil.fromMap(Map<String, dynamic> map) {
    return DataRataAmbil(
      idprod: map['idprod']?.toString() ?? '',
      lastDate: map['last_date']?.toString() ?? '',
      totalQty: _parseInt(map['total_qty']),
      avgQty: _parseDouble(map['avg_qty']),
    );
  }

  Map<String, dynamic> toMap() => {
        'idprod': idprod,
        'last_date': lastDate,
        'total_qty': totalQty,
        'avg_qty': avgQty,
      };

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
