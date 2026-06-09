class SelisihEntry {
  final String productId;
  final String productName;
  final int iPcsisi;
  final int iPcsturun;
  final int iSelisih;
  final String? nonotaSelisih; // linked correction order

  SelisihEntry({
    this.productId = '',
    this.productName = '',
    this.iPcsisi = 0,
    this.iPcsturun = 0,
    this.iSelisih = 0,
    this.nonotaSelisih,
  });

  factory SelisihEntry.fromMap(Map<String, dynamic> map) {
    return SelisihEntry(
      productId: map['idprod']?.toString() ?? '',
      productName: map['nama']?.toString() ?? '',
      iPcsisi: _parseInt(map['ipcsisi']),
      iPcsturun: _parseInt(map['ipcsturun']),
      iSelisih: _parseInt(map['iselisih']),
      nonotaSelisih: map['nonota_selisih']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'idprod': productId,
        'nama': productName,
        'ipcsisi': iPcsisi,
        'ipcsturun': iPcsturun,
        'iselisih': iSelisih,
        'nonota_selisih': nonotaSelisih,
      };

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() => 'SelisihEntry($productId, selisih:$iSelisih)';
}
