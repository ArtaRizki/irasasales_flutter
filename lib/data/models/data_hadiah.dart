class DataHadiah {
  final String tanggal;
  final String idcust;
  final String customer;
  final String sales;
  final String item;
  final int qty;
  final String statusSync;

  DataHadiah({
    this.tanggal = '',
    this.idcust = '',
    this.customer = '',
    this.sales = '',
    this.item = '',
    this.qty = 0,
    this.statusSync = '',
  });

  factory DataHadiah.fromJson(Map<String, dynamic> json) {
    return DataHadiah(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      idcust: json['idcust']?.toString().trim() ?? '',
      customer: json['customer']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      item: json['item']?.toString().trim() ?? '',
      qty: _parseInt(json['qty']),
      statusSync: json['status_sync']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'idcust': idcust,
        'customer': customer,
        'sales': sales,
        'item': item,
        'qty': qty,
        'status_sync': statusSync,
      };

  factory DataHadiah.fromMap(Map<String, dynamic> map) {
    return DataHadiah(
      tanggal: map['tanggal']?.toString() ?? '',
      idcust: map['idcust']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      item: map['item']?.toString() ?? '',
      qty: _parseInt(map['qty']),
      statusSync: map['status_sync']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'idcust': idcust,
        'customer': customer,
        'sales': sales,
        'item': item,
        'qty': qty,
        'status_sync': statusSync,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
