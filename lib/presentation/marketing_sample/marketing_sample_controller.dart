import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

class MarketingSampleController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var salesCabang = ''.obs;
  var selectedDate = ''.obs;

  // ── Customer selection ────────────────────────────────────────
  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();

  // ── Product selection ─────────────────────────────────────────
  var produkList = <ProdukModel>[].obs;

  // ── Items for current request ─────────────────────────────────
  var items = <Map<String, dynamic>>[].obs;

  // ── Recap data ────────────────────────────────────────────────
  var recapList = <Map<String, dynamic>>[].obs;

  // ── Submenu navigation ────────────────────────────────────────
  var currentPage = 'menu'.obs; // menu, create, recap, approved

  @override
  void onInit() {
    super.onInit();
    selectedDate.value = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadSession();
  }

  Future<void> _loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      salesName.value = prefs.getString('sales_name') ?? '';
      salesCabang.value = prefs.getString('sales_cabang') ?? '';

      await _loadCustomers();
      await _loadProducts();
    } catch (e) {
      Get.log('Error loading session: $e');
    }
  }

  Future<void> _loadCustomers() async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query('tb_customer', orderBy: 'nama');
      customerList.value = res.map((m) => CustomerModel.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading customers: $e');
    }
  }

  Future<void> _loadProducts() async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query('tb_produk', orderBy: 'nama');
      produkList.value = res.map((m) => ProdukModel.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading products: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ITEM MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  Future<void> addItem(String produkId, int dus, int pcs) async {
    if (produkId.isEmpty) return;
    if (dus <= 0 && pcs <= 0) return;

    final product = produkList.firstWhereOrNull((p) => p.idProd == produkId);
    if (product == null) return;

    // Check if already in list, update if so
    final existingIdx = items.indexWhere((i) => i['idprod'] == produkId);
    if (existingIdx >= 0) {
      items[existingIdx] = {
        'idprod': produkId,
        'nama_produk': product.nama,
        'dus': dus,
        'pcs': pcs,
      };
      items.refresh();
    } else {
      items.add({
        'idprod': produkId,
        'nama_produk': product.nama,
        'dus': dus,
        'pcs': pcs,
      });
    }
  }

  void removeItem(int index) {
    if (index >= 0 && index < items.length) {
      items.removeAt(index);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  bool validateItems() {
    if (selectedCustomer.value == null) return false;
    if (items.isEmpty) return false;

    // At least one product with qty > 0
    final hasValidItem = items.any(
      (item) => ((item['dus'] as int? ?? 0) > 0 || (item['pcs'] as int? ?? 0) > 0),
    );
    return hasValidItem;
  }

  // ═══════════════════════════════════════════════════════════════
  // SUBMIT REQUEST
  // ═══════════════════════════════════════════════════════════════

  Future<void> submitRequest() async {
    if (!validateItems()) {
      Get.snackbar(
        'Validasi Gagal',
        'Pilih customer dan minimal satu produk dengan qty > 0.',
      );
      return;
    }

    try {
      final db = await _dbHelper.database;
      final now = DateTime.now();
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
      final nonota = _generateNota(now);

      // Insert header
      await db.insert('tb_sampel_marketing', {
        'tanggal': selectedDate.value,
        'nonota': nonota,
        'idcust': selectedCustomer.value!.idCust,
        'customer': selectedCustomer.value!.nama,
        'sales': salesName.value,
        'cabang': salesCabang.value,
        'status': 'pending',
        'created_at': timestamp,
        'statsync': '0',
      });

      // Insert detail items
      for (final item in items) {
        await db.insert('tb_sampel_marketing_detail', {
          'nonota': nonota,
          'idprod': item['idprod'],
          'nama_produk': item['nama_produk'],
          'dus': item['dus'] ?? 0,
          'pcs': item['pcs'] ?? 0,
        });
      }

      // Clear form
      items.clear();
      selectedCustomer.value = null;

      Get.snackbar('Sukses', 'Permintaan sampel marketing berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan permintaan: $e');
    }
  }

  String _generateNota(DateTime now) {
    final datePrefix = DateFormat('yyyyMMddHHmmss').format(now);
    final salesSuffix = salesName.value.isNotEmpty
        ? salesName.value.substring(0, salesName.value.length.clamp(0, 3)).toUpperCase()
        : 'XXX';
    return 'SM$datePrefix$salesSuffix';
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query(
        'tb_sampel_marketing',
        where: 'tanggal = ?',
        whereArgs: [selectedDate.value],
        orderBy: 'created_at DESC',
      );
      recapList.value = res.map((r) => Map<String, dynamic>.from(r)).toList();
    } catch (e) {
      Get.log('Error loading recap: $e');
    }
  }

  Future<List<Map<String, dynamic>>> loadRecapApproved() async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query(
        'tb_sampel_marketing',
        where: 'status = ?',
        whereArgs: ['approved'],
        orderBy: 'created_at DESC',
      );
      return res.map((r) => Map<String, dynamic>.from(r)).toList();
    } catch (e) {
      Get.log('Error loading approved: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> loadRecapDetails(String nonota) async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query(
        'tb_sampel_marketing_detail',
        where: 'nonota = ?',
        whereArgs: [nonota],
      );
      return res.map((r) => Map<String, dynamic>.from(r)).toList();
    } catch (e) {
      Get.log('Error loading details: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // STATUS UPDATE FROM SERVER SYNC
  // ═══════════════════════════════════════════════════════════════

  Future<void> updateStatus(String nonota, String newStatus) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'tb_sampel_marketing',
        {'status': newStatus},
        where: 'nonota = ?',
        whereArgs: [nonota],
      );
      // Refresh recap if loaded
      await loadRecap();
    } catch (e) {
      Get.log('Error updating status: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // NAVIGATION
  // ═══════════════════════════════════════════════════════════════

  void navigateTo(String page) {
    currentPage.value = page;
    if (page == 'recap') {
      loadRecap();
    }
  }

  void resetForm() {
    items.clear();
    selectedCustomer.value = null;
  }
}
