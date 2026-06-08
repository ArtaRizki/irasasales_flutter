class DataUbahkunjungDetail {
  final String tanggal;
  final String nopkh;
  final String idcust;
  final String nonota;
  final String idprod;
  final int isipeti;
  final int isisatu;
  final int turunpeti;
  final int turunsatu;
  final int bayarpeti;
  final int bayarsatu;
  final int nominal;
  final int bayarnominal;
  final String jenis;
  final int isjadwal;
  final String statsync;
  final String sales;

  DataUbahkunjungDetail({
    this.tanggal = '',
    this.nopkh = '',
    this.idcust = '',
    this.nonota = '',
    this.idprod = '',
    this.isipeti = 0,
    this.isisatu = 0,
    this.turunpeti = 0,
    this.turunsatu = 0,
    this.bayarpeti = 0,
    this.bayarsatu = 0,
    this.nominal = 0,
    this.bayarnominal = 0,
    this.jenis = '',
    this.isjadwal = 0,
    this.statsync = '',
    this.sales = '',
  });

  factory DataUbahkunjungDetail.fromJson(Map<String, dynamic> json) {
    return DataUbahkunjungDetail(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nopkh: json['nopkh']?.toString().trim() ?? '',
      idcust: json['idcust']?.toString().trim() ?? '',
      nonota: json['nonota']?.toString().trim() ?? '',
      idprod: json['idprod']?.toString().trim() ?? '',
      isipeti: _parseInt(json['isipeti']),
      isisatu: _parseInt(json['isisatu']),
      turunpeti: _parseInt(json['turunpeti']),
      turunsatu: _parseInt(json['turunsatu']),
      bayarpeti: _parseInt(json['bayarpeti']),
      bayarsatu: _parseInt(json['bayarsatu']),
      nominal: _parseInt(json['nominal']),
      bayarnominal: _parseInt(json['bayarnominal']),
      jenis: json['jenis']?.toString().trim() ?? '',
      isjadwal: _parseInt(json['isjadwal']),
      statsync: json['statsync']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nopkh': nopkh,
        'idcust': idcust,
        'nonota': nonota,
        'idprod': idprod,
        'isipeti': isipeti,
        'isisatu': isisatu,
        'turunpeti': turunpeti,
        'turunsatu': turunsatu,
        'bayarpeti': bayarpeti,
        'bayarsatu': bayarsatu,
        'nominal': nominal,
        'bayarnominal': bayarnominal,
        'jenis': jenis,
        'isjadwal': isjadwal,
        'statsync': statsync,
        'sales': sales,
      };

  factory DataUbahkunjungDetail.fromMap(Map<String, dynamic> map) {
    return DataUbahkunjungDetail(
      tanggal: map['tanggal']?.toString() ?? '',
      nopkh: map['nopkh']?.toString() ?? '',
      idcust: map['idcust']?.toString() ?? '',
      nonota: map['nonota']?.toString() ?? '',
      idprod: map['idprod']?.toString() ?? '',
      isipeti: _parseInt(map['isipeti']),
      isisatu: _parseInt(map['isisatu']),
      turunpeti: _parseInt(map['turunpeti']),
      turunsatu: _parseInt(map['turunsatu']),
      bayarpeti: _parseInt(map['bayarpeti']),
      bayarsatu: _parseInt(map['bayarsatu']),
      nominal: _parseInt(map['nominal']),
      bayarnominal: _parseInt(map['bayarnominal']),
      jenis: map['jenis']?.toString() ?? '',
      isjadwal: _parseInt(map['isjadwal']),
      statsync: map['statsync']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nopkh': nopkh,
        'idcust': idcust,
        'nonota': nonota,
        'idprod': idprod,
        'isipeti': isipeti,
        'isisatu': isisatu,
        'turunpeti': turunpeti,
        'turunsatu': turunsatu,
        'bayarpeti': bayarpeti,
        'bayarsatu': bayarsatu,
        'nominal': nominal,
        'bayarnominal': bayarnominal,
        'jenis': jenis,
        'isjadwal': isjadwal,
        'statsync': statsync,
        'sales': sales,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
