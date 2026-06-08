import 'package:get/get.dart';
import '../../data/local/database_helper.dart';

class RinciNotaController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  var itemsList = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  late String nonota;
  late String tanggal;
  late String idCust;
  late String sales;

  var subTotal = 0.obs;
  var totalQtyPeti = 0.obs;
  var totalQtyPcs = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      nonota = args['nonota']?.toString() ?? '';
      tanggal = args['tanggal']?.toString() ?? '';
      idCust = args['id_cust']?.toString() ?? '';
      sales = args['sales']?.toString() ?? '';
    } else {
      nonota = '';
      tanggal = '';
      idCust = '';
      sales = '';
    }

    _loadSessionInfoAndFetch();
  }

  Future<void> _loadSessionInfoAndFetch() async {
    if (sales.isEmpty) {
      final db = await _dbHelper.database;
      final res = await db.query('tb_setting');
      for (var row in res) {
        if (row['key'] == 'sales_name') {
          sales = row['value']?.toString() ?? '';
        }
      }
    }
    await loadDetails();
  }

  Future<void> loadDetails() async {
    if (nonota.isEmpty) return;

    try {
      isLoading.value = true;
      final db = await _dbHelper.database;

      // Join tb_detail and tb_produk to retrieve product names and isipeti values
      final query = '''
        SELECT td.*, tp.nama AS nama_produk, tp.isipeti AS isipeti
        FROM tb_detail td
        LEFT JOIN tb_produk tp ON tp.idprod = td.produk
        WHERE td.nonota = ? AND td.tanggal = ? AND td.sales = ? AND td.id_cust = ?
        ORDER BY td.produk
      ''';

      final res = await db.rawQuery(query, [nonota, tanggal, sales, idCust]);
      itemsList.assignAll(res);

      // Compute statistics
      int sub = 0;
      int qPeti = 0;
      int qPcs = 0;

      for (var item in res) {
        final isCancel = item['status'] == 'cancel';
        if (!isCancel) {
          sub += (item['jumlah'] as num? ?? 0).toInt();
          qPeti += (item['qty'] as num? ?? 0).toInt();
          qPcs += (item['pcs'] as num? ?? 0).toInt();
        }
      }

      subTotal.value = sub;
      totalQtyPeti.value = qPeti;
      totalQtyPcs.value = qPcs;
    } catch (e) {
      Get.log('Error loading invoice details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
