import 'package:get/get.dart';

import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';
import '../../data/providers/api_provider.dart';
import '../../services/network_monitor.dart';

/// Controller for the Average Purchase module.
///
/// Provides:
/// - Daerah selector filtering customer list from local DB
/// - Fetch product-level purchase history from server via ApiProvider
/// - Display product ID, last purchase date, total qty, avg qty per product
/// - Loading indicator during fetch
/// - Handle empty results and server errors
/// - Sort by product ID or last purchase date (asc/desc)
///
/// Requirements: 16.1, 16.2, 16.3, 16.4, 16.5, 16.6
class AveragePurchaseController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final NetworkMonitor _networkMonitor = Get.find<NetworkMonitor>();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Daerah / Customer selection ───────────────────────────────
  var daerahList = <DaerahModel>[].obs;
  var customerList = <CustomerModel>[].obs;
  var selectedDaerah = ''.obs;
  var selectedCustomer = Rxn<CustomerModel>();

  // ── Purchase history data ─────────────────────────────────────
  var purchaseHistory = <DataRataAmbil>[].obs;

  // ── Sorting ───────────────────────────────────────────────────
  var sortField = ''.obs;
  var sortAscending = true.obs;

  // ── UI state ──────────────────────────────────────────────────
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var noDataMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadDaerahList();
  }

  // ═══════════════════════════════════════════════════════════════
  // DATA LOADING
  // ═══════════════════════════════════════════════════════════════

  /// Loads daerah list from local database for the region selector.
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
  // DAERAH → CUSTOMER FILTER (Requirement 16.1)
  // ═══════════════════════════════════════════════════════════════

  /// When a daerah is selected, loads customers filtered by that region.
  Future<void> onDaerahChanged(String daerah) async {
    selectedDaerah.value = daerah;
    selectedCustomer.value = null;
    customerList.clear();
    purchaseHistory.clear();
    errorMessage.value = '';
    noDataMessage.value = '';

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
      Get.log('Error loading customers for daerah: $e');
    }
  }

  /// Sets the selected customer.
  void onCustomerChanged(CustomerModel? customer) {
    selectedCustomer.value = customer;
    purchaseHistory.clear();
    errorMessage.value = '';
    noDataMessage.value = '';
  }

  // ═══════════════════════════════════════════════════════════════
  // FETCH HISTORY (Requirement 16.2, 16.3, 16.4, 16.5)
  // ═══════════════════════════════════════════════════════════════

  /// Fetches product-level purchase history from the server for the
  /// selected customer.
  ///
  /// Requirement 16.2: Fetch from server via ApiProvider.getRataAmbil
  /// Requirement 16.3: Display loading indicator during fetch
  /// Requirement 16.4: Show message when no data is available
  /// Requirement 16.5: Show error message on server failure
  Future<void> fetchHistory() async {
    if (selectedCustomer.value == null) {
      errorMessage.value = 'Pilih customer terlebih dahulu.';
      return;
    }

    if (!_networkMonitor.isConnected) {
      errorMessage.value = 'Tidak ada koneksi jaringan.';
      return;
    }

    errorMessage.value = '';
    noDataMessage.value = '';
    isLoading.value = true;

    try {
      final idcust = selectedCustomer.value!.idCust;
      final results = await _apiProvider.getRataAmbil(idcust);

      if (results.isEmpty) {
        purchaseHistory.clear();
        noDataMessage.value = 'Tidak ada data rata-rata ambil untuk customer ini.';
      } else {
        purchaseHistory.value = results;
        // Apply current sort if any
        if (sortField.value.isNotEmpty) {
          _applySort();
        }
      }
    } catch (e) {
      purchaseHistory.clear();
      errorMessage.value = 'Gagal mengambil data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SORT (Requirement 16.6)
  // ═══════════════════════════════════════════════════════════════

  /// Sorts the displayed list by the given field in the given order.
  ///
  /// Supported fields: 'idprod' (product ID), 'lastDate' (last purchase date).
  void sortBy(String field, bool ascending) {
    sortField.value = field;
    sortAscending.value = ascending;
    _applySort();
  }

  void _applySort() {
    if (purchaseHistory.isEmpty) return;

    final sorted = List<DataRataAmbil>.from(purchaseHistory);

    sorted.sort((a, b) {
      int result;
      switch (sortField.value) {
        case 'idprod':
          result = a.idprod.compareTo(b.idprod);
          break;
        case 'lastDate':
          result = a.lastDate.compareTo(b.lastDate);
          break;
        default:
          result = 0;
      }
      return sortAscending.value ? result : -result;
    });

    purchaseHistory.value = sorted;
  }
}
