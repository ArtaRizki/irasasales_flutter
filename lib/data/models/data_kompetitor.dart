class DataKompetitor {
  final String tanggal;
  final String idcust;
  final String customer;
  final String produk;
  final int harga;
  final int qty;
  final String sales;
  final String statusSync;

  DataKompetitor({
    this.tanggal = '',
    this.idcust = '',
    this.customer = '',
    this.produk = '',
    this.harga = 0,
    this.qty = 0,
    this.sales = '',
    this.statusSync = '',
  });

  factory DataKompetitor.fromJson(Map<String, dynamic> json) {
    return DataKompetitor(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      idcust: json['idcust']?.toString().trim() ?? '',
      customer: json['customer']?.toString().trim() ?? '',
      produk: json['produk']?.toString().trim() ?? '',
      harga: _parseInt(json['harga']),
      qty: _parseInt(json['qty']),
      sales: json['sales']?.toString().trim() ?? '',
      statusSync: json['status_sync']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'idcust': idcust,
        'customer': customer,
        'produk': produk,
        'harga': harga,
        'qty': qty,
        'sales': sales,
        'status_sync': statusSync,
      };

  factory DataKompetitor.fromMap(Map<String, dynamic> map) {
    return DataKompetitor(
      tanggal: map['tanggal']?.toString() ?? '',
      idcust: map['idcust']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      produk: map['produk']?.toString() ?? '',
      harga: _parseInt(map['harga']),
      qty: _parseInt(map['qty']),
      sales: map['sales']?.toString() ?? '',
      statusSync: map['status_sync']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'idcust': idcust,
        'customer': customer,
        'produk': produk,
        'harga': harga,
        'qty': qty,
        'sales': sales,
        'status_sync': statusSync,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
