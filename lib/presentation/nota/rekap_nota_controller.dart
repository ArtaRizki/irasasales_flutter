import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/providers/api_provider.dart';

class RekapNotaController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  var selectedDate = DateTime.now().obs;
  var invoicesList = <Map<String, dynamic>>[].obs;
  var confirmedInvoices = <String, bool>{}.obs;

  var totalNota = 0.obs;
  var totalTunai = 0.obs;
  var totalEDC = 0.obs;
  var totalTransfer = 0.obs;
  var totalPoin = 0.obs;
  var totalNetto = 0.obs;

  var username = ''.obs;
  var salesCabang = ''.obs;
  var noKendaraan = ''.obs;
  var apkVersion = '1.0.0'.obs;
  var isAkumulasiActive = false.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSessionInfo();
  }

  Future<void> _loadSessionInfo() async {
    isLoading.value = true;
    try {
      final db = await _dbHelper.database;
      final res = await db.query('tb_setting');

      String salesName = '';
      String cabang = '';
      String version = '1.0.0';
      String vehicle = '';

      for (var row in res) {
        if (row['key'] == 'sales_name') salesName = row['value']?.toString() ?? '';
        if (row['key'] == 'sales_cabang') cabang = row['value']?.toString() ?? '';
        if (row['key'] == 'versi_apk') version = row['value']?.toString() ?? '1.0.0';
        if (row['key'] == 'nokend') vehicle = row['value']?.toString() ?? '';
      }

      username.value = salesName;
      salesCabang.value = cabang;
      apkVersion.value = version;
      noKendaraan.value = vehicle;

      // Check accumulation discount status
      await _checkDiskonStatus();

      // Initial load
      await refreshData();
    } catch (e) {
      Get.log('Error _loadSessionInfo: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String get formattedSelectedDate {
    return DateFormat('yyyy-MM-dd').format(selectedDate.value);
  }

  String get formattedDisplayDate {
    return DateFormat('dd-MM-yyyy').format(selectedDate.value);
  }

  Future<void> updateDate(DateTime date) async {
    selectedDate.value = date;
    await refreshData();
  }

  Future<void> refreshData() async {
    await loadLocalInvoices();
  }

  Future<void> _checkDiskonStatus() async {
    try {
      final res = await _apiProvider.getDiskonStatus(formattedSelectedDate);
      if (res != null && res['data'] != null) {
        final active = res['data']['is_doublepoin_active'] ?? false;
        isAkumulasiActive.value = active;
      }
    } catch (e) {
      Get.log('Error checking diskon status: $e');
    }
  }

  Future<void> loadLocalInvoices() async {
    try {
      isLoading.value = true;
      final db = await _dbHelper.database;
      final tglStr = formattedSelectedDate;

      final res = await db.query(
        'tb_header',
        where: 'tgl = ? AND sales = ?',
        whereArgs: [tglStr, username.value],
        orderBy: 'waktu_awal DESC',
      );

      invoicesList.assignAll(res);

      // Recalculate totals
      int cnt = 0;
      int tunai = 0;
      int edc = 0;
      int transfer = 0;
      int poin = 0;
      int netto = 0;

      List<String> activeNonotas = [];

      for (var invoice in res) {
        final nonota = invoice['nonota']?.toString() ?? '';
        final keterangan = invoice['keterangan']?.toString() ?? '';
        final isBatal = keterangan.startsWith('<!--Batal-->') || keterangan.contains('<!--Batal-->');
        final isTidakAmbil = nonota == 'TIDAKAMBIL';

        if (!isBatal && !isTidakAmbil) {
          cnt++;
          activeNonotas.add(nonota);

          // Poin calculation (legacy doubling rule)
          final totalPoinField = (invoice['totalpoin'] as num? ?? 0).toInt();
          final caraBayar = invoice['caraBayar']?.toString() ?? '';
          if (isAkumulasiActive.value && caraBayar != '0' && caraBayar != 'Tunai') {
            poin += (totalPoinField ~/ 2);
          } else {
            poin += totalPoinField;
          }

          // Split payment components
          tunai += (invoice['bayartunai'] as num? ?? 0).toInt() + (invoice['bayartunai2'] as num? ?? 0).toInt();
          edc += (invoice['bayarbank'] as num? ?? 0).toInt() + (invoice['bayarbank2'] as num? ?? 0).toInt();
          transfer += (invoice['bayartransfer'] as num? ?? 0).toInt() + (invoice['bayartransfer2'] as num? ?? 0).toInt();
          netto += (invoice['totalTransaksi'] as num? ?? 0).toInt();
        }
      }

      totalNota.value = cnt;
      totalTunai.value = tunai;
      totalEDC.value = edc;
      totalTransfer.value = transfer;
      totalPoin.value = poin;
      totalNetto.value = netto;

      // Reset confirmed map
      confirmedInvoices.clear();

      // Batch confirmation check from server
      if (activeNonotas.isNotEmpty) {
        final response = await _apiProvider.checkConfirmBatch(activeNonotas);
        if (response != null && response.status) {
          for (var item in response.data) {
            confirmedInvoices[item.nonota] = item.isConfirmed;
          }
        }
      }
    } catch (e) {
      Get.log('Error loadLocalInvoices: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> cancelInvoice(String nonota, String reason, String password) async {
    try {
      final db = await _dbHelper.database;

      // 1. Verify password from tb_kelilingan
      final userRes = await db.query(
        'tb_kelilingan',
        where: 'login = ?',
        whereArgs: [username.value],
      );

      if (userRes.isEmpty) {
        throw 'Data sales representative tidak ditemukan di local DB.';
      }

      final correctPassword = userRes.first['sandi']?.toString() ?? '';
      if (correctPassword != password) {
        throw 'Password salah!';
      }

      // 2. Perform DB Updates inside a Transaction
      await db.transaction((txn) async {
        final tglStr = formattedSelectedDate;

        // Fetch invoice to check if noso is present
        final invoiceRes = await txn.query(
          'tb_header',
          where: 'nonota = ? AND tgl = ? AND sales = ?',
          whereArgs: [nonota, tglStr, username.value],
        );

        if (invoiceRes.isEmpty) {
          throw 'Invoice tidak ditemukan.';
        }

        final invoice = invoiceRes.first;
        final noso = invoice['noso']?.toString() ?? '';

        final cleanAlasan = '<!--$reason-->';
        final batalTag = '<!--Batal-->';

        // Update tb_header
        if (noso.isNotEmpty) {
          await txn.update(
            'tb_header',
            {
              'keterangan': batalTag,
              'delnote': cleanAlasan,
              'statusSync': '0',
              'apk_versi': apkVersion.value,
              'totalBayar': 0,
              'diskon': '0',
            },
            where: 'nonota = ? AND tgl = ? AND sales = ?',
            whereArgs: [nonota, tglStr, username.value],
          );
        } else {
          await txn.update(
            'tb_header',
            {
              'keterangan': '$batalTag $cleanAlasan',
              'statusSync': '0',
              'apk_versi': apkVersion.value,
              'totalBayar': 0,
              'diskon': '0',
            },
            where: 'nonota = ? AND tgl = ? AND sales = ?',
            whereArgs: [nonota, tglStr, username.value],
          );
        }

        // Update tb_detail (cancel detail items)
        await txn.rawUpdate('''
          UPDATE tb_detail 
          SET batalnota = datetime('now', 'localtime'), 
              statSync = '0' 
          WHERE nonota = ? 
            AND tanggal = ? 
            AND sales = ? 
            AND status <> 'cancel' 
            AND diskon <> '0'
        ''', [nonota, tglStr, username.value]);
      });

      // Reload invoices
      await loadLocalInvoices();
      return true;
    } catch (e) {
      Get.log('Error cancelInvoice: $e');
      rethrow;
    }
  }
}
