class ProdukModel {
  final String idProd;
  final String kategori;
  final int harga;
  final int hargaSpreader;
  final int hargaModern;
  final int isipeti;
  final int isiperball;
  final int poin;
  final String poinMulai;
  final int poinRentang;
  final int poinPromo;
  final int poinBerlaku;
  final String nama;
  final int hargalama;
  final int hargalamaSpreader;
  final int hargalamaModern;
  final String hargamulai;
  final String hargaper;
  final String hargapromo;
  final int hargafree;
  final String hargafreeper;
  final double tonage;
  final String accHargamulai;

  ProdukModel({
    this.idProd = '',
    this.kategori = '',
    this.harga = 0,
    this.hargaSpreader = 0,
    this.hargaModern = 0,
    this.isipeti = 0,
    this.isiperball = 0,
    this.poin = 0,
    this.poinMulai = '',
    this.poinRentang = 0,
    this.poinPromo = 0,
    this.poinBerlaku = 0,
    this.nama = '',
    this.hargalama = 0,
    this.hargalamaSpreader = 0,
    this.hargalamaModern = 0,
    this.hargamulai = '',
    this.hargaper = '',
    this.hargapromo = '',
    this.hargafree = 0,
    this.hargafreeper = '',
    this.tonage = 0.0,
    this.accHargamulai = '',
  });

  factory ProdukModel.fromJson(Map<String, dynamic> json) {
    return ProdukModel(
      idProd: json['idprod']?.toString().trim() ?? '',
      kategori: json['kategori']?.toString().trim() ?? '',
      harga: _parseInt(json['harga']),
      hargaSpreader: _parseInt(json['harga_spreader']),
      hargaModern: _parseInt(json['harga_modern']),
      isipeti: _parseInt(json['isipeti']),
      isiperball: _parseInt(json['isiperball']),
      poin: _parseInt(json['poin']),
      poinMulai: json['poinmulai']?.toString().trim() ?? '',
      poinRentang: _parseInt(json['poinrentang']),
      poinPromo: _parseInt(json['poinpromo']),
      poinBerlaku: _parseInt(json['poinberlaku']),
      nama: json['nama']?.toString().trim() ?? '',
      hargalama: _parseInt(json['hargalama']),
      hargalamaSpreader: _parseInt(json['hargalama_spreader']),
      hargalamaModern: _parseInt(json['hargalama_modern']),
      hargamulai: json['hargamulai']?.toString().trim() ?? '',
      hargaper: json['hargaper']?.toString().trim() ?? '',
      hargapromo: json['hargapromo']?.toString().trim() ?? '',
      hargafree: _parseInt(json['hargafree']),
      hargafreeper: json['hargafreeper']?.toString().trim() ?? '',
      tonage: _parseDouble(json['tonage']),
      accHargamulai: json['acc_hargamulai']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'idprod': idProd,
        'kategori': kategori,
        'harga': harga,
        'harga_spreader': hargaSpreader,
        'harga_modern': hargaModern,
        'isipeti': isipeti,
        'isiperball': isiperball,
        'poin': poin,
        'poinmulai': poinMulai,
        'poinrentang': poinRentang,
        'poinpromo': poinPromo,
        'poinberlaku': poinBerlaku,
        'nama': nama,
        'hargalama': hargalama,
        'hargalama_spreader': hargalamaSpreader,
        'hargalama_modern': hargalamaModern,
        'hargamulai': hargamulai,
        'hargaper': hargaper,
        'hargapromo': hargapromo,
        'hargafree': hargafree,
        'hargafreeper': hargafreeper,
        'tonage': tonage,
        'acc_hargamulai': accHargamulai,
      };

  factory ProdukModel.fromMap(Map<String, dynamic> map) {
    return ProdukModel(
      idProd: map['idprod']?.toString() ?? '',
      kategori: map['kategori']?.toString() ?? '',
      harga: _parseInt(map['harga']),
      hargaSpreader: _parseInt(map['harga_spreader']),
      hargaModern: _parseInt(map['harga_modern']),
      isipeti: _parseInt(map['isipeti']),
      isiperball: _parseInt(map['isiperball']),
      poin: _parseInt(map['poin']),
      poinMulai: map['poinmulai']?.toString() ?? '',
      poinRentang: _parseInt(map['poinrentang']),
      poinPromo: _parseInt(map['poinpromo']),
      poinBerlaku: _parseInt(map['poinberlaku']),
      nama: map['nama']?.toString() ?? '',
      hargalama: _parseInt(map['hargalama']),
      hargalamaSpreader: _parseInt(map['hargalama_spreader']),
      hargalamaModern: _parseInt(map['hargalama_modern']),
      hargamulai: map['hargamulai']?.toString() ?? '',
      hargaper: map['hargaper']?.toString() ?? '',
      hargapromo: map['hargapromo']?.toString() ?? '',
      hargafree: _parseInt(map['hargafree']),
      hargafreeper: map['hargafreeper']?.toString() ?? '',
      tonage: _parseDouble(map['tonage']),
      accHargamulai: map['acc_hargamulai']?.toString() ?? '',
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

  @override
  String toString() => idProd;
}
