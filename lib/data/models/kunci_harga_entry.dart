class KunciHargaEntry {
  final String customerId;
  final String productId;
  final int lockedPrice;
  final String lastSync;

  KunciHargaEntry({
    this.customerId = '',
    this.productId = '',
    this.lockedPrice = 0,
    this.lastSync = '',
  });

  factory KunciHargaEntry.fromMap(Map<String, dynamic> map) {
    return KunciHargaEntry(
      customerId: map['id_cust']?.toString() ?? '',
      productId: map['idprod']?.toString() ?? '',
      lockedPrice: _parseInt(map['harga_kunci']),
      lastSync: map['last_sync']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id_cust': customerId,
        'idprod': productId,
        'harga_kunci': lockedPrice,
        'last_sync': lastSync,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() => 'KunciHargaEntry($customerId, $productId, $lockedPrice)';
}
