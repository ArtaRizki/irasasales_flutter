import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';

/// Controller for the Visit module.
///
/// Manages daily customer visit schedules and records visit changes
/// (ubah kunjung). Stores header records in tb_ubahkunjung and
/// per-product detail records in tb_ubahkunjung_detail.
///
/// Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.6
class VisitController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────────
  var visitList = <Map<String, dynamic>>[].obs;
  var currentKelilingan = ''.obs;
  var currentNokend = ''.obs;

  // ── Session data ─────────────────────────────────────────────────
  var salesName = ''.obs;
  var selectedDate = ''.obs;

  // ── UI state ─────────────────────────────────────────────────────
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    selectedDate.value = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadSessionData();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    salesName.value = prefs.getString('sales_name') ?? '';
    currentKelilingan.value = prefs.getString('sales_kel') ?? '';
    currentNokend.value = prefs.getString('kendaraan') ?? '';
    await loadVisitSchedule();
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD VISIT SCHEDULE
  // ═══════════════════════════════════════════════════════════════

  /// Loads the list of scheduled customer visits for the current date,
  /// filtered by kelilingan route code and nokend (vehicle).
  ///
  /// Returns records with at minimum: idcust, customer name, isjadwal.
  ///
  /// Requirement 10.1: Display scheduled visits for current date
  /// associated with the Sales_Rep's active kelilingan route code
  /// and selected vehicle (nokend).
  Future<void> loadVisitSchedule() async {
    isLoading.value = true;

    try {
      final db = await _dbHelper.database;

      final results = await db.query(
        'tb_jadwal_kunjung',
        columns: ['idcust', 'customer', 'isjadwal'],
        where: 'tanggal = ? AND kelilingan = ? AND nokend = ?',
        whereArgs: [
          selectedDate.value,
          currentKelilingan.value,
          currentNokend.value,
        ],
        orderBy: 'customer ASC',
      );

      visitList.value = results.map((row) => Map<String, dynamic>.from(row)).toList();
    } catch (e) {
      Get.log('Error loading visit schedule: $e');
      visitList.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE VISIT CHANGE (HEADER)
  // ═══════════════════════════════════════════════════════════════

  /// Stores a visit modification record in tb_ubahkunjung.
  ///
  /// Validates that keterangan (reason) is non-empty.
  /// Records cetakjam timestamp in ISO 8601 format (yyyy-MM-dd HH:mm:ss).
  ///
  /// Requirement 10.2: Store change in tb_ubahkunjung with tanggal,
  /// nokend, nopkh, keterangan, sales, statsync='0'.
  /// Requirement 10.3: Prevent save if keterangan is empty.
  /// Requirement 10.5: Record cetakjam in ISO 8601 format.
  Future<void> saveVisitChange(String nopkh, String keterangan) async {
    // Validation: keterangan is required
    if (keterangan.trim().isEmpty) {
      Get.snackbar('Validasi Gagal', 'Keterangan (alasan) harus diisi.');
      return;
    }

    try {
      isLoading.value = true;

      final db = await _dbHelper.database;
      final cetakjam = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      await db.insert('tb_ubahkunjung', {
        'tanggal': selectedDate.value,
        'nokend': currentNokend.value,
        'nopkh': nopkh,
        'keterangan': keterangan.trim(),
        'sales': salesName.value,
        'cetakjam': cetakjam,
        'statsync': '0',
      });

      Get.snackbar('Sukses', 'Perubahan kunjungan berhasil disimpan.');
      await loadVisitSchedule();
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan perubahan kunjungan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE VISIT DETAIL (PER-PRODUCT)
  // ═══════════════════════════════════════════════════════════════

  /// Stores a per-product detail record in tb_ubahkunjung_detail.
  ///
  /// The [detail] map should contain: tanggal, nopkh, idcust, nonota,
  /// idprod, isipeti, isisatu, turunpeti, turunsatu, bayarpeti,
  /// bayarsatu, nominal, bayarnominal, jenis, isjadwal.
  ///
  /// Requirement 10.4: Store one record per product in tb_ubahkunjung_detail
  /// with all quantity fields, monetary values, jenis, isjadwal, sales,
  /// and statsync='0'.
  Future<void> saveVisitDetail(Map<String, dynamic> detail) async {
    try {
      final db = await _dbHelper.database;

      await db.insert('tb_ubahkunjung_detail', {
        'tanggal': detail['tanggal'] ?? selectedDate.value,
        'nopkh': detail['nopkh'] ?? '',
        'idcust': detail['idcust'] ?? '',
        'nonota': detail['nonota'] ?? '',
        'idprod': detail['idprod'] ?? '',
        'isipeti': detail['isipeti'] ?? 0,
        'isisatu': detail['isisatu'] ?? 0,
        'turunpeti': detail['turunpeti'] ?? 0,
        'turunsatu': detail['turunsatu'] ?? 0,
        'bayarpeti': detail['bayarpeti'] ?? 0,
        'bayarsatu': detail['bayarsatu'] ?? 0,
        'nominal': detail['nominal'] ?? 0,
        'bayarnominal': detail['bayarnominal'] ?? 0,
        'jenis': detail['jenis'] ?? '',
        'isjadwal': detail['isjadwal'] ?? 0,
        'sales': salesName.value,
        'statsync': '0',
      });
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan detail kunjungan: $e');
    }
  }
}
