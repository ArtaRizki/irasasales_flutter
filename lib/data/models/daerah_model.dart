class DaerahModel {
  final String idDaerah;
  final String daerah;
  final int nminggu;

  DaerahModel({
    this.idDaerah = '',
    this.daerah = '',
    this.nminggu = 0,
  });

  factory DaerahModel.fromJson(Map<String, dynamic> json) {
    return DaerahModel(
      idDaerah: json['iddaerah']?.toString().trim() ?? '',
      daerah: json['daerah']?.toString().trim() ?? '',
      nminggu: _parseInt(json['nminggu']),
    );
  }

  Map<String, dynamic> toMap() => {
        'iddaerah': idDaerah,
        'daerah': daerah,
        'nminggu': nminggu,
      };

  factory DaerahModel.fromMap(Map<String, dynamic> map) {
    return DaerahModel(
      idDaerah: map['iddaerah']?.toString() ?? '',
      daerah: map['daerah']?.toString() ?? '',
      nminggu: _parseInt(map['nminggu']),
    );
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }

  @override
  String toString() => daerah;
}
