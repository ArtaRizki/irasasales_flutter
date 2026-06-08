class KelilinganModel {
  final String login;
  final String nama;
  final String sandi;
  final String tingkat;
  final String kel;
  final String initial;
  final String noktp;
  final String nohp;
  final String cabang;

  KelilinganModel({
    this.login = '',
    this.nama = '',
    this.sandi = '',
    this.tingkat = '',
    this.kel = '',
    this.initial = '',
    this.noktp = '',
    this.nohp = '',
    this.cabang = '',
  });

  factory KelilinganModel.fromJson(Map<String, dynamic> json) {
    return KelilinganModel(
      login: json['login']?.toString().trim() ?? '',
      nama: json['nama']?.toString().trim() ?? '',
      sandi: json['sandi']?.toString().trim() ?? '',
      tingkat: json['tingkat']?.toString().trim() ?? '',
      kel: json['kel']?.toString().trim() ?? '',
      initial: json['initial']?.toString().trim() ?? '',
      noktp: json['noktp']?.toString().trim() ?? '',
      nohp: json['nohp']?.toString().trim() ?? '',
      cabang: json['cabang']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'login': login,
        'nama': nama,
        'sandi': sandi,
        'tingkat': tingkat,
        'kel': kel,
        'initial': initial,
        'noktp': noktp,
        'nohp': nohp,
        'cabang': cabang,
      };

  factory KelilinganModel.fromMap(Map<String, dynamic> map) {
    return KelilinganModel(
      login: map['login']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      sandi: map['sandi']?.toString() ?? '',
      tingkat: map['tingkat']?.toString() ?? '',
      kel: map['kel']?.toString() ?? '',
      initial: map['initial']?.toString() ?? '',
      noktp: map['noktp']?.toString() ?? '',
      nohp: map['nohp']?.toString() ?? '',
      cabang: map['cabang']?.toString() ?? '',
    );
  }

  bool get isAdmin => kel == '*';

  @override
  String toString() => nama;
}
