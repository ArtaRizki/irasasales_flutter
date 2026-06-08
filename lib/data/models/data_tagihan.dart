class DataTagihan {
  final String tglnota;
  final String nonota;
  final String idcust;
  final String customer;
  final int jmlTagihan;
  final int jmlBayar;
  final int sisa;
  final String cabang;

  DataTagihan({
    this.tglnota = '',
    this.nonota = '',
    this.idcust = '',
    this.customer = '',
    this.jmlTagihan = 0,
    this.jmlBayar = 0,
    this.sisa = 0,
    this.cabang = '',
  });

  factory DataTagihan.fromJson(Map<String, dynamic> json) {
    return DataTagihan(
      tglnota: json['tglnota']?.toString().trim() ?? '',
      nonota: json['nonota']?.toString().trim() ?? '',
      idcust: json['idcust']?.toString().trim() ?? '',
      customer: json['customer']?.toString().trim() ?? '',
      jmlTagihan: _parseInt(json['jml_tagihan']),
      jmlBayar: _parseInt(json['jml_bayar']),
      sisa: _parseInt(json['sisa']),
      cabang: json['cabang']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tglnota': tglnota,
        'nonota': nonota,
        'idcust': idcust,
        'customer': customer,
        'jml_tagihan': jmlTagihan,
        'jml_bayar': jmlBayar,
        'sisa': sisa,
        'cabang': cabang,
      };

  factory DataTagihan.fromMap(Map<String, dynamic> map) {
    return DataTagihan(
      tglnota: map['tglnota']?.toString() ?? '',
      nonota: map['nonota']?.toString() ?? '',
      idcust: map['idcust']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      jmlTagihan: _parseInt(map['jml_tagihan']),
      jmlBayar: _parseInt(map['jml_bayar']),
      sisa: _parseInt(map['sisa']),
      cabang: map['cabang']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tglnota': tglnota,
        'nonota': nonota,
        'idcust': idcust,
        'customer': customer,
        'jml_tagihan': jmlTagihan,
        'jml_bayar': jmlBayar,
        'sisa': sisa,
        'cabang': cabang,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
