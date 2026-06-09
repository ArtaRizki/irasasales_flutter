class LembarKelilinganEntry {
  final String tanggal;
  final String noKendaraan;
  final String productId;
  final String customerId;
  final String kategori; // 'terjual' | 'bs_naik' | 'bs_turun'
  final int qty;
  final int pcs;
  final String nonota;
  final bool matched;

  LembarKelilinganEntry({
    this.tanggal = '',
    this.noKendaraan = '',
    this.productId = '',
    this.customerId = '',
    this.kategori = '',
    this.qty = 0,
    this.pcs = 0,
    this.nonota = '',
    this.matched = false,
  });

  factory LembarKelilinganEntry.fromMap(Map<String, dynamic> map) {
    return LembarKelilinganEntry(
      tanggal: map['tanggal']?.toString() ?? '',
      noKendaraan: map['nokend']?.toString() ?? '',
      productId: map['idprod']?.toString() ?? '',
      customerId: map['id_cust']?.toString() ?? '',
      kategori: map['kategori']?.toString() ?? '',
      qty: _parseInt(map['qty']),
      pcs: _parseInt(map['pcs']),
      nonota: map['nonota']?.toString() ?? '',
      matched: _parseBool(map['matched']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nokend': noKendaraan,
        'idprod': productId,
        'id_cust': customerId,
        'kategori': kategori,
        'qty': qty,
        'pcs': pcs,
        'nonota': nonota,
        'matched': matched ? 1 : 0,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  static bool _parseBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is int) return v != 0;
    final s = v.toString().trim().toLowerCase();
    return s == '1' || s == 'true';
  }

  @override
  String toString() => 'LembarKelilinganEntry($kategori, $productId, qty:$qty)';
}
