import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/routes.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/models.dart';
import '../../scanner/scanner_controller.dart';
import 'print_mixin.dart';

/// Mixin that adds barcode scan deep integration to the SalesOrderEntryController.
///
/// Provides:
/// - `isFromScan` / `isScanCust` observable flags
/// - `startScan({forCustomer})` — invokes ScannerController via navigation
/// - `handleScanResult(barcode)` — resolves barcode to customer or product
/// - `_buildScanContext()` — captures current form state for round-trip continuity
/// - `_restoreFromScanContext(context)` — restores all form fields after scan
/// - Unresolved barcode handling with "item not found" message
/// - Auto-print after scan when enabled
///
/// Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7
mixin ScanMixin on GetxController {
  // ── Observable flags ─────────────────────────────────────────────────────
  /// Indicates that the current flow was triggered by a barcode scan (Req 6.1).
  final isFromScan = false.obs;

  /// Indicates that the current scan is looking for a customer barcode (Req 6.2).
  final isScanCust = false.obs;

  // ── Scan context storage ─────────────────────────────────────────────────
  Map<String, dynamic>? _savedScanContext;

  // ═══════════════════════════════════════════════════════════════════════════
  // ABSTRACT ACCESSORS
  // ═══════════════════════════════════════════════════════════════════════════
  // These must be provided by the class using this mixin (SalesOrderEntryController).

  /// Current customer selection.
  Rxn<CustomerModel> get selectedCustomer;

  /// Current product selection.
  Rxn<ProdukModel> get selectedProduct;

  /// Current daerah (area) selection.
  RxString get selectedDaerah;

  /// Current nota number.
  RxString get nonota;

  /// Current cart items.
  RxList<Map<String, dynamic>> get cartItems;

  /// Pricing mode flags.
  RxBool get isHargaLama;
  RxBool get isPoinPromo;

  /// Date and vehicle info.
  RxString get selectedDate;
  RxString get noKendaraan;

  /// Session info.
  RxString get salesName;
  RxString get salesCabang;

  /// Customer list (needed to restore customer selection).
  RxList<CustomerModel> get customerList;

  /// Product list (needed to resolve product barcode).
  RxList<ProdukModel> get produkList;

  /// Load customers for a given daerah.
  Future<void> loadCustomers(String daerahName);

  /// Load cart items for current nota/customer.
  Future<void> loadCartItems();

  /// Update live pricing after product/customer change.
  void updateLivePricing();

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Initiates a barcode scan session.
  ///
  /// When [forCustomer] is true, the scan resolves to a customer record (Req 6.2).
  /// When false, the scan resolves to a product record (Req 6.3).
  ///
  /// Before navigating to the scanner, the current form state is saved so it
  /// can be restored on return (Req 6.4, 6.7).
  Future<void> startScan({bool forCustomer = false}) async {
    // Set scan mode flags (Req 6.1)
    isFromScan.value = true;
    isScanCust.value = forCustomer;

    // Save current form state before navigating away (Req 6.7)
    _savedScanContext = _buildScanContext();

    // Navigate to scanner and wait for result (Req 6.1)
    final result = await Get.toNamed(AppRoutes.scanner);

    // Process scan result
    if (result != null && result is String && result.isNotEmpty) {
      await handleScanResult(result);
    } else {
      // User dismissed scanner without scanning — restore state
      _restoreFromScanContext(_savedScanContext!);
      isFromScan.value = false;
      isScanCust.value = false;
    }
  }

  /// Resolves a scanned barcode to either a customer or product record.
  ///
  /// - If [isScanCust] is true, resolves to a customer (Req 6.2).
  /// - Otherwise, resolves to a product (Req 6.3).
  /// - If unresolved, shows "item not found" message (Req 6.6).
  /// - If resolved and auto-print is enabled, triggers print (Req 6.5).
  Future<void> handleScanResult(String? barcode) async {
    if (barcode == null || barcode.isEmpty) {
      isFromScan.value = false;
      isScanCust.value = false;
      return;
    }

    // Restore context first so form is in correct state (Req 6.4)
    if (_savedScanContext != null) {
      _restoreFromScanContext(_savedScanContext!);
    }

    final dbHelper = Get.find<DatabaseHelper>();

    if (isScanCust.value) {
      // ── Customer barcode resolution (Req 6.2) ─────────────────────────────
      final customer = await _lookupCustomer(dbHelper, barcode);

      if (customer != null) {
        selectedCustomer.value = customer;
        selectedDaerah.value = customer.daerah;
        await loadCustomers(customer.daerah);
        await loadCartItems();
        updateLivePricing();
      } else {
        Get.snackbar(
          'Tidak Ditemukan',
          'Customer dengan barcode "$barcode" tidak ditemukan.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } else {
      // ── Product barcode resolution (Req 6.3) ──────────────────────────────
      final scannerController = Get.find<ScannerController>();
      final product = await scannerController.lookupProduct(barcode);

      if (product != null) {
        selectedProduct.value = product;
        updateLivePricing();

        // Auto-print after scan when enabled (Req 6.5)
        await _autoPrintAfterScan();
      } else {
        Get.snackbar(
          'Tidak Ditemukan',
          'Produk dengan barcode "$barcode" tidak ditemukan.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }

    // Reset scan flags after processing
    isFromScan.value = false;
    isScanCust.value = false;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CONTEXT SAVE / RESTORE
  // ═══════════════════════════════════════════════════════════════════════════

  /// Captures current form state for round-trip continuity (Req 6.4, 6.7).
  ///
  /// Saves: customer ID, daerah, nonota, pricing mode (isHargaLama, isPoinPromo),
  /// cart state, date, vehicle number, and session info.
  ///
  /// Mirrors the native extras passed to ScanActivity:
  /// nonota, kelilingan, customer, daerah, tanggal, caraBayar, totalBayar,
  /// login, nokend, isFromScan, custBank, buktiBayar, keterangan, idCust,
  /// pass, isPembayaran, isFrom, cabang, waktuHitAkumulasi
  Map<String, dynamic> _buildScanContext() {
    return {
      'idCust': selectedCustomer.value?.idCust ?? '',
      'customerNama': selectedCustomer.value?.nama ?? '',
      'daerah': selectedDaerah.value,
      'nonota': nonota.value,
      'isHargaLama': isHargaLama.value,
      'isPoinPromo': isPoinPromo.value,
      'cartItems': List<Map<String, dynamic>>.from(cartItems),
      'tanggal': selectedDate.value,
      'noKendaraan': noKendaraan.value,
      'salesName': salesName.value,
      'salesCabang': salesCabang.value,
      'isFromScan': isFromScan.value,
      'isScanCust': isScanCust.value,
    };
  }

  /// Restores form state from a previously saved scan context (Req 6.4).
  ///
  /// On return from scan: restores customer, daerah, cart, pricing mode, etc.
  void _restoreFromScanContext(Map<String, dynamic> context) {
    // Restore daerah
    final daerah = context['daerah'] as String? ?? '';
    if (daerah.isNotEmpty) {
      selectedDaerah.value = daerah;
    }

    // Restore nonota
    final nota = context['nonota'] as String? ?? '';
    if (nota.isNotEmpty) {
      nonota.value = nota;
    }

    // Restore customer by ID
    final custId = context['idCust'] as String? ?? '';
    if (custId.isNotEmpty && customerList.isNotEmpty) {
      final cust = customerList.firstWhereOrNull((c) => c.idCust == custId);
      if (cust != null) {
        selectedCustomer.value = cust;
      }
    }

    // Restore pricing mode
    isHargaLama.value = context['isHargaLama'] as bool? ?? false;
    isPoinPromo.value = context['isPoinPromo'] as bool? ?? false;

    // Restore cart items
    final savedCart = context['cartItems'] as List<Map<String, dynamic>>?;
    if (savedCart != null) {
      cartItems.assignAll(savedCart);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Looks up a customer barcode in the local database (tb_customer).
  ///
  /// Searches by id_cust field (matching native barcode resolution behavior).
  Future<CustomerModel?> _lookupCustomer(
    DatabaseHelper dbHelper,
    String barcode,
  ) async {
    try {
      final db = await dbHelper.database;
      final results = await db.query(
        'tb_customer',
        where: 'id_cust = ?',
        whereArgs: [barcode.trim()],
        limit: 1,
      );

      if (results.isNotEmpty) {
        return CustomerModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      Get.log('Error looking up customer by barcode: $e');
      return null;
    }
  }

  /// Triggers auto-print after a successful product scan when the
  /// auto-print setting is enabled (Req 6.5).
  ///
  /// Reads the PRINT_SO setting from shared_preferences. If enabled and
  /// isFromScan is active, invokes the print flow.
  Future<void> _autoPrintAfterScan() async {
    if (!isFromScan.value) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final bluePrintEnabled = prefs.getBool('blue_print') ?? false;
      final printSoEnabled = prefs.getBool('print_so') ?? false;

      if (!bluePrintEnabled || !printSoEnabled) return;

      // Delegate to PrintMixin if available on the controller
      if (this is PrintMixin) {
        final printMixin = this as PrintMixin;
        final data = {
          'nonota': nonota.value,
          'tanggal': selectedDate.value,
          'customer': selectedCustomer.value?.nama ?? '',
          'sales': salesName.value,
          'items': cartItems.toList(),
        };
        await printMixin.printAfterSave(PrintSettingType.salesOrder, data);
      }
    } catch (e) {
      Get.log('Error auto-print after scan: $e');
    }
  }
}
