class DataTarget2Global {
  final String bulan;
  final String tahun;
  final String sales;
  final String metrik;
  final int target;
  final int actual;
  final double percentage;

  DataTarget2Global({
    this.bulan = '',
    this.tahun = '',
    this.sales = '',
    this.metrik = '',
    this.target = 0,
    this.actual = 0,
    this.percentage = 0.0,
  });

  factory DataTarget2Global.fromJson(Map<String, dynamic> json) {
    return DataTarget2Global(
      bulan: json['bulan']?.toString().trim() ?? '',
      tahun: json['tahun']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      metrik: json['metrik']?.toString().trim() ?? '',
      target: _parseInt(json['target']),
      actual: _parseInt(json['actual']),
      percentage: _parseDouble(json['percentage']),
    );
  }

  Map<String, dynamic> toJson() => {
        'bulan': bulan,
        'tahun': tahun,
        'sales': sales,
        'metrik': metrik,
        'target': target,
        'actual': actual,
        'percentage': percentage,
      };

  factory DataTarget2Global.fromMap(Map<String, dynamic> map) {
    return DataTarget2Global(
      bulan: map['bulan']?.toString() ?? '',
      tahun: map['tahun']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      metrik: map['metrik']?.toString() ?? '',
      target: _parseInt(map['target']),
      actual: _parseInt(map['actual']),
      percentage: _parseDouble(map['percentage']),
    );
  }

