import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

class GiftController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var noKendaraan = ''.obs;
  var selectedDate = ''.obs;

  // ── Customer selection ────────────────────────────────────────
  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();

  // ── Gift items (pending save) ─────────────────────────────────
  var giftItems = <Map<String, dynamic>>[].obs;

  // ── Recap data ────────────────────────────────────────────────
  var giftRecap = <Map<String, dynamic>>[].obs;

  // ── UI state ──────────────────────────────────────────────────
  var isLoading = false.obs;
  var isRecapView = false.obs;

  @override
  void onInit() {
    super.onInit();
    selectedDate.value = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadSessionAndData();
  }

  Future<void> _loadSessionAndData() async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      salesName.value = prefs.getString('sales_name') ?? '';
      noKendaraan.value = prefs.getString('kendaraan') ?? '';

      await loadCustomers();
      await loadRecap();
    } catch (e) {
      Get.log('Error _loadSessionAndData: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // DATA LOADING
  // ═══════════════════════════════════════════════════════════════

  Future<void> loadCustomers() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_customer', orderBy: 'nama');
    customerList.value = res.map((m) => CustomerModel.fromMap(m)).toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // GIFT ITEM MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Add a gift item to the pending list.
  /// Validates quantity (min 1, integer).
  Future<void> addGiftItem(String itemName, int quantity) async {
    if (itemName.trim().isEmpty) {
      Get.snackbar('Input Invalid', 'Nama item hadiah harus diisi.');
      return;
    }
    if (quantity < 1) {
      Get.snackbar('Input Invalid', 'Qty harus minimal 1.');
      return;
    }

    giftItems.add({
      'item': itemName.trim(),
      'qty': quantity,
    });
  }

  /// Remove a gift item from the pending list by index.
  void removeGiftItem(int index) {
    if (index >= 0 && index < giftItems.length) {
      giftItems.removeAt(index);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  /// Validate that a customer is selected and at least one gift item with qty > 0.
  String? validate() {
    if (selectedCustomer.value == null) {
      return 'Customer harus dipilih.';
    }
    if (giftItems.isEmpty) {
      return 'Minimal satu item hadiah harus ditambahkan.';
    }
    // Ensure all items have qty > 0
    final hasInvalidQty = giftItems.any((item) => (item['qty'] as int) < 1);
    if (hasInvalidQty) {
      return 'Semua item harus memiliki qty minimal 1.';
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE GIFT
  // ═══════════════════════════════════════════════════════════════

  /// Save the current gift entry to DatabaseHelper (tb_hadiah).
  Future<void> saveGift() async {
    final validationError = validate();
    if (validationError != null) {
      Get.snackbar('Validasi Gagal', validationError);
      return;
    }

    try {
      isLoading.value = true;

      final db = await _dbHelper.database;
      final cust = selectedCustomer.value!;
      final dateStr = selectedDate.value;

      // Insert each gift item as a separate row in tb_hadiah
      for (final item in giftItems) {
        await db.insert('tb_hadiah', {
          'tanggal': dateStr,
          'idcust': cust.idCust,
          'customer': cust.nama,
          'sales': salesName.value,
          'item': item['item'] as String,
          'qty': item['qty'] as int,
          'status_sync': '0',
        });
      }

      // Clear the form for the next entry
      selectedCustomer.value = null;
      giftItems.clear();

      // Reload recap
      await loadRecap();

      Get.snackbar('Sukses', 'Hadiah berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan hadiah: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  /// Load recap showing entries grouped by customer for the current date.
  /// Each group shows: customer name, # gift items, sync status.
  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final dateStr = selectedDate.value;

      // Query gift records for today, grouped by customer
      final res = await db.rawQuery(
        '''SELECT idcust, customer, COUNT(*) as item_count, 
           MIN(status_sync) as status_sync, sales
           FROM tb_hadiah 
           WHERE tanggal = ? 
           GROUP BY idcust, customer
           ORDER BY customer ASC''',
        [dateStr],
      );

      giftRecap.value = res.map((m) => {
            'idcust': m['idcust']?.toString() ?? '',
            'customer': m['customer']?.toString() ?? '',
            'item_count': m['item_count'] as int? ?? 0,
            'status_sync': m['status_sync']?.toString() ?? '0',
            'sales': m['sales']?.toString() ?? '',
          }).toList();
    } catch (e) {
      Get.log('Error loading gift recap: $e');
    }
  }

  /// Load full detail for a specific customer gift on the current date.
  /// Returns list of DataHadiah for display in detail view.
  Future<List<DataHadiah>> loadGiftDetail(String idcust) async {
    try {
      final db = await _dbHelper.database;
      final dateStr = selectedDate.value;

      final res = await db.query(
        'tb_hadiah',
        where: 'tanggal = ? AND idcust = ?',
        whereArgs: [dateStr, idcust],
      );

      return res.map((m) => DataHadiah.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading gift detail: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════════

  void onCustomerChanged(CustomerModel? customer) {
    selectedCustomer.value = customer;
  }

  void toggleView() {
    isRecapView.value = !isRecapView.value;
  }
}
