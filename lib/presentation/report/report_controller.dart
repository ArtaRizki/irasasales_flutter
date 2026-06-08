import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';
import '../../data/providers/api_provider.dart';
import '../../services/network_monitor.dart';

/// Controller for the Report module.
///
/// Provides:
/// - Points report: area, customer, date, product, qty (dus/pcs), points
/// - Sales order report: order date, number, area, customer, product, qty,
///   price, points, delivery date, vehicle, status, delnote
/// - Date range filter: start ≤ end, max 2 months difference
/// - Area filter → customer sub-filter within that area
///
/// Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7
class ReportController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final NetworkMonitor _networkMonitor = Get.find<NetworkMonitor>();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Report data ──────────────────────────────────────────────────
  var pointEntries = <Map<String, dynamic>>[].obs;
  var orderEntries = <DataLaporanso>[].obs;

  // ── Filters ──────────────────────────────────────────────────────
  var startDate = ''.obs;
  var endDate = ''.obs;
  var selectedDaerah = ''.obs;
  var selectedCustomer = ''.obs;

  // ── Area/Customer filter lists ───────────────────────────────────
  var daerahList = <DaerahModel>[].obs;
  var customerList = <CustomerModel>[].obs;

  // ── UI state ─────────────────────────────────────────────────────
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var noDataMessage = ''.obs;

  // ── Session ──────────────────────────────────────────────────────
  var salesName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Default date range to current date
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    startDate.value = today;
    endDate.value = today;
    _loadSessionAndFilters();
  }

  Future<void> _loadSessionAndFilters() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      salesName.value = prefs.getString('sales_name') ?? '';
      await _loadDaerahList();
    } catch (e) {
      Get.log('Error loading session data: $e');
    }
  }

  Future<void> _loadDaerahList() async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query('tb_daerah', orderBy: 'daerah');
      daerahList.value = res.map((m) => DaerahModel.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading daerah list: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // AREA → CUSTOMER SUB-FILTER (Requirement 12.4)
  // ═══════════════════════════════════════════════════════════════

  /// When an area is selected, loads customers within that area.
  Future<void> onDaerahChanged(String daerah) async {
    selectedDaerah.value = daerah;
    selectedCustomer.value = '';
    customerList.clear();

    if (daerah.isEmpty) return;

    try {
      final db = await _dbHelper.database;
      final res = await db.query(
        'tb_customer',
        where: 'daerah = ?',
        whereArgs: [daerah],
        orderBy: 'nama',
      );
      customerList.value = res.map((m) => CustomerModel.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading customers for area: $e');
    }
  }

  /// Sets the selected customer filter.
  void onCustomerChanged(String idcust) {
    selectedCustomer.value = idcust;
  }

  // ═══════════════════════════════════════════════════════════════
  // DATE RANGE VALIDATION (Requirement 12.3)
  // ═══════════════════════════════════════════════════════════════

  /// Validates date range: start ≤ end AND difference ≤ 2 months.
  bool validateDateRange() {
    if (startDate.value.isEmpty || endDate.value.isEmpty) return false;

    try {
      final start = DateTime.parse(startDate.value);
      final end = DateTime.parse(endDate.value);

      // Start must not be after end
      if (start.isAfter(end)) return false;

      // Difference must not exceed 2 months
      // Calculate by adding 2 months to start and checking end is not after
      final maxEnd = DateTime(start.year, start.month + 2, start.day);
      if (end.isAfter(maxEnd)) return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD POINTS REPORT (Requirement 12.1, 12.5, 12.6, 12.7)
  // ═══════════════════════════════════════════════════════════════

  /// Fetches points report from server via ApiProvider.
  /// Shows error if offline (12.6) or no data (12.7).
  Future<void> loadPointsReport() async {
    errorMessage.value = '';
    noDataMessage.value = '';

    // Validate date range
    if (!validateDateRange()) {
      errorMessage.value =
          'Rentang tanggal tidak valid. Tanggal mulai harus ≤ tanggal akhir dan selisih maksimal 2 bulan.';
      return;
    }

    // Check connectivity (Requirement 12.6)
    if (!_networkMonitor.isConnected) {
      errorMessage.value =
          'Laporan membutuhkan koneksi jaringan. Periksa koneksi internet Anda.';
      return;
    }

    try {
      isLoading.value = true;

      final results = await _apiProvider.getLaporanPoin(
        startDate.value,
        endDate.value,
        selectedDaerah.value,
        selectedCustomer.value,
      );

      pointEntries.value = results;

      // Handle empty results (Requirement 12.7)
      if (results.isEmpty) {
        noDataMessage.value =
            'Tidak ada data untuk kriteria yang dipilih.';
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat laporan poin: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD ORDER REPORT (Requirement 12.2, 12.5, 12.6, 12.7)
  // ═══════════════════════════════════════════════════════════════

  /// Fetches sales order report from server via ApiProvider.
  /// Shows error if offline (12.6) or no data (12.7).
  Future<void> loadOrderReport() async {
    errorMessage.value = '';
    noDataMessage.value = '';

    // Validate date range
    if (!validateDateRange()) {
      errorMessage.value =
          'Rentang tanggal tidak valid. Tanggal mulai harus ≤ tanggal akhir dan selisih maksimal 2 bulan.';
      return;
    }

    // Check connectivity (Requirement 12.6)
    if (!_networkMonitor.isConnected) {
      errorMessage.value =
          'Laporan membutuhkan koneksi jaringan. Periksa koneksi internet Anda.';
      return;
    }

    try {
      isLoading.value = true;

      final results = await _apiProvider.getLaporanSO(
        startDate.value,
        endDate.value,
        selectedDaerah.value,
        selectedCustomer.value,
      );

      orderEntries.value = results;

      // Handle empty results (Requirement 12.7)
      if (results.isEmpty) {
        noDataMessage.value =
            'Tidak ada data untuk kriteria yang dipilih.';
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat laporan SO: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // DATE SETTERS
  // ═══════════════════════════════════════════════════════════════

  void setStartDate(String date) {
    startDate.value = date;
  }

  void setEndDate(String date) {
    endDate.value = date;
  }
}
