class DataLaporanso {
  final String tanggal;
  final String nonota;
  final String daerah;
  final String customer;
  final String produk;
  final int qty;
  final int harga;
  final int poin;
  final String tglKirim;
  final String nokend;
  final String statusKirim;
  final String delnote;

  DataLaporanso({
    this.tanggal = '',
    this.nonota = '',
    this.daerah = '',
    this.customer = '',
    this.produk = '',
    this.qty = 0,
    this.harga = 0,
    this.poin = 0,
    this.tglKirim = '',
    this.nokend = '',
    this.statusKirim = '',
    this.delnote = '',
  });

  factory DataLaporanso.fromJson(Map<String, dynamic> json) {
    return DataLaporanso(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nonota: json['nonota']?.toString().trim() ?? '',
      daerah: json['daerah']?.toString().trim() ?? '',
      customer: json['customer']?.toString().trim() ?? '',
      produk: json['produk']?.toString().trim() ?? '',
      qty: _parseInt(json['qty']),
      harga: _parseInt(json['harga']),
      poin: _parseInt(json['poin']),
      tglKirim: json['tgl_kirim']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      statusKirim: json['status_kirim']?.toString().trim() ?? '',
      delnote: json['delnote']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nonota': nonota,
        'daerah': daerah,
        'customer': customer,
        'produk': produk,
        'qty': qty,
        'harga': harga,
        'poin': poin,
        'tgl_kirim': tglKirim,
        'nokend': nokend,
        'status_kirim': statusKirim,
        'delnote': delnote,
      };

  factory DataLaporanso.fromMap(Map<String, dynamic> map) {
    return DataLaporanso(
      tanggal: map['tanggal']?.toString() ?? '',
      nonota: map['nonota']?.toString() ?? '',
      daerah: map['daerah']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      produk: map['produk']?.toString() ?? '',
      qty: _parseInt(map['qty']),
      harga: _parseInt(map['harga']),
      poin: _parseInt(map['poin']),
      tglKirim: map['tgl_kirim']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      statusKirim: map['status_kirim']?.toString() ?? '',
      delnote: map['delnote']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nonota': nonota,
        'daerah': daerah,
        'customer': customer,
        'produk': produk,
        'qty': qty,
        'harga': harga,
        'poin': poin,
        'tgl_kirim': tglKirim,
        'nokend': nokend,
        'status_kirim': statusKirim,
        'delnote': delnote,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
