import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import '../models/models.dart';

/// API provider mirroring ApiInterface.java + ApiClient.java from the Java app.
/// Uses Dio for HTTP instead of Retrofit.
class ApiProvider {
  late Dio _dio;

  /// Base URL is configured at login time from tb_setting drv_prd/drv_dev values.
  /// If api_dev == "Aktif", uses drv_dev. Otherwise uses drv_prd.
  /// Default: the production Lumen server.
  String _baseUrl = 'http://api.irasa.co.id/';

  ApiProvider() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ));

    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  /// Set the base URL dynamically (called after reading settings).
  /// Accepts either a full URL (from drv_prd/drv_dev) or domain:port pair.
  void setBaseUrl(String domainOrUrl, [String? port]) {
    if (domainOrUrl.startsWith('http://') || domainOrUrl.startsWith('https://')) {
      _baseUrl = domainOrUrl.endsWith('/') ? domainOrUrl : '$domainOrUrl/';
    } else if (port != null && port.isNotEmpty) {
      _baseUrl = 'http://$domainOrUrl:$port/';
    } else {
      _baseUrl = 'http://$domainOrUrl/';
    }
    _dio.options.baseUrl = _baseUrl;
  }

  String get baseUrl => _baseUrl;

  // ═══════════════════════════════════════════════════════════════
  // LOGIN & SYNC ENDPOINTS
  // Mapped from ApiInterface.java
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/sinkron/salessetting?hp={hp}
  Future<SalesSettingModel?> syncSalesSetting(String hp) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/sinkron/salessetting',
        queryParameters: {'hp': hp},
      );
      if (response.data != null) {
        return SalesSettingModel.fromJson(response.data);
      }
    } on DioException catch (e) {
      _handleError('syncSalesSetting', e);
    }
    return null;
  }

  /// POST salesapp/guest/init
  Future<SalesInitModel?> salesInit(
      String tanggal, String hp, String nama, String versionHp) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/init',
        data: {
          'tanggal': tanggal,
          'nohp': hp,
          'sales': nama,
          'versi_apk': versionHp,
        },
      );
      if (response.data != null) {
        return SalesInitModel.fromJson(response.data);
      }
    } on DioException catch (e) {
      _handleError('salesInit', e);
    }
    return null;
  }

  /// GET salesapp/guest/sinkron/daerah
  Future<List<DaerahModel>> syncDaerah() async {
    try {
      final response = await _dio.get('salesapp/guest/sinkron/daerah');
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DaerahModel.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('syncDaerah', e);
    }
    return [];
  }

  /// GET salesapp/guest/sinkron/diskon?tanggal={tanggal}
  Future<List<DiskonModel>> syncDiskon(String tanggal) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/sinkron/diskon',
        queryParameters: {'tanggal': tanggal},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DiskonModel.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('syncDiskon', e);
    }
    return [];
  }

  /// GET salesapp/guest/sinkron/produkspreader?tanggal={tanggal}
  Future<List<ProdukModel>> syncProduk(String tanggal) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/sinkron/produkspreader',
        queryParameters: {'tanggal': tanggal},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => ProdukModel.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('syncProduk', e);
    }
    return [];
  }

  /// GET salesapp/guest/sinkron/kelilingan
  Future<List<KelilinganModel>> syncKelilingan() async {
    try {
      final response = await _dio.get('salesapp/guest/sinkron/kelilingan');
      if (response.data != null) {
        // The Java app wraps this in DataListKelilingan with a 'data' field
        final List<dynamic> list =
            response.data is Map ? (response.data['data'] ?? []) : response.data;
        return list.map((j) => KelilinganModel.fromJson(j)).toList();
      }
    } on DioException catch (e) {
      _handleError('syncKelilingan', e);
    }
    return [];
  }

  /// GET salesapp/guest/sinkron/customer?daerah={daerah}
  Future<List<CustomerModel>> syncCustomer(String daerah) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/sinkron/customer',
        queryParameters: {'daerah': daerah},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => CustomerModel.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('syncCustomer', e);
    }
    return [];
  }

  /// GET salesapp/guest/sinkron/bankcust
  Future<List<String>> syncBankCust() async {
    try {
      final response = await _dio.get('salesapp/guest/sinkron/bankcust');
      if (response.data != null && response.data is List) {
        return (response.data as List).map((j) => j.toString()).toList();
      }
    } on DioException catch (e) {
      _handleError('syncBankCust', e);
    }
    return [];
  }

  /// GET salesapp/guest/sinkron/bankjual
  Future<List<Map<String, dynamic>>> syncBankJual() async {
    try {
      final response = await _dio.get('salesapp/guest/sinkron/bankjual');
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => Map<String, dynamic>.from(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('syncBankJual', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // KUNCI HARGA (PRICE LOCK) ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/customer/kunci-harga?id_cust={customerId}
  Future<List<Map<String, dynamic>>?> getKunciHargaCust(String customerId) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/customer/kunci-harga',
        queryParameters: {'id_cust': customerId},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => Map<String, dynamic>.from(j))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      _handleError('getKunciHargaCust', e);
    }
    return null;
  }

  /// POST salesapp/guest/customer/kunci-harga
  Future<bool> postKunciHargaCust(
      String customerId, String productId, int price) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/customer/kunci-harga',
        data: {
          'id_cust': customerId,
          'idprod': productId,
          'harga_kunci': price,
        },
      );
      if (response.data != null && response.data is Map) {
        return response.data['success'] == true;
      }
    } on DioException catch (e) {
      _handleError('postKunciHargaCust', e);
    }
    return false;
  }

  // ═══════════════════════════════════════════════════════════════
  // LEMBAR KELILINGAN (ROUTE SHEET) ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/lembar-kelilingan?tanggal={tanggal}&nokend={nokend}
  Future<List<Map<String, dynamic>>> getListLembarKelilingan(
      String tanggal, String noKendaraan) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/lembar-kelilingan',
        queryParameters: {'tanggal': tanggal, 'nokend': noKendaraan},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => Map<String, dynamic>.from(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getListLembarKelilingan', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // SELISIH / BARANG TURUN ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/barang-turun/detail?idprod={idprod}&nokend={nokend}
  Future<Map<String, dynamic>?> ambilBarangTurunDetail(
      String productId, String noKendaraan) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/barang-turun/detail',
        queryParameters: {'idprod': productId, 'nokend': noKendaraan},
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('ambilBarangTurunDetail', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // SALES ORDER & DISK STATUS ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/customer/check-active-disk?tanggal={tanggal}
  Future<Map<String, dynamic>?> getDiskonStatus(String tanggal) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/customer/check-active-disk',
        queryParameters: {'tanggal': tanggal},
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('getDiskonStatus', e);
    }
    return null;
  }

  /// GET salesapp/guest/kendaraan?tanggal={tanggal}&sales={sales}
  Future<List<KendaraanInitModel>> getNoKendaraan(String tanggal, String sales) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/kendaraan',
        queryParameters: {'tanggal': tanggal, 'sales': sales},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => KendaraanInitModel.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getNoKendaraan', e);
    }
    return [];
  }

  /// GET salesapp/guest/master-setting?setting={setting}
  Future<String> getMasterSetting(String setting) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/master-setting',
        queryParameters: {'setting': setting},
      );
      if (response.data != null && response.data is Map) {
        return response.data['note']?.toString() ?? '';
      }
    } on DioException catch (e) {
      _handleError('getMasterSetting', e);
    }
    return '';
  }

  /// POST salesapp/guest/set-nohp
  Future<String> setNoHP(String tanggal, String nohp, String sales) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/set-nohp',
        data: {
          'tanggal': tanggal,
          'nohp': nohp,
          'sales': sales,
        },
      );
      if (response.data != null && response.data is Map) {
        return response.data['nohp_server']?.toString() ?? '';
      }
    } on DioException catch (e) {
      _handleError('setNoHP', e);
    }
    return '';
  }

  /// POST salesapp/guest/set-versi-apk
  Future<bool> setVersiAPK(String credential, String versiApk) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/set-versi-apk',
        data: {
          'credential': credential,
          'versi_apk': versiApk,
        },
      );
      if (response.data != null && response.data is Map) {
        return response.data['success'] == true;
      }
    } on DioException catch (e) {
      _handleError('setVersiAPK', e);
    }
    return false;
  }

  /// POST driverapp/guest/order/check-confirm-batch
  Future<ConfirmBatchResponse?> checkConfirmBatch(List<String> nonotas) async {
    try {
      final joined = nonotas.join(',');
      final response = await _dio.post(
        'driverapp/guest/order/check-confirm-batch',
        data: {
          'nonotas': joined,
        },
      );
      if (response.data != null) {
        return ConfirmBatchResponse.fromJson(response.data);
      }
    } on DioException catch (e) {
      _handleError('checkConfirmBatch', e);
    }
    return null;
  }

  /// POST salesapp/guest/salesorder/sync
  Future<Map<String, dynamic>?> syncOrder(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/salesorder/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncOrder', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // DISKON AKUMULASI ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// POST salesapp/guest/customer/hit-diskon-akumulasi
  /// Fetches accumulated discount breakdown for a customer.
  Future<Map<String, dynamic>?> hitDiskonAkumulasi(String customerId) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/customer/hit-diskon-akumulasi',
        data: {'id_cust': customerId},
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('hitDiskonAkumulasi', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // SAMPLE ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// POST salesapp/guest/sampel/sync
  Future<Map<String, dynamic>?> syncSampel(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/sampel/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncSampel', e);
    }
    return null;
  }

  /// GET salesapp/guest/sampel/confirm?tanggal={tanggal}&sales={sales}
  Future<List<Map<String, dynamic>>> getConfirmSampel(String tanggal, String sales) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/sampel/confirm',
        queryParameters: {'tanggal': tanggal, 'sales': sales},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => Map<String, dynamic>.from(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getConfirmSampel', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // MARKETING SAMPLE ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// POST salesapp/guest/sampel-marketing/sync
  Future<Map<String, dynamic>?> syncSampelMarketing(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/sampel-marketing/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncSampelMarketing', e);
    }
    return null;
  }

  /// GET salesapp/guest/sampel-marketing/status?tanggal={tanggal}&sales={sales}
  Future<List<Map<String, dynamic>>> getSampelMarketingStatus(String tanggal, String sales) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/sampel-marketing/status',
        queryParameters: {'tanggal': tanggal, 'sales': sales},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => Map<String, dynamic>.from(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getSampelMarketingStatus', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // PAYMENT, BILLING, PKB, GIFT, COMPETITOR, RIDER COST ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// POST salesapp/guest/bayar-tagihan/sync
  Future<Map<String, dynamic>?> syncBayarTagihan(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/bayar-tagihan/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncBayarTagihan', e);
    }
    return null;
  }

  /// POST salesapp/guest/pkb/sync
  Future<Map<String, dynamic>?> syncPkb(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/pkb/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncPkb', e);
    }
    return null;
  }

  /// POST salesapp/guest/hadiah/sync
  Future<Map<String, dynamic>?> syncHadiah(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/hadiah/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncHadiah', e);
    }
    return null;
  }

  /// POST salesapp/guest/kompetitor/sync
  Future<Map<String, dynamic>?> syncKompetitor(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/kompetitor/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncKompetitor', e);
    }
    return null;
  }

  /// POST salesapp/guest/biaya-rider/sync
  Future<Map<String, dynamic>?> syncBiayaRider(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/biaya-rider/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncBiayaRider', e);
    }
    return null;
  }

  /// POST salesapp/guest/ubah-kunjung/sync
  Future<Map<String, dynamic>?> syncUbahKunjung(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/ubah-kunjung/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncUbahKunjung', e);
    }
    return null;
  }

  /// POST salesapp/guest/minta-muat/sync
  Future<Map<String, dynamic>?> syncMintaMuat(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/minta-muat/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncMintaMuat', e);
    }
    return null;
  }

  /// POST salesapp/guest/sales-rekap/sync
  Future<Map<String, dynamic>?> syncSalesRekap(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/sales-rekap/sync',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncSalesRekap', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // ATTENDANCE & LOCATION SYNC ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// POST salesapp/guest/absenluar
  /// Uploads a pending attendance record to the server.
  Future<Map<String, dynamic>?> syncAbsen(Map<String, dynamic> payload) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/absenluar',
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncAbsen', e);
    }
    return null;
  }

  /// POST salesapp/guest/logs/sync
  /// Uploads pending GPS location logs to the server.
  Future<Map<String, dynamic>?> syncLogs(List<Map<String, dynamic>> logs) async {
    try {
      final response = await _dio.post(
        'salesapp/guest/logs/sync',
        data: {'logs': logs},
      );
      return response.data;
    } on DioException catch (e) {
      _handleError('syncLogs', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // TARGET ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/target/global?bulan={bulan}&tahun={tahun}&sales={sales}
  Future<List<DataTarget2Global>> getTargetGlobal(String bulan, String tahun, String sales) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/target/global',
        queryParameters: {'bulan': bulan, 'tahun': tahun, 'sales': sales},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DataTarget2Global.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getTargetGlobal', e);
    }
    return [];
  }

  /// GET salesapp/guest/target/poin?bulan={bulan}&tahun={tahun}&sales={sales}
  Future<List<DataTarget2Poin>> getTargetPoin(String bulan, String tahun, String sales) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/target/poin',
        queryParameters: {'bulan': bulan, 'tahun': tahun, 'sales': sales},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DataTarget2Poin.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getTargetPoin', e);
    }
    return [];
  }

  /// GET salesapp/guest/target/poin-kategori?bulan={bulan}&tahun={tahun}&sales={sales}
  Future<List<DataTarget2PoinKategori>> getTargetPoinKategori(String bulan, String tahun, String sales) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/target/poin-kategori',
        queryParameters: {'bulan': bulan, 'tahun': tahun, 'sales': sales},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DataTarget2PoinKategori.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getTargetPoinKategori', e);
    }
    return [];
  }

  /// GET salesapp/guest/target/poin-produk?bulan={bulan}&tahun={tahun}&sales={sales}&sub={sub}
  Future<List<DataTarget2PoinProduk>> getTargetPoinProduk(String bulan, String tahun, String sales, String sub) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/target/poin-produk',
        queryParameters: {'bulan': bulan, 'tahun': tahun, 'sales': sales, 'sub': sub},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DataTarget2PoinProduk.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getTargetPoinProduk', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // REPORT ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/laporan/poin?dari={dari}&sampai={sampai}&daerah={daerah}&idcust={idcust}
  Future<List<Map<String, dynamic>>> getLaporanPoin(String dari, String sampai, String daerah, String idcust) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/laporan/poin',
        queryParameters: {'dari': dari, 'sampai': sampai, 'daerah': daerah, 'idcust': idcust},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => Map<String, dynamic>.from(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getLaporanPoin', e);
    }
    return [];
  }

  /// GET salesapp/guest/laporan/so?dari={dari}&sampai={sampai}&daerah={daerah}&idcust={idcust}
  Future<List<DataLaporanso>> getLaporanSO(String dari, String sampai, String daerah, String idcust) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/laporan/so',
        queryParameters: {'dari': dari, 'sampai': sampai, 'daerah': daerah, 'idcust': idcust},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DataLaporanso.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getLaporanSO', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // AVERAGE PURCHASE ENDPOINT
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/rata-ambil?idcust={idcust}
  Future<List<DataRataAmbil>> getRataAmbil(String idcust) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/rata-ambil',
        queryParameters: {'idcust': idcust},
      );
      if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((j) => DataRataAmbil.fromJson(j))
            .toList();
      }
    } on DioException catch (e) {
      _handleError('getRataAmbil', e);
    }
    return [];
  }

  // ═══════════════════════════════════════════════════════════════
  // APK UPDATE ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/apk/check-version
  Future<Map<String, dynamic>?> checkApkVersion() async {
    try {
      final response = await _dio.get('salesapp/guest/apk/check-version');
      if (response.data != null && response.data is Map) {
        return Map<String, dynamic>.from(response.data);
      }
    } on DioException catch (e) {
      _handleError('checkApkVersion', e);
    }
    return null;
  }

  /// GET salesapp/guest/apk/download-url?version={version}
  Future<String?> getApkDownloadUrl(String version) async {
    try {
      final response = await _dio.get(
        'salesapp/guest/apk/download-url',
        queryParameters: {'version': version},
      );
      if (response.data != null) {
        if (response.data is Map) {
          return response.data['url']?.toString();
        }
        return response.data.toString();
      }
    } on DioException catch (e) {
      _handleError('getApkDownloadUrl', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // PROMO POIN ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// GET salesapp/guest/sinkron/promopoin
  /// Retrieves promo poin records from the server for local sync.
  Future<List<dynamic>?> getPromoPoin() async {
    try {
      final response = await _dio.get('salesapp/guest/sinkron/promopoin');
      if (response.data != null && response.data is List) {
        return response.data as List<dynamic>;
      }
    } on DioException catch (e) {
      _handleError('getPromoPoin', e);
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // ERROR HANDLER
  // ═══════════════════════════════════════════════════════════════

  void _handleError(String endpoint, DioException e) {
    final statusCode = e.response?.statusCode;
    final message = e.message ?? 'Unknown error';
    Get.log('[$endpoint] Error $statusCode: $message');
  }
}
