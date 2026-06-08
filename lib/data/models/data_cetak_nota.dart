class DataCetakNota {
  final String nonota;
  final String tanggal;
  final String customer;
  final String sales;
  final List<Map<String, dynamic>> items;
  final int bruto;
  final int diskon;
  final int netto;
  final int totalPoin;

  DataCetakNota({
    this.nonota = '',
    this.tanggal = '',
    this.customer = '',
    this.sales = '',
    this.items = const [],
    this.bruto = 0,
    this.diskon = 0,
    this.netto = 0,
    this.totalPoin = 0,
  });

  factory DataCetakNota.fromJson(Map<String, dynamic> json) {
    return DataCetakNota(
      nonota: json['nonota']?.toString().trim() ?? '',
      tanggal: json['tanggal']?.toString().trim() ?? '',
      customer: json['customer']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      bruto: _parseInt(json['bruto']),
      diskon: _parseInt(json['diskon']),
      netto: _parseInt(json['netto']),
      totalPoin: _parseInt(json['total_poin']),
    );
  }

  Map<String, dynamic> toJson() => {
        'nonota': nonota,
        'tanggal': tanggal,
        'customer': customer,
        'sales': sales,
        'items': items,
        'bruto': bruto,
        'diskon': diskon,
        'netto': netto,
        'total_poin': totalPoin,
      };

  factory DataCetakNota.fromMap(Map<String, dynamic> map) {
    return DataCetakNota(
      nonota: map['nonota']?.toString() ?? '',
      tanggal: map['tanggal']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      bruto: _parseInt(map['bruto']),
      diskon: _parseInt(map['diskon']),
      netto: _parseInt(map['netto']),
      totalPoin: _parseInt(map['total_poin']),
    );
  }

  Map<String, dynamic> toMap() => {
        'nonota': nonota,
        'tanggal': tanggal,
        'customer': customer,
        'sales': sales,
        'items': items,
        'bruto': bruto,
        'diskon': diskon,
        'netto': netto,
        'total_poin': totalPoin,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
