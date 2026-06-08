class DataPkb {
  final String nopkb;
  final String tanggal;
  final String idcust;
  final String nama;
  final String ktp;
  final String npwp;
  final String alamatusaha;
  final String alamatrumah;
  final String rtrumah;
  final String rwrumah;
  final String desarumah;
  final String camatrumah;
  final String kabkodyarumah;
  final String daerah;
  final String telp1;
  final String telp2;
  final String carabayar;
  final String statcust;
  final String salespkb;
  final String statsync;
  final String namatoko;
  final String koordinat;

  DataPkb({
    this.nopkb = '',
    this.tanggal = '',
    this.idcust = '',
    this.nama = '',
    this.ktp = '',
    this.npwp = '',
    this.alamatusaha = '',
    this.alamatrumah = '',
    this.rtrumah = '',
    this.rwrumah = '',
    this.desarumah = '',
    this.camatrumah = '',
    this.kabkodyarumah = '',
    this.daerah = '',
    this.telp1 = '',
    this.telp2 = '',
    this.carabayar = '',
    this.statcust = '',
    this.salespkb = '',
    this.statsync = '',
    this.namatoko = '',
    this.koordinat = '',
  });

  factory DataPkb.fromJson(Map<String, dynamic> json) {
    return DataPkb(
      nopkb: json['nopkb']?.toString().trim() ?? '',
      tanggal: json['tanggal']?.toString().trim() ?? '',
      idcust: json['idcust']?.toString().trim() ?? '',
      nama: json['nama']?.toString().trim() ?? '',
      ktp: json['ktp']?.toString().trim() ?? '',
      npwp: json['npwp']?.toString().trim() ?? '',
      alamatusaha: json['alamatusaha']?.toString().trim() ?? '',
      alamatrumah: json['alamatrumah']?.toString().trim() ?? '',
      rtrumah: json['rtrumah']?.toString().trim() ?? '',
      rwrumah: json['rwrumah']?.toString().trim() ?? '',
      desarumah: json['desarumah']?.toString().trim() ?? '',
      camatrumah: json['camatrumah']?.toString().trim() ?? '',
      kabkodyarumah: json['kabkodyarumah']?.toString().trim() ?? '',
      daerah: json['daerah']?.toString().trim() ?? '',
      telp1: json['telp1']?.toString().trim() ?? '',
      telp2: json['telp2']?.toString().trim() ?? '',
      carabayar: json['carabayar']?.toString().trim() ?? '',
      statcust: json['statcust']?.toString().trim() ?? '',
      salespkb: json['salespkb']?.toString().trim() ?? '',
      statsync: json['statsync']?.toString().trim() ?? '',
      namatoko: json['namatoko']?.toString().trim() ?? '',
      koordinat: json['koordinat']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'nopkb': nopkb,
        'tanggal': tanggal,
        'idcust': idcust,
        'nama': nama,
        'ktp': ktp,
        'npwp': npwp,
        'alamatusaha': alamatusaha,
        'alamatrumah': alamatrumah,
        'rtrumah': rtrumah,
        'rwrumah': rwrumah,
        'desarumah': desarumah,
        'camatrumah': camatrumah,
        'kabkodyarumah': kabkodyarumah,
        'daerah': daerah,
        'telp1': telp1,
        'telp2': telp2,
        'carabayar': carabayar,
        'statcust': statcust,
        'salespkb': salespkb,
        'statsync': statsync,
        'namatoko': namatoko,
        'koordinat': koordinat,
      };

  factory DataPkb.fromMap(Map<String, dynamic> map) {
    return DataPkb(
      nopkb: map['nopkb']?.toString() ?? '',
      tanggal: map['tanggal']?.toString() ?? '',
      idcust: map['idcust']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      ktp: map['ktp']?.toString() ?? '',
      npwp: map['npwp']?.toString() ?? '',
      alamatusaha: map['alamatusaha']?.toString() ?? '',
      alamatrumah: map['alamatrumah']?.toString() ?? '',
      rtrumah: map['rtrumah']?.toString() ?? '',
      rwrumah: map['rwrumah']?.toString() ?? '',
      desarumah: map['desarumah']?.toString() ?? '',
      camatrumah: map['camatrumah']?.toString() ?? '',
      kabkodyarumah: map['kabkodyarumah']?.toString() ?? '',
      daerah: map['daerah']?.toString() ?? '',
      telp1: map['telp1']?.toString() ?? '',
      telp2: map['telp2']?.toString() ?? '',
      carabayar: map['carabayar']?.toString() ?? '',
      statcust: map['statcust']?.toString() ?? '',
      salespkb: map['salespkb']?.toString() ?? '',
      statsync: map['statsync']?.toString() ?? '',
      namatoko: map['namatoko']?.toString() ?? '',
      koordinat: map['koordinat']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'nopkb': nopkb,
        'tanggal': tanggal,
        'idcust': idcust,
        'nama': nama,
        'ktp': ktp,
        'npwp': npwp,
        'alamatusaha': alamatusaha,
        'alamatrumah': alamatrumah,
        'rtrumah': rtrumah,
        'rwrumah': rwrumah,
        'desarumah': desarumah,
        'camatrumah': camatrumah,
        'kabkodyarumah': kabkodyarumah,
        'daerah': daerah,
        'telp1': telp1,
        'telp2': telp2,
        'carabayar': carabayar,
        'statcust': statcust,
        'salespkb': salespkb,
        'statsync': statsync,
        'namatoko': namatoko,
        'koordinat': koordinat,
      };
}
