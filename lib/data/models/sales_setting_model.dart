/// Response model for the salesSetting sync endpoint.
class SalesSettingModel {
  final String namaSales;
  final String kel;
  final String cabang;
  final String tampilSetting;

  SalesSettingModel({
    this.namaSales = '',
    this.kel = '',
    this.cabang = '',
    this.tampilSetting = '',
  });

  factory SalesSettingModel.fromJson(Map<String, dynamic> json) {
    return SalesSettingModel(
      namaSales: json['namasales']?.toString().trim() ?? '',
      kel: json['kel']?.toString().trim() ?? '',
      cabang: json['cabang']?.toString().trim() ?? '',
      tampilSetting: json['tampil_setting']?.toString().trim() ?? '',
    );
  }
}

/// Response model for the salesInit endpoint.
class SalesInitModel {
  final String salesVer;
  final String nohpServer;
  final List<KendaraanInitModel> kendaraan;

  SalesInitModel({
    this.salesVer = '',
    this.nohpServer = '',
    this.kendaraan = const [],
  });

  factory SalesInitModel.fromJson(Map<String, dynamic> json) {
    List<KendaraanInitModel> kendaraanList = [];
    if (json['kendaraan'] != null && json['kendaraan'] is List) {
      kendaraanList = (json['kendaraan'] as List)
          .map((k) => KendaraanInitModel.fromJson(k))
          .toList();
    }
    return SalesInitModel(
      salesVer: json['sales_ver']?.toString().trim() ?? '',
      nohpServer: json['nohp_server']?.toString().trim() ?? '',
      kendaraan: kendaraanList,
    );
  }
}

class KendaraanInitModel {
  final String nokend;
  final String driver;
  final String cabang;

  KendaraanInitModel({this.nokend = '', this.driver = '', this.cabang = ''});

  factory KendaraanInitModel.fromJson(Map<String, dynamic> json) {
    return KendaraanInitModel(
      nokend: json['nokend']?.toString().trim() ?? '',
      driver: json['driver']?.toString().trim() ?? '',
      cabang: json['cabang']?.toString().trim() ?? '',
    );
  }
}
