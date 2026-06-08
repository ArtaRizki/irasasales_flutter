class DataDenominasi {
  final String tanggal;
  final String nokend;
  final String sales;
  final int nota;
  final String createdAt;
  final String printedAt;
  final String jenis;
  final int nominal;
  final int jumlah;
  final int total;

  DataDenominasi({
    this.tanggal = '',
    this.nokend = '',
    this.sales = '',
    this.nota = 0,
    this.createdAt = '',
    this.printedAt = '',
    this.jenis = '',
    this.nominal = 0,
    this.jumlah = 0,
    this.total = 0,
  });

  factory DataDenominasi.fromJson(Map<String, dynamic> json) {
    return DataDenominasi(
      tanggal: json['tanggal']?.toString().trim() ?? '',
      nokend: json['nokend']?.toString().trim() ?? '',
      sales: json['sales']?.toString().trim() ?? '',
      nota: _parseInt(json['nota']),
      createdAt: json['created_at']?.toString().trim() ?? '',
      printedAt: json['printed_at']?.toString().trim() ?? '',
      jenis: json['jenis']?.toString().trim() ?? '',
      nominal: _parseInt(json['nominal']),
      jumlah: _parseInt(json['jumlah']),
      total: _parseInt(json['total']),
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'nota': nota,
        'created_at': createdAt,
        'printed_at': printedAt,
        'jenis': jenis,
        'nominal': nominal,
        'jumlah': jumlah,
        'total': total,
      };

  factory DataDenominasi.fromMap(Map<String, dynamic> map) {
    return DataDenominasi(
      tanggal: map['tanggal']?.toString() ?? '',
      nokend: map['nokend']?.toString() ?? '',
      sales: map['sales']?.toString() ?? '',
      nota: _parseInt(map['nota']),
      createdAt: map['created_at']?.toString() ?? '',
      printedAt: map['printed_at']?.toString() ?? '',
      jenis: map['jenis']?.toString() ?? '',
      nominal: _parseInt(map['nominal']),
      jumlah: _parseInt(map['jumlah']),
      total: _parseInt(map['total']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tanggal': tanggal,
        'nokend': nokend,
        'sales': sales,
        'nota': nota,
        'created_at': createdAt,
        'printed_at': printedAt,
        'jenis': jenis,
        'nominal': nominal,
        'jumlah': jumlah,
        'total': total,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
