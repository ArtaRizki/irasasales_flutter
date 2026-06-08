class CustomerModel {
  final String idCust;
  final String nama;
  final String daerah;
  final String npwp;
  final String telp1;
  final String telp2;
  final String ktpNik;
  final String isRo;
  final String isRoNoo;
  final String jenisHarga;
  final String jenisHargaAlias;

  CustomerModel({
    this.idCust = '',
    this.nama = '',
    this.daerah = '',
    this.npwp = '',
    this.telp1 = '',
    this.telp2 = '',
    this.ktpNik = '',
    this.isRo = '',
    this.isRoNoo = '',
    this.jenisHarga = '',
    this.jenisHargaAlias = '',
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      idCust: json['idcust']?.toString().trim() ?? '',
      nama: json['nama']?.toString().trim() ?? '',
      daerah: json['daerah']?.toString().trim() ?? '',
      npwp: json['npwp']?.toString().trim() ?? '',
      telp1: json['telp1']?.toString().trim() ?? '',
      telp2: json['telp2']?.toString().trim() ?? '',
      ktpNik: json['ktp_nik']?.toString().trim() ?? '',
      isRo: json['is_ro']?.toString().trim() ?? '',
      isRoNoo: json['is_ro_noo']?.toString().trim() ?? '',
      jenisHarga: json['jenis_harga']?.toString().trim() ?? '',
      jenisHargaAlias: json['jenis_harga_alias']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'idcust': idCust,
        'nama': nama,
        'daerah': daerah,
        'npwp': npwp,
        'telp1': telp1,
        'telp2': telp2,
        'ktp_nik': ktpNik,
        'is_ro': isRo,
        'is_ro_noo': isRoNoo,
        'jenis_harga': jenisHarga,
        'jenis_harga_alias': jenisHargaAlias,
      };

  Map<String, dynamic> toMap() => {
        'id_cust': idCust,
        'nama': nama,
        'daerah': daerah,
        'npwp': npwp,
        'telp1': telp1,
        'telp2': telp2,
        'ktp_nik': ktpNik,
        'is_ro': isRo,
        'is_ro_noo': isRoNoo,
        'jenis_harga': jenisHarga,
        'jenis_harga_alias': jenisHargaAlias,
      };

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      idCust: map['id_cust']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      daerah: map['daerah']?.toString() ?? '',
      npwp: map['npwp']?.toString() ?? '',
      telp1: map['telp1']?.toString() ?? '',
      telp2: map['telp2']?.toString() ?? '',
      ktpNik: map['ktp_nik']?.toString() ?? '',
      isRo: map['is_ro']?.toString() ?? '',
      isRoNoo: map['is_ro_noo']?.toString() ?? '',
      jenisHarga: map['jenis_harga']?.toString() ?? '',
      jenisHargaAlias: map['jenis_harga_alias']?.toString() ?? '',
    );
  }

  @override
  String toString() => nama;
}
