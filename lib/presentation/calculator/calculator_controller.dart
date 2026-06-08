import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

/// Controller for the Calculator (Pre-Order Estimation) module.
///
/// Provides customer and product selection, line-item calculation,
/// discount/points recalculation, estimate save (upsert by nota),
/// zero-qty removal, conversion to sales order, and recap view.
///
/// Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 13.6, 13.7
class CalculatorController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var noKendaraan = ''.obs;
  var salesKel = ''.obs;
  var salesCabang = ''.obs;
  var salesInitial = ''.obs;
  var selectedDate = ''.obs;

  // ── Customer selection ────────────────────────────────────────
  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();

  // ── Product selection ─────────────────────────────────────────
  var produkList = <ProdukModel>[].obs;

  // ── Calculator items (line items) ─────────────────────────────
  var calcItems = <Map<String, dynamic>>[].obs;

  // ── Totals ────────────────────────────────────────────────────
  var totalBruto = 0.obs;
  var totalNetto = 0.obs;
  var totalPoin = 0.obs;
  var discountAmount = 0.obs;
  var discountPercentage = 0.0.obs;

  // ── Nota number ───────────────────────────────────────────────
  var nonota = ''.obs;

  // ── Recap data ────────────────────────────────────────────────
  var calcRecap = <Map<String, dynamic>>[].obs;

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
      salesKel.value = prefs.getString('sales_kel') ?? '';
      salesCabang.value = prefs.getString('sales_cabang') ?? '';
      salesInitial.value = prefs.getString('sales_initial') ?? '';

      await loadCustomers();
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

  Future<void> loadCustomers() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_customer', orderBy: 'nama');
    customerList.value = res.map((m) => CustomerModel.fromMap(m)).toList();
  }

  Future<void> loadProducts() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_produk', orderBy: 'nama');
    produkList.value = res.map((m) => ProdukModel.fromMap(m)).toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // CUSTOMER SELECTION
  // ═══════════════════════════════════════════════════════════════

  void onCustomerChanged(CustomerModel? customer) {
    selectedCustomer.value = customer;
    // Reset current estimate when customer changes
    calcItems.clear();
    nonota.value = '';
    recalculateTotals();
  }

  // ═══════════════════════════════════════════════════════════════
  // ADD PRODUCT
  // ═══════════════════════════════════════════════════════════════

  /// Add a product to the calculator estimate.
  ///
  /// Line-item total = (qty × unit price) + (pcs × per-piece price)
  /// Per-piece price = unit price / isipeti
  ///
  /// Requirement 13.2: Compute each line-item total.
  /// Requirement 13.5: If both qty=0 and pcs=0, remove the item.
  Future<void> addProduct(String produkId, int qty, int pcs) async {
    if (selectedCustomer.value == null) {
      Get.snackbar('Input Invalid', 'Silakan pilih customer terlebih dahulu.');
      return;
    }

    // Requirement 13.5: Zero-qty removal
    if (qty == 0 && pcs == 0) {
      calcItems.removeWhere((item) => item['idprod'] == produkId);
      recalculateTotals();
      return;
    }

    // Look up product
    final product = produkList.firstWhereOrNull((p) => p.idProd == produkId);
    if (product == null) {
      Get.snackbar('Error', 'Produk tidak ditemukan.');
      return;
    }

    // Determine unit price based on customer's jenis harga
    final unitPrice = _getUnitPrice(product);

    // Per-piece price = unit price / isipeti
    final isipeti = product.isipeti > 0 ? product.isipeti : 1;
    final perPiecePrice = unitPrice / isipeti;

    // Line-item total: (qty × unit price) + (pcs × per-piece price)
    final lineTotal = (qty * unitPrice) + (pcs * perPiecePrice).round();

    // Points calculation: total pieces × poin / isipeti
    final totalPcs = (qty * isipeti) + pcs;
    final linePoin = (product.poin * totalPcs) ~/ isipeti;

    // Check if product already exists in items
    final existingIdx = calcItems.indexWhere((item) => item['idprod'] == produkId);

    final itemData = {
      'idprod': produkId,
      'nama': product.nama,
      'qty': qty,
      'pcs': pcs,
      'harga': unitPrice,
      'isipeti': isipeti,
      'jumlah': lineTotal,
      'poin': product.poin,
      'pointotal': linePoin,
    };

    if (existingIdx >= 0) {
      calcItems[existingIdx] = itemData;
    } else {
      calcItems.add(itemData);
    }

    recalculateTotals();
  }

  /// Get the appropriate unit price based on customer's pricing type.
  int _getUnitPrice(ProdukModel product) {
    final jenisHarga = selectedCustomer.value?.jenisHarga ?? '1';

    if (jenisHarga == '2') {
      return product.hargaSpreader > 0 ? product.hargaSpreader : product.harga;
    } else if (jenisHarga == '3') {
      return product.hargaModern > 0 ? product.hargaModern : product.harga;
    }
    return product.harga;
  }

  // ═══════════════════════════════════════════════════════════════
  // RECALCULATE TOTALS
  // ═══════════════════════════════════════════════════════════════

  /// Recalculate line-item totals, discounts, gross total, net total, and points.
  ///
  /// Requirement 13.3: Recalculate within 1 second of quantity change.
  void recalculateTotals() {
    int bruto = 0;
    int pts = 0;

    for (final item in calcItems) {
      bruto += (item['jumlah'] as num? ?? 0).toInt();
      pts += (item['pointotal'] as num? ?? 0).toInt();
    }

    totalBruto.value = bruto;
    totalPoin.value = pts;

    // Apply discount based on point brackets from tb_diskon
    _applyDiscount(pts, bruto);
  }

  Future<void> _applyDiscount(int pts, int bruto) async {
    try {
      final db = await _dbHelper.database;
      final discRes = await db.rawQuery(
        '''
        SELECT diskon 
        FROM tb_diskon 
        WHERE ? <= poinsampai AND ? >= poindari 
        LIMIT 1
        ''',
        [pts, pts],
      );

      if (discRes.isNotEmpty) {
        discountPercentage.value =
            (discRes.first['diskon'] as num? ?? 0.0).toDouble();
      } else {
        discountPercentage.value = 0.0;
      }
    } catch (e) {
      discountPercentage.value = 0.0;
      Get.log('Error calculating discount percentage: $e');
    }

    final dJmlDiskon = bruto * (discountPercentage.value / 100);
    discountAmount.value = dJmlDiskon.floor();
    totalNetto.value = bruto - discountAmount.value;
  }

  /// Remove a line item from the estimate by index.
  void removeItem(int index) {
    if (index >= 0 && index < calcItems.length) {
      calcItems.removeAt(index);
      recalculateTotals();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE ESTIMATE
  // ═══════════════════════════════════════════════════════════════

  /// Save the calculator estimate to tb_calc + tb_calc_detail.
  /// Upsert by nota number — updates existing record if nota exists,
  /// inserts new record otherwise.
  ///
  /// Requirement 13.4
  Future<void> saveEstimate() async {
    if (selectedCustomer.value == null) {
      Get.snackbar('Validasi Gagal', 'Customer harus dipilih.');
      return;
    }
    if (calcItems.isEmpty) {
      Get.snackbar('Validasi Gagal', 'Minimal satu produk harus ditambahkan.');
      return;
    }

    try {
      isLoading.value = true;
      final db = await _dbHelper.database;
      final cust = selectedCustomer.value!;
      final dateStr = selectedDate.value;

      // Generate nota number if not already set
      if (nonota.value.isEmpty) {
        nonota.value = await _generateCalcNota();
      }

      // Upsert header in tb_calc
      final existingHeader = await db.query(
        'tb_calc',
        where: 'nonota = ?',
        whereArgs: [nonota.value],
      );

      if (existingHeader.isNotEmpty) {
        await db.update(
          'tb_calc',
          {
            'idcust': cust.idCust,
            'customer': cust.nama,
            'bruto': totalBruto.value,
            'diskon': discountAmount.value,
            'netto': totalNetto.value,
            'totalpoin': totalPoin.value,
          },
          where: 'nonota = ?',
          whereArgs: [nonota.value],
        );
      } else {
        await db.insert('tb_calc', {
          'tanggal': dateStr,
          'nonota': nonota.value,
          'idcust': cust.idCust,
          'customer': cust.nama,
          'sales': salesName.value,
          'bruto': totalBruto.value,
          'diskon': discountAmount.value,
          'netto': totalNetto.value,
          'totalpoin': totalPoin.value,
        });
      }

      // Delete existing details and re-insert
      await db.delete(
        'tb_calc_detail',
        where: 'nonota = ?',
        whereArgs: [nonota.value],
      );

      for (final item in calcItems) {
        await db.insert('tb_calc_detail', {
          'nonota': nonota.value,
          'idprod': item['idprod'],
          'qty': item['qty'],
          'pcs': item['pcs'],
          'harga': item['harga'],
          'jumlah': item['jumlah'],
          'poin': item['poin'],
          'pointotal': item['pointotal'],
        });
      }

      await loadRecap();

      Get.snackbar('Sukses', 'Estimasi ${nonota.value} berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan estimasi: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Generate a unique nota number for calculator estimates.
  Future<String> _generateCalcNota() async {
    final db = await _dbHelper.database;
    final dateStr = selectedDate.value.replaceAll('-', '');
    final prefix = 'CALC$dateStr';

    final res = await db.rawQuery(
      "SELECT COUNT(*) as cnt FROM tb_calc WHERE nonota LIKE ?",
      ['$prefix%'],
    );

    final count = (res.first['cnt'] as int? ?? 0) + 1;
    final suffix = count.toString().padLeft(2, '0');
    return '$prefix$suffix';
  }

  // ═══════════════════════════════════════════════════════════════
  // CONVERT TO SALES ORDER
  // ═══════════════════════════════════════════════════════════════

  /// Create a new official sales order pre-populated from the estimate.
  /// Retains the original estimate in tb_calc.
  ///
  /// Requirement 13.6
  Future<void> convertToSalesOrder() async {
    if (selectedCustomer.value == null || calcItems.isEmpty) {
      Get.snackbar('Validasi Gagal', 'Tidak ada estimasi untuk dikonversi.');
      return;
    }

    // Save estimate first if not yet saved
    if (nonota.value.isEmpty) {
      await saveEstimate();
    }

    try {
      isLoading.value = true;
      final db = await _dbHelper.database;
      final cust = selectedCustomer.value!;
      final dateStr = selectedDate.value;

      // Generate sales order nota number (same pattern as SalesOrderEntryController)
      final soNota = await _generateSalesOrderNota();

      final nowStr = DateTime.now().toString();

      // Insert order header
      await db.insert('tb_order', {
        'tgl': dateStr,
        'nonota': soNota,
        'kelilingan': noKendaraan.value,
        'id_cust': cust.idCust,
        'daerah': cust.daerah,
        'customer': cust.nama,
        'totalTransaksi': totalNetto.value,
        'totalBayar': totalNetto.value,
        'caraBayar': '',
        'diskon': discountAmount.value.toString(),
        'waktu_awal': nowStr,
        'waktu_akhir': nowStr,
        'statusSync': '0',
        'totalpoin': totalPoin.value,
        'bruto': totalBruto.value,
        'keterangan': 'Dari Kalkulator ${nonota.value}',
        'sales': salesName.value,
        'cabang': salesCabang.value,
      });

      // Insert order detail lines
      for (final item in calcItems) {
        await db.insert('tb_order_detail', {
          'nonota': soNota,
          'produk': item['idprod'],
          'qty': item['qty'],
          'pcs': item['pcs'],
          'harga': item['harga'],
          'jumlah': item['jumlah'],
          'poin': item['poin'],
          'waktu': DateTime.now().toString().substring(11, 19),
          'printSOS': '0',
          'status': '0',
          'tanggal': dateStr,
          'sales': salesName.value,
          'statSync': '0',
          'id_cust': cust.idCust,
          'diskon': '0',
          'statPromoPoin': '',
          'pointotal': item['pointotal'],
          'poinplus': 0,
          'bsqty': 0,
          'bspcs': 0,
          'bssebab': '',
          'bssebabket': '',
          'bskodeprod': '',
          'bsexpdate': '',
          'cabang': salesCabang.value,
        });
      }

      Get.snackbar(
        'Sukses',
        'Sales Order $soNota berhasil dibuat dari estimasi ${nonota.value}.',
      );
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengkonversi ke Sales Order: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Generate a sales order nota number following the same pattern as
  /// SalesOrderEntryController.
  Future<String> _generateSalesOrderNota() async {
    final db = await _dbHelper.database;

    final parts = selectedDate.value.split('-');
    if (parts.length != 3) return 'SO${DateTime.now().millisecondsSinceEpoch}';

    final yearStr = parts[0].substring(2, 4);
    final monthVal = int.parse(parts[1]);
    final dayStr = parts[2];
    final monthChar = String.fromCharCode(monthVal - 1 + 65);

    final kel1 = salesInitial.value.isNotEmpty ? salesInitial.value : 'K01';
    final prefixPattern = '$monthChar$yearStr$dayStr$kel1';

    final res = await db.rawQuery(
      "SELECT nonota FROM tb_order WHERE substr(nonota, 1, ${prefixPattern.length}) = ?",
      [prefixPattern],
    );

    final nextNo = res.length + 1;
    final suffix = nextNo.toString().padLeft(2, '0');
    return '$prefixPattern$suffix';
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  /// Load recap showing saved estimates for the current date.
  /// Displays customer name, nota number, and total amount.
  ///
  /// Requirement 13.7
  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final dateStr = selectedDate.value;

      final res = await db.query(
        'tb_calc',
        where: 'tanggal = ?',
        whereArgs: [dateStr],
        orderBy: 'nonota ASC',
      );

      calcRecap.value = res.map((m) => {
            'nonota': m['nonota']?.toString() ?? '',
            'customer': m['customer']?.toString() ?? '',
            'netto': (m['netto'] as num? ?? 0).toInt(),
            'idcust': m['idcust']?.toString() ?? '',
            'bruto': (m['bruto'] as num? ?? 0).toInt(),
            'totalpoin': (m['totalpoin'] as num? ?? 0).toInt(),
          }).toList();
    } catch (e) {
      Get.log('Error loading calc recap: $e');
    }
  }

  /// Load a saved estimate from the database by nota number.
  Future<void> loadEstimate(String nota) async {
    try {
      isLoading.value = true;
      final db = await _dbHelper.database;

      // Load header
      final headerRes = await db.query(
        'tb_calc',
        where: 'nonota = ?',
        whereArgs: [nota],
      );

      if (headerRes.isEmpty) return;
      final header = headerRes.first;

      nonota.value = nota;

      // Set customer
      final custId = header['idcust']?.toString() ?? '';
      selectedCustomer.value =
          customerList.firstWhereOrNull((c) => c.idCust == custId);

      // Load detail items
      final detailRes = await db.query(
        'tb_calc_detail',
        where: 'nonota = ?',
        whereArgs: [nota],
      );

      calcItems.value = detailRes.map((d) {
        final prodId = d['idprod']?.toString() ?? '';
        final product = produkList.firstWhereOrNull((p) => p.idProd == prodId);
        return {
          'idprod': prodId,
          'nama': product?.nama ?? prodId,
          'qty': (d['qty'] as num? ?? 0).toInt(),
          'pcs': (d['pcs'] as num? ?? 0).toInt(),
          'harga': (d['harga'] as num? ?? 0).toInt(),
          'isipeti': product?.isipeti ?? 1,
          'jumlah': (d['jumlah'] as num? ?? 0).toInt(),
          'poin': (d['poin'] as num? ?? 0).toInt(),
          'pointotal': (d['pointotal'] as num? ?? 0).toInt(),
        };
      }).toList();

      recalculateTotals();
    } catch (e) {
      Get.log('Error loading estimate: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════════

  void toggleView() {
    isRecapView.value = !isRecapView.value;
  }

  /// Start a new estimate (reset form).
  void newEstimate() {
    selectedCustomer.value = null;
    calcItems.clear();
    nonota.value = '';
    totalBruto.value = 0;
    totalNetto.value = 0;
    totalPoin.value = 0;
    discountAmount.value = 0;
    discountPercentage.value = 0.0;
  }
}
