class PromoHargaTrack {
  final String tanggal;
  final String customerId;
  final String productId;
  final String kelilingan;
  final int promoQty;
  final String nonota;

  PromoHargaTrack({
    this.tanggal = '',
    this.customerId = '',
    this.productId = '',
    this.kelilingan = '',
    this.promoQty = 0,
    this.nonota = '',
  });

  factory PromoHargaTrack.fromMap(Map<String, dynamic> map) {
    return PromoHargaTrack(
      tanggal: map['tanggal']?.toString() ?? '',
      customerId: map['id_cust']?.toString() ?? '',
      productId: map['idprod']?.toString() ?? '',
      kelilingan: map['kelilingan']?.toString() ?? '',
      promoQty: _parseInt(map['promo_qty']),
      nonota: map['nonota']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'id_cust': customerId,
        'idprod': productId,
        'kelilingan': kelilingan,
        'promo_qty': promoQty,
        'nonota': nonota,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() =>
      'PromoHargaTrack($customerId, $productId, qty:$promoQty)';
}
