import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

class CompetitorController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var noKendaraan = ''.obs;
  var selectedDate = ''.obs;

  // ── Customer selection ────────────────────────────────────────
  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();

  // ── Input fields ──────────────────────────────────────────────
  var productName = ''.obs;
  var price = 0.obs;
  var quantity = 0.obs;

  // ── Recap data ────────────────────────────────────────────────
  var competitorRecap = <DataKompetitor>[].obs;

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
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  /// Validate competitor entry input.
  /// Returns true if valid, false otherwise.
  /// Product name must be non-empty and price must be non-zero.
  bool validateInput() {
    if (productName.value.trim().isEmpty) {
      Get.snackbar('Validasi Gagal', 'Nama produk kompetitor harus diisi.');
      return false;
    }
    if (price.value <= 0) {
      Get.snackbar('Validasi Gagal', 'Harga harus diisi (lebih dari 0).');
      return false;
    }
    return true;
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE COMPETITOR
  // ═══════════════════════════════════════════════════════════════

  /// Save a competitor entry to DatabaseHelper.
  /// Stores with customer ref, date, Sales_Rep ID, pending sync status.
  Future<void> saveCompetitor() async {
    if (selectedCustomer.value == null) {
      Get.snackbar('Validasi Gagal', 'Customer harus dipilih.');
      return;
    }
    if (!validateInput()) return;

    try {
      isLoading.value = true;

      final db = await _dbHelper.database;
      final cust = selectedCustomer.value!;
      final dateStr = selectedDate.value;

      await db.insert('tb_kompetitor', {
        'tanggal': dateStr,
        'idcust': cust.idCust,
        'customer': cust.nama,
        'produk': productName.value.trim(),
        'harga': price.value,
        'qty': quantity.value,
        'sales': salesName.value,
        'status_sync': '0',
      });

      // Clear form for next entry
      selectedCustomer.value = null;
      productName.value = '';
      price.value = 0;
      quantity.value = 0;

      // Reload recap
      await loadRecap();

      Get.snackbar('Sukses', 'Data kompetitor berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan data kompetitor: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  /// Load recap showing competitor entries for the current date.
  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final dateStr = selectedDate.value;

      final res = await db.query(
        'tb_kompetitor',
        where: 'tanggal = ?',
        whereArgs: [dateStr],
        orderBy: 'customer ASC',
      );

      competitorRecap.value =
          res.map((m) => DataKompetitor.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading competitor recap: $e');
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
