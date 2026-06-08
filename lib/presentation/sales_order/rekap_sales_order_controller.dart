import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/providers/api_provider.dart';

class RekapSalesOrderController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  var selectedDate = DateTime.now().obs;
  var ordersList = <Map<String, dynamic>>[].obs;
  
  var totalNota = 0.obs;
  var totalPoin = 0.obs;
  var totalTransaksi = 0.obs;
  
  var username = ''.obs;
  var salesCabang = ''.obs;
  var noKendaraan = ''.obs;
  var isDiskonAkumulasiActive = false.obs;
  var isSyncing = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSessionInfo();
  }

  Future<void> _loadSessionInfo() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_setting');
    
    String salesName = '';
    String cabang = '';
    
    for (var row in res) {
      if (row['key'] == 'sales_name') salesName = row['value']?.toString() ?? '';
      if (row['key'] == 'sales_cabang') cabang = row['value']?.toString() ?? '';
    }
    
    username.value = salesName;
    salesCabang.value = cabang;

    // Initial load
    await refreshData();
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
    await checkDiskonStatus();
    await fetchNoKendaraan();
    await loadLocalOrders();
  }

  Future<void> checkDiskonStatus() async {
    try {
      final res = await _apiProvider.getDiskonStatus(formattedSelectedDate);
      if (res != null && res['data'] != null) {
        final active = res['data']['is_doublepoin_active'] ?? false;
        isDiskonAkumulasiActive.value = active;
      }
    } catch (e) {
      Get.log('Error checkDiskonStatus: $e');
    }
  }

  Future<void> fetchNoKendaraan() async {
    if (username.value.isEmpty) return;
    try {
      final vehicles = await _apiProvider.getNoKendaraan(formattedSelectedDate, username.value);
      if (vehicles.isNotEmpty) {
        noKendaraan.value = vehicles.first.nokend;
        // Save to tb_setting
        await _dbHelper.setSetting('nokend', vehicles.first.nokend);
        await _dbHelper.setSetting('driver', vehicles.first.driver);
      } else {
        noKendaraan.value = '';
      }
    } catch (e) {
      Get.log('Error fetchNoKendaraan: $e');
    }
  }

  Future<void> loadLocalOrders() async {
    try {
      final db = await _dbHelper.database;
      final tglStr = formattedSelectedDate;
      
      final res = await db.query(
        'tb_order',
        where: 'tgl = ? AND sales = ?',
        whereArgs: [tglStr, username.value],
        orderBy: 'waktu_awal DESC',
      );

      ordersList.assignAll(res);

      // Recalculate totals
      int cnt = 0;
      int pts = 0;
      int trx = 0;

      for (var o in res) {
        if (o['keterangan'] != '<!--Batal-->') {
          cnt++;
          pts += (o['totalpoin'] as num? ?? 0).toInt();
          trx += (o['totalBayar'] as num? ?? 0).toInt();
        }
      }

      totalNota.value = cnt;
      totalPoin.value = pts;
      totalTransaksi.value = trx;
    } catch (e) {
      Get.log('Error loadLocalOrders: $e');
    }
  }

  Future<void> syncUnsyncedOrders() async {
    if (isSyncing.value) return;

    try {
      isSyncing.value = true;
      final db = await _dbHelper.database;
      
      // Get all unsynced orders for today
      final unsyncedOrders = await db.query(
        'tb_order',
        where: 'statusSync = ? AND sales = ?',
        whereArgs: ['0', username.value],
      );

      if (unsyncedOrders.isEmpty) {
        Get.snackbar(
          'Sinkronisasi',
          'Semua data Sales Order sudah tersinkronisasi.',
          snackPosition: SnackPosition.BOTTOM,
        );
        isSyncing.value = false;
        return;
      }

      List<Map<String, dynamic>> ordersPayload = [];

      for (var order in unsyncedOrders) {
        final details = await db.query(
          'tb_order_detail',
          where: 'nonota = ?',
          whereArgs: [order['nonota']],
        );

        // Map sqlite row keys to endpoint expectation keys
        final mappedOrder = Map<String, dynamic>.from(order);
        mappedOrder['nota'] = order['nonota'];
        mappedOrder['tgl'] = order['tgl'];
        mappedOrder['sales_so'] = order['sales'];
        mappedOrder['catatan'] = order['keterangan'];
        mappedOrder['details'] = details.map((d) {
          final mappedDetail = Map<String, dynamic>.from(d);
          mappedDetail['idprod'] = d['produk'];
          mappedDetail['kodeproduksi'] = d['bskodeprod'];
          mappedDetail['expdate'] = d['bsexpdate'];
          return mappedDetail;
        }).toList();

        ordersPayload.add(mappedOrder);
      }

      final payload = {'orders': ordersPayload};
      final response = await _apiProvider.syncOrder(payload);

      if (response != null && response['success'] == true) {
        final synced = response['synced'] as List?;
        if (synced != null) {
          await db.transaction((txn) async {
            for (var nota in synced) {
              await txn.update(
                'tb_order',
                {'statusSync': '1'},
                where: 'nonota = ?',
                whereArgs: [nota],
              );
              await txn.update(
                'tb_order_detail',
                {'statSync': '1'},
                where: 'nonota = ?',
                whereArgs: [nota],
              );
            }
          });
        }
        
        await loadLocalOrders();
        Get.snackbar(
          'Sinkron Sukses',
          'Berhasil melakukan sinkron ${synced?.length ?? 0} nota ke server.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Sinkron Gagal',
          response?['failed']?.toString() ?? 'Gagal melakukan sinkron data ke server.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi error saat sinkronisasi: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSyncing.value = false;
    }
  }

  Future<void> deleteOrder(String nonota) async {
    try {
      final db = await _dbHelper.database;
      // Mark as cancelled locally first
      await db.update(
        'tb_order',
        {'keterangan': '<!--Batal-->', 'statusSync': '0'},
        where: 'nonota = ?',
        whereArgs: [nonota],
      );
      await db.update(
        'tb_order_detail',
        {'status': 'cancel', 'statSync': '0'},
        where: 'nonota = ?',
        whereArgs: [nonota],
      );
      await loadLocalOrders();
      Get.snackbar(
        'Batal Nota',
        'Nota $nonota berhasil dibatalkan secara lokal. Silakan lakukan sinkronisasi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.log('Error deleteOrder: $e');
    }
  }
}