  Map<String, dynamic> toMap() => {
        'bulan': bulan,
        'tahun': tahun,
        'sales': sales,
        'metrik': metrik,
        'target': target,
        'actual': actual,
        'percentage': percentage,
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

class DataTarget2Poin {
  final String bulan;
  final String tahun;
  final String sales;
  final int targetPoin;
  final int actualPoin;
  final double percentage;

  DataTarget2Poin({
    this.bulan = '',
    this.tahun = '',
    this.sales = '',
    this.targetPoin = 0,
    this.actualPoin = 0,
    this.percentage = 0.0,
  });

  factory DataTarget2Poin.fromJson(Map<String, dynamic> json) {
    return DataTarget2Poin(
      bulan: json['bulan']?.toString().trim() ?? '',
      tahun: json['tahun']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      targetPoin: _parseInt(json['target_poin']),
      actualPoin: _parseInt(json['actual_poin']),
      percentage: _parseDouble(json['percentage']),
    );
  }

  Map<String, dynamic> toJson() => {
        'bulan': bulan,
        'tahun': tahun,
        'sales': sales,
        'target_poin': targetPoin,
        'actual_poin': actualPoin,
        'percentage': percentage,
      };

  factory DataTarget2Poin.fromMap(Map<String, dynamic> map) {
    return DataTarget2Poin(
      bulan: map['bulan']?.toString() ?? '',
      tahun: map['tahun']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      targetPoin: _parseInt(map['target_poin']),
      actualPoin: _parseInt(map['actual_poin']),
      percentage: _parseDouble(map['percentage']),
    );
  }

  Map<String, dynamic> toMap() => {
        'bulan': bulan,
        'tahun': tahun,
        'sales': sales,
        'target_poin': targetPoin,
        'actual_poin': actualPoin,
        'percentage': percentage,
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

class DataTarget2PoinKategori {
  final String kategori;
  final int targetPoin;
  final int actualPoin;
  final double percentage;
  final int insentif;

  DataTarget2PoinKategori({
    this.kategori = '',
    this.targetPoin = 0,
    this.actualPoin = 0,
    this.percentage = 0.0,
    this.insentif = 0,
  });

  factory DataTarget2PoinKategori.fromJson(Map<String, dynamic> json) {
    return DataTarget2PoinKategori(
      kategori: json['kategori']?.toString().trim() ?? '',
      targetPoin: _parseInt(json['target_poin']),
      actualPoin: _parseInt(json['actual_poin']),
      percentage: _parseDouble(json['percentage']),
      insentif: _parseInt(json['insentif']),
    );
  }

  Map<String, dynamic> toJson() => {
        'kategori': kategori,
        'target_poin': targetPoin,
        'actual_poin': actualPoin,
        'percentage': percentage,
        'insentif': insentif,
      };

  factory DataTarget2PoinKategori.fromMap(Map<String, dynamic> map) {
    return DataTarget2PoinKategori(
      kategori: map['kategori']?.toString() ?? '',
      targetPoin: _parseInt(map['target_poin']),
      actualPoin: _parseInt(map['actual_poin']),
      percentage: _parseDouble(map['percentage']),
      insentif: _parseInt(map['insentif']),
    );
  }

  Map<String, dynamic> toMap() => {
        'kategori': kategori,
        'target_poin': targetPoin,
        'actual_poin': actualPoin,
        'percentage': percentage,
        'insentif': insentif,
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

class DataTarget2PoinProduk {
  final String idprod;
  final String nama;
  final String sub;
  final int targetPoin;
  final int actualPoin;

  DataTarget2PoinProduk({
    this.idprod = '',
    this.nama = '',
    this.sub = '',
    this.targetPoin = 0,
    this.actualPoin = 0,
  });

  factory DataTarget2PoinProduk.fromJson(Map<String, dynamic> json) {
    return DataTarget2PoinProduk(
      idprod: json['idprod']?.toString().trim() ?? '',
      nama: json['nama']?.toString().trim() ?? '',
      sub: json['sub']?.toString().trim() ?? '',
      targetPoin: _parseInt(json['target_poin']),
      actualPoin: _parseInt(json['actual_poin']),
    );
  }

  Map<String, dynamic> toJson() => {
        'idprod': idprod,
        'nama': nama,
        'sub': sub,
        'target_poin': targetPoin,
        'actual_poin': actualPoin,
      };

  factory DataTarget2PoinProduk.fromMap(Map<String, dynamic> map) {
    return DataTarget2PoinProduk(
      idprod: map['idprod']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      sub: map['sub']?.toString() ?? '',
      targetPoin: _parseInt(map['target_poin']),
      actualPoin: _parseInt(map['actual_poin']),
    );
  }

  Map<String, dynamic> toMap() => {
        'idprod': idprod,
        'nama': nama,
        'sub': sub,
        'target_poin': targetPoin,
        'actual_poin': actualPoin,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}

class DataTarget2Customer {
  final String idcust;
  final String nama;
  final int target;
  final int actual;

  DataTarget2Customer({
    this.idcust = '',
    this.nama = '',
    this.target = 0,
    this.actual = 0,
  });

  factory DataTarget2Customer.fromJson(Map<String, dynamic> json) {
    return DataTarget2Customer(
      idcust: json['idcust']?.toString().trim() ?? '',
      nama: json['nama']?.toString().trim() ?? '',
      target: _parseInt(json['target']),
      actual: _parseInt(json['actual']),
    );
  }

  Map<String, dynamic> toJson() => {
        'idcust': idcust,
        'nama': nama,
        'target': target,
        'actual': actual,
      };

  factory DataTarget2Customer.fromMap(Map<String, dynamic> map) {
    return DataTarget2Customer(
      idcust: map['idcust']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      target: _parseInt(map['target']),
      actual: _parseInt(map['actual']),
    );
  }

  Map<String, dynamic> toMap() => {
        'idcust': idcust,
        'nama': nama,
        'target': target,
        'actual': actual,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}

class DataTarget2Produk {
  final String idprod;
  final String nama;
  final int capaian;

  DataTarget2Produk({
    this.idprod = '',
    this.nama = '',
    this.capaian = 0,
  });

  factory DataTarget2Produk.fromJson(Map<String, dynamic> json) {
    return DataTarget2Produk(
      idprod: json['idprod']?.toString().trim() ?? '',
      nama: json['nama']?.toString().trim() ?? '',
      capaian: _parseInt(json['capaian']),
    );
  }

  Map<String, dynamic> toJson() => {
        'idprod': idprod,
        'nama': nama,
        'capaian': capaian,
      };

  factory DataTarget2Produk.fromMap(Map<String, dynamic> map) {
    return DataTarget2Produk(
      idprod: map['idprod']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      capaian: _parseInt(map['capaian']),
    );
  }

  Map<String, dynamic> toMap() => {
        'idprod': idprod,
        'nama': nama,
        'capaian': capaian,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
