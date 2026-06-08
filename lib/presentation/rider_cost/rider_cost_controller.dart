import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';
import '../../data/models/data_biaya_rider.dart';
import '../../data/models/data_biaya_rider_rinci.dart';

/// Controller for the Rider Cost module.
///
/// Manages rider operational cost entries including adding cost items,
/// calculating totals, saving to database, and locking entries.
///
/// Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7, 9.8
class RiderCostController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Cost type options ──────────────────────────────────────────────────────
  static const List<String> costTypes = [
    'BBM',
    'PARKIR',
    'TIMBANGAN',
    'UANG MAKAN',
    'MAINTENANCE',
    'LAINNYA',
  ];

  // ── Payment method options ─────────────────────────────────────────────────
  static const List<String> paymentMethods = ['TUNAI', 'FLASH'];

  // ── Observable state ───────────────────────────────────────────────────────
  var costItems = <DataBiayaRiderRinci>[].obs;
  var totalCost = 0.obs;
  var isLocked = false.obs;
  var lockTimestamp = ''.obs;

  // ── Session data ───────────────────────────────────────────────────────────
  var salesName = ''.obs;
  var nokend = ''.obs;
  var cabang = ''.obs;

  // ── Header data ────────────────────────────────────────────────────────────
  var idbiaya = ''.obs;
  var createdAt = ''.obs;

  // ── Loading / error state ──────────────────────────────────────────────────
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSessionData();
    _initHeader();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    salesName.value = prefs.getString('sales_name') ?? '';
    nokend.value = prefs.getString('nokend') ?? '';
    cabang.value = prefs.getString('sales_cabang') ?? '';
  }

  void _initHeader() {
    final now = DateTime.now();
    createdAt.value = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    idbiaya.value =
        '${DateFormat('yyyyMMddHHmmss').format(now)}_${now.millisecondsSinceEpoch}';
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Adds a cost item to the current entry.
  ///
  /// Validates that [jenis] is not empty and [nominal] is between 1 and 999999999.
  /// Rejects additions when the entry is locked.
  Future<void> addCostItem(
    String jenis,
    int nominal,
    String cBayar,
    String catatan,
  ) async {
    // Reject if locked
    if (isLocked.value) {
      errorMessage.value =
          'Entry sudah dikunci. Tidak dapat menambah item biaya.';
      Get.snackbar('Ditolak', errorMessage.value);
      return;
    }

    // Validate cost type
    if (jenis.isEmpty) {
      errorMessage.value = 'Jenis biaya wajib dipilih.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    // Validate amount
    if (nominal < 1 || nominal > 999999999) {
      errorMessage.value = 'Nominal harus antara 1 dan 999.999.999.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    // Validate notes length
    if (catatan.length > 200) {
      errorMessage.value = 'Catatan maksimal 200 karakter.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    errorMessage.value = '';

    final now = DateTime.now();
    final tanggal = DateFormat('yyyy-MM-dd').format(now);

    final item = DataBiayaRiderRinci(
      tanggal: tanggal,
      nokend: nokend.value,
      sales: salesName.value,
      idbiaya: idbiaya.value,
      createdAt: DateFormat('yyyy-MM-dd HH:mm:ss').format(now),
      jenis: jenis,
      catatan: catatan,
      cBayar: cBayar,
      nominal: nominal,
    );

    costItems.add(item);
    calculateTotal();
  }

  /// Removes a cost item at the given index.
  ///
  /// Rejects removal when the entry is locked.
  void removeCostItem(int index) {
    if (isLocked.value) {
      errorMessage.value =
          'Entry sudah dikunci. Tidak dapat menghapus item biaya.';
      Get.snackbar('Ditolak', errorMessage.value);
      return;
    }

    if (index >= 0 && index < costItems.length) {
      costItems.removeAt(index);
      calculateTotal();
    }
  }

  /// Calculates the total cost as the sum of all item nominals.
  void calculateTotal() {
    int sum = 0;
    for (final item in costItems) {
      sum += item.nominal;
    }
    totalCost.value = sum;
  }

  /// Saves the cost entry header to tb_biaya_rider and details to
  /// tb_biaya_rider_rinci via DatabaseHelper.
  Future<void> saveCostEntry() async {
    if (costItems.isEmpty) {
      errorMessage.value = 'Tambahkan minimal satu item biaya.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final db = await _dbHelper.database;
      final now = DateTime.now();
      final tanggal = DateFormat('yyyy-MM-dd').format(now);

      // Save header to tb_biaya_rider
      final header = DataBiayaRider(
        tanggal: tanggal,
        nokend: nokend.value,
        sales: salesName.value,
        idbiaya: idbiaya.value,
        createdAt: createdAt.value,
        total: totalCost.value,
        kunciAt: lockTimestamp.value,
      );

      await db.insert('tb_biaya_rider', header.toMap());

      // Save details to tb_biaya_rider_rinci
      for (final item in costItems) {
        await db.insert('tb_biaya_rider_rinci', item.toMap());
      }

      isLoading.value = false;
      Get.snackbar('Sukses', 'Biaya rider berhasil disimpan.');
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Gagal menyimpan biaya rider: $e';
      Get.snackbar('Error', errorMessage.value);
    }
  }

  /// Locks the current entry with a timestamp.
  ///
  /// Once locked, no further additions, edits, or deletions are allowed.
  Future<void> lockEntry() async {
    if (costItems.isEmpty) {
      errorMessage.value = 'Tidak ada item untuk dikunci.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    final now = DateTime.now();
    lockTimestamp.value = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    isLocked.value = true;

    // Update header in database if already saved
    try {
      final db = await _dbHelper.database;
      await db.update(
        'tb_biaya_rider',
        {'kunci_at': lockTimestamp.value},
        where: 'idbiaya = ?',
        whereArgs: [idbiaya.value],
      );
    } catch (_) {
      // Header might not be saved yet - will be included on next save
    }

    Get.snackbar('Dikunci', 'Entry biaya rider telah dikunci.');
  }
}
