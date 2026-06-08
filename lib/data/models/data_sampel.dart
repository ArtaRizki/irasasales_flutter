class DataSampel {
  final String tgl;
  final String nonota;
  final String kelilingan;
  final String idCust;
  final String daerah;
  final String customer;
  final int totalTransaksi;
  final String statusSync;
  final String sales;
  final String cabang;

  DataSampel({
    this.tgl = '',
    this.nonota = '',
    this.kelilingan = '',
    this.idCust = '',
    this.daerah = '',
    this.customer = '',
    this.totalTransaksi = 0,
    this.statusSync = '',
    this.sales = '',
    this.cabang = '',
  });

  factory DataSampel.fromJson(Map<String, dynamic> json) {
    return DataSampel(
      tgl: json['tgl']?.toString().trim() ?? '',
      nonota: json['nonota']?.toString().trim() ?? '',
      kelilingan: json['kelilingan']?.toString().trim() ?? '',
      idCust: json['id_cust']?.toString().trim() ?? '',
      daerah: json['daerah']?.toString().trim() ?? '',
      customer: json['customer']?.toString().trim() ?? '',
      totalTransaksi: _parseInt(json['total_transaksi']),
      statusSync: json['status_sync']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      cabang: json['cabang']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tgl': tgl,
        'nonota': nonota,
        'kelilingan': kelilingan,
        'id_cust': idCust,
        'daerah': daerah,
        'customer': customer,
        'total_transaksi': totalTransaksi,
        'status_sync': statusSync,
        'sales': sales,
        'cabang': cabang,
      };

  factory DataSampel.fromMap(Map<String, dynamic> map) {
    return DataSampel(
      tgl: map['tgl']?.toString() ?? '',
      nonota: map['nonota']?.toString() ?? '',
      kelilingan: map['kelilingan']?.toString() ?? '',
      idCust: map['id_cust']?.toString() ?? '',
      daerah: map['daerah']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      totalTransaksi: _parseInt(map['total_transaksi']),
      statusSync: map['status_sync']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      cabang: map['cabang']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tgl': tgl,
        'nonota': nonota,
        'kelilingan': kelilingan,
        'id_cust': idCust,
        'daerah': daerah,
        'customer': customer,
        'total_transaksi': totalTransaksi,
        'status_sync': statusSync,
        'sales': sales,
        'cabang': cabang,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
