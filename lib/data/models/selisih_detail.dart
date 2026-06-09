/// Detail breakdown for a single product's discrepancy (barang turun).
///
/// Used by SelisihManager.fetchDetail to provide product-level
/// loaded vs. delivered quantity detail from the API or local fallback.
class SelisihDetail {
  final String productId;
  final String productName;
  final int iPcsisi;
  final int iPcsturun;
  final int iSelisih;
  final String noKendaraan;
  final String tanggal;

  SelisihDetail({
    this.productId = '',
    this.productName = '',
    this.iPcsisi = 0,
    this.iPcsturun = 0,
    this.iSelisih = 0,
    this.noKendaraan = '',
    this.tanggal = '',
  });

  factory SelisihDetail.fromMap(Map<String, dynamic> map) {
    final pcsisi = _parseInt(map['ipcsisi']);
    final pcsturun = _parseInt(map['ipcsturun']);
    return SelisihDetail(
      productId: map['idprod']?.toString() ?? '',
      productName: map['nama']?.toString() ?? '',
      iPcsisi: pcsisi,
      iPcsturun: pcsturun,
      iSelisih: pcsisi - pcsturun,
      noKendaraan: map['nokend']?.toString() ?? '',
      tanggal: map['tanggal']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'idprod': productId,
        'nama': productName,
        'ipcsisi': iPcsisi,
        'ipcsturun': iPcsturun,
        'iselisih': iSelisih,
        'nokend': noKendaraan,
        'tanggal': tanggal,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() =>
      'SelisihDetail($productId, isi:$iPcsisi, turun:$iPcsturun, selisih:$iSelisih)';
}
