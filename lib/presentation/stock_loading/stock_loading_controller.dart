import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

/// Controller for the Stock Loading (Minta Muat) module.
///
/// Handles date selection, area name input, product line addition with
/// tonage calculation, nota number generation, and local persistence.
///
/// Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6, 15.7
class StockLoadingController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var branchCode = ''.obs;
  var kelilingan = ''.obs;

  // ── Form fields ───────────────────────────────────────────────
  var selectedDate = ''.obs;
  var areaName = ''.obs;
  var notaNumber = ''.obs;

  // ── Product data ──────────────────────────────────────────────
  var productList = <ProdukModel>[].obs;
  var productLines = <DataMintaMuatDetail>[].obs;

  // ── UI state ──────────────────────────────────────────────────
  var isLoading = false.obs;
  var isRecapView = false.obs;
  var recapList = <DataMintaMuat>[].obs;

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
      branchCode.value = prefs.getString('sales_cab') ?? '';
      kelilingan.value = prefs.getString('sales_kel') ?? '';

      await loadProducts();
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

  Future<void> loadProducts() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_produk', orderBy: 'nama');
    productList.value = res.map((m) => ProdukModel.fromMap(m)).toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // TONAGE CALCULATION
  // ═══════════════════════════════════════════════════════════════

  /// Calculates tonage for a product line item.
  ///
  /// Formula: (dus + pcs / isipeti) * tonagePerDus
  /// Uses the product's `tonage` (tonage-per-dus) and `isipeti`
  /// (pieces-per-carton) from the local database.
  ///
  /// Requirement 15.2
  double calculateTonage(String produkId, int dus, int pcs) {
    final product = productList.firstWhereOrNull((p) => p.idProd == produkId);
    if (product == null) return 0.0;

    final isipeti = product.isipeti > 0 ? product.isipeti : 1;
    final tonagePerDus = product.tonage;

    return (dus + pcs / isipeti) * tonagePerDus;
  }

  // ═══════════════════════════════════════════════════════════════
  // NOTA NUMBER GENERATION
  // ═══════════════════════════════════════════════════════════════

  /// Generates nota number with format: LPMB/{branch_code}/{date}{kelilingan}
  ///
  /// Requirement 15.3
  String generateNotaNumber() {
    final dateStr = selectedDate.value.replaceAll('-', '');
    final nota = 'LPMB/${branchCode.value}/$dateStr${kelilingan.value}';
    notaNumber.value = nota;
    return nota;
  }

  // ═══════════════════════════════════════════════════════════════
  // PRODUCT LINE MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Adds or updates a product line in the stock loading request.
  ///
  /// If both dus and pcs are 0, the product is removed (Requirement 15.4).
  /// Otherwise, calculates tonage and adds/updates the line.
  ///
  /// Requirement 15.1, 15.4
  Future<void> addProductLine(String produkId, int dus, int pcs) async {
    // Zero-qty removal: both dus=0 and pcs=0 removes product
    if (dus == 0 && pcs == 0) {
      productLines.removeWhere((line) => line.idprod == produkId);
      return;
    }

    final tonage = calculateTonage(produkId, dus, pcs);

    // Check if product already exists in lines, update it
    final existingIdx = productLines.indexWhere((line) => line.idprod == produkId);
    if (existingIdx >= 0) {
      productLines[existingIdx] = DataMintaMuatDetail(
        nonota: notaNumber.value,
        idprod: produkId,
        dus: dus,
        pcs: pcs,
        tonage: tonage,
      );
    } else {
      productLines.add(DataMintaMuatDetail(
        nonota: notaNumber.value,
        idprod: produkId,
        dus: dus,
        pcs: pcs,
        tonage: tonage,
      ));
    }
  }

  /// Removes a product line at the given index.
  void removeProductLine(int index) {
    if (index >= 0 && index < productLines.length) {
      productLines.removeAt(index);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // AREA NAME
  // ═══════════════════════════════════════════════════════════════

  /// Updates the area name (max 100 chars).
  /// Requirement 15.1
  void setAreaName(String value) {
    if (value.length > 100) {
      areaName.value = value.substring(0, 100);
    } else {
      areaName.value = value;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // DATE SELECTION
  // ═══════════════════════════════════════════════════════════════

  void setDate(String date) {
    selectedDate.value = date;
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  String? validate() {
    if (selectedDate.value.isEmpty) {
      return 'Tanggal harus dipilih.';
    }
    if (areaName.value.trim().isEmpty) {
      return 'Nama daerah harus diisi.';
    }
    if (productLines.isEmpty) {
      return 'Minimal satu produk harus ditambahkan.';
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE REQUEST
  // ═══════════════════════════════════════════════════════════════

  /// Saves the stock loading request to DatabaseHelper.
  ///
  /// Stores: date, kelilingan, branch, area, product lines
  /// (product ID, qty in dus, qty in pcs), and Sales_Rep ID.
  ///
  /// Requirement 15.3
  Future<void> saveRequest() async {
    final validationError = validate();
    if (validationError != null) {
      Get.snackbar('Validasi Gagal', validationError);
      return;
    }

    try {
      isLoading.value = true;

      // Generate nota number
      generateNotaNumber();

      final db = await _dbHelper.database;

      // Insert header into tb_minta_muat
      await db.insert('tb_minta_muat', {
        'tanggal': selectedDate.value,
        'nonota': notaNumber.value,
        'kelilingan': kelilingan.value,
        'daerah': areaName.value.trim(),
        'sales': salesName.value,
        'cabang': branchCode.value,
        'status_sync': '0',
      });

      // Insert detail lines into tb_minta_muat_detail
      for (final line in productLines) {
        await db.insert('tb_minta_muat_detail', {
          'nonota': notaNumber.value,
          'idprod': line.idprod,
          'dus': line.dus,
          'pcs': line.pcs,
          'tonage': line.tonage,
        });
      }

      // Clear form for next entry
      areaName.value = '';
      productLines.clear();
      notaNumber.value = '';

      // Reload recap
      await loadRecap();

      Get.snackbar('Sukses', 'Permintaan muat berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan permintaan muat: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SERVER REJECTION / CONFIRMATION HANDLING
  // ═══════════════════════════════════════════════════════════════

  /// Handles server rejection with error message display.
  ///
  /// Requirement 15.6
  void handleServerRejection(String errorMessage) {
    Get.snackbar('Server Menolak', errorMessage,
        duration: const Duration(seconds: 5));
  }

  /// Handles server confirmation by updating sync status.
  ///
  /// Requirement 15.7
  Future<void> handleServerConfirmation(String nota) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'tb_minta_muat',
        {'status_sync': '1'},
        where: 'nonota = ?',
        whereArgs: [nota],
      );
      await loadRecap();
    } catch (e) {
      Get.log('Error updating sync status: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  /// Loads saved stock loading requests for the current date.
  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final dateStr = selectedDate.value;

      final headers = await db.query(
        'tb_minta_muat',
        where: 'tanggal = ?',
        whereArgs: [dateStr],
        orderBy: 'nonota ASC',
      );

      final list = <DataMintaMuat>[];
      for (final header in headers) {
        final nota = header['nonota']?.toString() ?? '';
        final details = await db.query(
          'tb_minta_muat_detail',
          where: 'nonota = ?',
          whereArgs: [nota],
        );

        list.add(DataMintaMuat(
          tanggal: header['tanggal']?.toString() ?? '',
          nonota: nota,
          kelilingan: header['kelilingan']?.toString() ?? '',
          daerah: header['daerah']?.toString() ?? '',
          sales: header['sales']?.toString() ?? '',
          cabang: header['cabang']?.toString() ?? '',
          statusSync: header['status_sync']?.toString() ?? '0',
          details: details.map((d) => DataMintaMuatDetail.fromMap(d)).toList(),
        ));
      }

      recapList.value = list;
    } catch (e) {
      Get.log('Error loading stock loading recap: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════════

  void toggleView() {
    isRecapView.value = !isRecapView.value;
  }

  /// Gets product name by ID for display purposes.
  String getProductName(String produkId) {
    final product = productList.firstWhereOrNull((p) => p.idProd == produkId);
    return product?.nama ?? produkId;
  }

  /// Gets total tonage across all product lines.
  double get totalTonage {
    return productLines.fold(0.0, (sum, line) => sum + line.tonage);
  }
}
