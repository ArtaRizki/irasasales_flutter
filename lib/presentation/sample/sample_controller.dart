import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

/// Model representing a single sample item (product line) before saving.
class SampleItemModel {
  final String produkId;
  final String produkNama;
  final int dus;
  final int pcs;
  final String expDate;
  final String kodeProduksi;

  SampleItemModel({
    required this.produkId,
    this.produkNama = '',
    required this.dus,
    required this.pcs,
    required this.expDate,
    required this.kodeProduksi,
  });
}

class SampleController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var salesKel = ''.obs;
  var salesCabang = ''.obs;
  var salesInitial = ''.obs;
  var noKendaraan = ''.obs;
  var selectedDate = ''.obs;

  // ── Customer selection ────────────────────────────────────────
  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();

  // ── Product selection ─────────────────────────────────────────
  var produkList = <ProdukModel>[].obs;

  // ── Sample items (pending save) ───────────────────────────────
  var sampleItems = <SampleItemModel>[].obs;

  // ── Recap data ────────────────────────────────────────────────
  var sampleRecap = <DataSampel>[].obs;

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
      salesKel.value = prefs.getString('sales_kel') ?? '';
      salesCabang.value = prefs.getString('sales_cabang') ?? '';
      salesInitial.value = prefs.getString('sales_initial') ?? '';
      noKendaraan.value = prefs.getString('kendaraan') ?? '';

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
  // SAMPLE ITEM MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Add a sample item to the pending list.
  /// Validates qty constraints (0-9999) and kodeProduksi length (max 50).
  Future<void> addSampleItem(
    String produkId,
    int dus,
    int pcs,
    String expDate,
    String kodeProduksi,
  ) async {
    // Validate qty ranges
    if (dus < 0 || dus > 9999) {
      Get.snackbar('Input Invalid', 'Qty dus harus antara 0 - 9999.');
      return;
    }
    if (pcs < 0 || pcs > 9999) {
      Get.snackbar('Input Invalid', 'Qty pcs harus antara 0 - 9999.');
      return;
    }
    if (dus == 0 && pcs == 0) {
      Get.snackbar('Input Invalid', 'Qty dus atau pcs harus diisi.');
      return;
    }
    if (kodeProduksi.length > 50) {
      Get.snackbar('Input Invalid', 'Kode produksi maksimal 50 karakter.');
      return;
    }

    // Resolve product name
    final product = produkList.firstWhereOrNull((p) => p.idProd == produkId);
    final produkNama = product?.nama ?? produkId;

    sampleItems.add(SampleItemModel(
      produkId: produkId,
      produkNama: produkNama,
      dus: dus,
      pcs: pcs,
      expDate: expDate,
      kodeProduksi: kodeProduksi,
    ));
  }

  /// Remove a sample item from the pending list by index.
  void removeSampleItem(int index) {
    if (index >= 0 && index < sampleItems.length) {
      sampleItems.removeAt(index);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  /// Validate that a customer is selected and at least one product is added.
  String? validate() {
    if (selectedCustomer.value == null) {
      return 'Customer harus dipilih.';
    }
    if (sampleItems.isEmpty) {
      return 'Minimal satu produk harus ditambahkan.';
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════════
  // NOTA GENERATION
  // ═══════════════════════════════════════════════════════════════

  /// Generate a sample nota number with date-based prefix + 2-digit sequential suffix.
  /// Format: {MonthChar}{YY}{DD}{kelilingan}{seq:2}
  /// Month: A=1, B=2, ..., L=12
  String generateSampleNota() {
    final parts = selectedDate.value.split('-');
    if (parts.length != 3) return '';

    final yearStr = parts[0].substring(2, 4); // "25"
    final monthVal = int.parse(parts[1]); // 1-12
    final dayStr = parts[2]; // "04"

    // Month to character: 1->A, 2->B, ...
    final monthChar = String.fromCharCode(monthVal - 1 + 65);

    final kel = salesInitial.value.isNotEmpty ? salesInitial.value : 'K01';
    final prefix = '$monthChar$yearStr$dayStr$kel';

    return prefix;
  }

  /// Get the next sequential number for a given prefix from the database.
  Future<String> _getNextNotaNumber() async {
    final prefix = generateSampleNota();
    if (prefix.isEmpty) return '';

    final db = await _dbHelper.database;
    final res = await db.rawQuery(
      "SELECT nonota FROM tb_sampel WHERE substr(nonota, 1, ?) = ?",
      [prefix.length, prefix],
    );

    final nextNo = res.length + 1;
    final suffix = nextNo.toString().padLeft(2, '0');
    return '$prefix$suffix';
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE SAMPLE
  // ═══════════════════════════════════════════════════════════════

  /// Save the current sample entry to DatabaseHelper (tb_sampel and tb_sampel_detail).
  Future<void> saveSample() async {
    final validationError = validate();
    if (validationError != null) {
      Get.snackbar('Validasi Gagal', validationError);
      return;
    }

    try {
      isLoading.value = true;

      final db = await _dbHelper.database;
      final cust = selectedCustomer.value!;
      final nonota = await _getNextNotaNumber();
      final dateStr = selectedDate.value;
      final nowStr = DateTime.now().toString();

      // Insert sample header into tb_sampel
      await db.insert('tb_sampel', {
        'tgl': dateStr,
        'nonota': nonota,
        'kelilingan': noKendaraan.value,
        'id_cust': cust.idCust,
        'daerah': cust.daerah,
        'customer': cust.nama,
        'totalTransaksi': sampleItems.length,
        'totalBayar': 0,
        'caraBayar': '0',
        'diskon': '0',
        'waktu_awal': nowStr,
        'waktu_akhir': nowStr,
        'custSaldo': '0',
        'buktiBayar': ' ',
        'custBank': ' ',
        'keterangan': ' ',
        'statusSync': '0',
        'lokasi': '',
        'jmlCetak': 0,
        'statusPrintSOS': '0',
        'noso': '',
        'delnote': '',
        'prsdisklain': 0,
        'bayarbank': 0,
        'bayartransfer': 0,
        'bayartunai': 0,
        'banknorek': '',
        'totalpoin': 0,
        'bruto': 0,
        'statAktif': '',
        'sales': salesName.value,
        'apk_versi': '',
        'notes_sales': '',
        'cabang': salesCabang.value,
        'statRead': '',
        'statTagihan': '',
        'statPromoPoin': '',
        'totalBayar2': 0,
        'caraBayar2': '',
        'banknorek2': '',
        'bayarbank2': 0,
        'custBank2': '',
        'bayartransfer2': 0,
        'buktiBayar2': '',
        'bayartunai2': 0,
      });

      // Insert sample details into tb_sampel_detail
      for (final item in sampleItems) {
        await db.insert('tb_sampel_detail', {
          'nonota': nonota,
          'produk': item.produkId,
          'qty': item.dus,
          'pcs': item.pcs,
          'harga': 0,
          'jumlah': 0,
          'poin': 0,
          'waktu': DateTime.now().toString().substring(11, 19),
          'printSOS': '0',
          'status': '0',
          'tanggal': dateStr,
          'sales': salesName.value,
          'statSync': '0',
          'id_cust': cust.idCust,
          'nokend': noKendaraan.value,
          'diskon': '0',
          'nobs': '',
          'batalnota': '',
          'sachet': '',
          'tgl_ajuan': '',
          'cabang': salesCabang.value,
        });

        // Also insert into tb_sampel_kdprod for expiry/production code tracking
        await db.insert('tb_sampel_kdprod', {
          'tgl': dateStr,
          'idcust': cust.idCust,
          'produk': item.produkId,
          'kategori': produkList
                  .firstWhereOrNull((p) => p.idProd == item.produkId)
                  ?.kategori ??
              '',
          'exp_date': item.expDate,
          'kode_produksi': item.kodeProduksi,
          'dus': item.dus,
          'pcs': item.pcs,
          'nokend1': noKendaraan.value,
          'nokend2': '',
          'sales': salesName.value,
          'nonota': nonota,
        });
      }

      // Clear the form for the next entry
      selectedCustomer.value = null;
      sampleItems.clear();

      // Reload recap
      await loadRecap();

      Get.snackbar('Sukses', 'Sampel $nonota berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan sampel: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  /// Load recap showing entries grouped by customer for the current date.
  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final dateStr = selectedDate.value;

      final res = await db.query(
        'tb_sampel',
        where: 'tgl = ?',
        whereArgs: [dateStr],
        orderBy: 'customer ASC',
      );

      sampleRecap.value = res.map((m) => DataSampel.fromMap({
            'tgl': m['tgl']?.toString() ?? '',
            'nonota': m['nonota']?.toString() ?? '',
            'kelilingan': m['kelilingan']?.toString() ?? '',
            'id_cust': m['id_cust']?.toString() ?? '',
            'daerah': m['daerah']?.toString() ?? '',
            'customer': m['customer']?.toString() ?? '',
            'total_transaksi': m['totalTransaksi'] ?? 0,
            'status_sync': m['statusSync']?.toString() ?? '0',
            'sales': m['sales']?.toString() ?? '',
            'cabang': m['cabang']?.toString() ?? '',
          })).toList();
    } catch (e) {
      Get.log('Error loading recap: $e');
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
