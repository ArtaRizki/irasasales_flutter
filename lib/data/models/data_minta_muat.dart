class DataMintaMuat {
  final String tanggal;
  final String nonota;
  final String kelilingan;
  final String daerah;
  final String sales;
  final String cabang;
  final String statusSync;
  final List<DataMintaMuatDetail> details;

  DataMintaMuat({
    this.tanggal = '',
    this.nonota = '',
    this.kelilingan = '',
    this.daerah = '',
    this.sales = '',
    this.cabang = '',
    this.statusSync = '',
    this.details = const [],
  });

  factory DataMintaMuat.fromJson(Map<String, dynamic> json) {
    return DataMintaMuat(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nonota: json['nonota']?.toString().trim() ?? '',
      kelilingan: json['kelilingan']?.toString().trim() ?? '',
      daerah: json['daerah']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      cabang: json['cabang']?.toString().trim() ?? '',
      statusSync: json['status_sync']?.toString().trim() ?? '',
      details: (json['details'] as List<dynamic>?)
              ?.map((e) =>
                  DataMintaMuatDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nonota': nonota,
        'kelilingan': kelilingan,
        'daerah': daerah,
        'sales': sales,
        'cabang': cabang,
        'status_sync': statusSync,
        'details': details.map((e) => e.toJson()).toList(),
      };

  factory DataMintaMuat.fromMap(Map<String, dynamic> map) {
    return DataMintaMuat(
      tanggal: map['tanggal']?.toString() ?? '',
      nonota: map['nonota']?.toString() ?? '',
      kelilingan: map['kelilingan']?.toString() ?? '',
      daerah: map['daerah']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      cabang: map['cabang']?.toString() ?? '',
      statusSync: map['status_sync']?.toString() ?? '',
      details: (map['details'] as List<dynamic>?)
              ?.map((e) =>
                  DataMintaMuatDetail.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nonota': nonota,
        'kelilingan': kelilingan,
        'daerah': daerah,
        'sales': sales,
        'cabang': cabang,
        'status_sync': statusSync,
        'details': details.map((e) => e.toMap()).toList(),
      };
}

class DataMintaMuatDetail {
  final String nonota;
  final String idprod;
  final int dus;
  final int pcs;
  final double tonage;

  DataMintaMuatDetail({
    this.nonota = '',
    this.idprod = '',
    this.dus = 0,
    this.pcs = 0,
    this.tonage = 0.0,
  });

  factory DataMintaMuatDetail.fromJson(Map<String, dynamic> json) {
    return DataMintaMuatDetail(
      nonota: json['nonota']?.toString().trim() ?? '',
      idprod: json['idprod']?.toString().trim() ?? '',
      dus: _parseInt(json['dus']),
      pcs: _parseInt(json['pcs']),
      tonage: _parseDouble(json['tonage']),
    );
  }

  Map<String, dynamic> toJson() => {
        'nonota': nonota,
        'idprod': idprod,
        'dus': dus,
        'pcs': pcs,
        'tonage': tonage,
      };

  factory DataMintaMuatDetail.fromMap(Map<String, dynamic> map) {
    return DataMintaMuatDetail(
      nonota: map['nonota']?.toString() ?? '',
      idprod: map['idprod']?.toString() ?? '',
      dus: _parseInt(map['dus']),
      pcs: _parseInt(map['pcs']),
      tonage: _parseDouble(map['tonage']),
    );
  }

  Map<String, dynamic> toMap() => {
        'nonota': nonota,
        'idprod': idprod,
        'dus': dus,
        'pcs': pcs,
        'tonage': tonage,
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
