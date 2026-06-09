class DiskonAkumulasiResult {
  final int totalPoin;
  final int nominalTransaksi;
  final int nominalDiskon;
  final int nominalPakai;
  final int sisa;

  DiskonAkumulasiResult({
    this.totalPoin = 0,
    this.nominalTransaksi = 0,
    this.nominalDiskon = 0,
    this.nominalPakai = 0,
    this.sisa = 0,
  });

  factory DiskonAkumulasiResult.fromMap(Map<String, dynamic> map) {
    return DiskonAkumulasiResult(
      totalPoin: _parseInt(map['total_poin']),
      nominalTransaksi: _parseInt(map['nominal_transaksi']),
      nominalDiskon: _parseInt(map['nominal_diskon']),
      nominalPakai: _parseInt(map['nominal_pakai']),
      sisa: _parseInt(map['sisa']),
    );
  }

  Map<String, dynamic> toMap() => {
        'total_poin': totalPoin,
        'nominal_transaksi': nominalTransaksi,
        'nominal_diskon': nominalDiskon,
        'nominal_pakai': nominalPakai,
        'sisa': sisa,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() =>
      'DiskonAkumulasiResult(poin:$totalPoin, diskon:$nominalDiskon, sisa:$sisa)';
}
