import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/models.dart';
import '../../data/providers/api_provider.dart';

/// Controller for the Target module.
///
/// Fetches and displays sales target data from the server across
/// multiple tabs: Global detail, Category points, Product points, Customer.
/// Supports month/year filtering and product-level sub-category filtering.
///
/// Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7, 11.8
class TargetController extends GetxController {
  final ApiProvider _apiProvider = ApiProvider();

  // ── Observable state ─────────────────────────────────────────────
  var globalTargets = <DataTarget2Global>[].obs;
  var poinTargets = <DataTarget2Poin>[].obs;
  var poinKategoriTargets = <DataTarget2PoinKategori>[].obs;
  var poinProdukTargets = <DataTarget2PoinProduk>[].obs;
  var selectedMonth = 0.obs;
  var selectedYear = 0.obs;
  var selectedTab = 0.obs;

  // ── Product-level sub-category filter ────────────────────────────
  var selectedSubCategory = 'Global'.obs;
  final subCategories = ['Global', '2in1', '3in1'];

  // ── UI state ─────────────────────────────────────────────────────
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // ── Session data ─────────────────────────────────────────────────
  var salesName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initPeriod();
    _loadSessionAndData();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  void _initPeriod() {
    final now = DateTime.now();
    selectedMonth.value = now.month;
    selectedYear.value = now.year;
  }

  Future<void> _loadSessionAndData() async {
    final prefs = await SharedPreferences.getInstance();
    salesName.value = prefs.getString('sales_name') ?? '';

    // Configure ApiProvider base URL from stored settings
    final domain = prefs.getString('server_address') ?? '';
    final port = prefs.getString('server_port') ?? '';
    if (domain.isNotEmpty && port.isNotEmpty) {
      _apiProvider.setBaseUrl(domain, port);
    }

    await loadTargets();
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD TARGETS
  // ═══════════════════════════════════════════════════════════════

  /// Fetches all target data from the server for the current period.
  ///
  /// Requirement 11.1: Display overall sales target achievement summary
  /// showing target, actual, and percentage for each metric.
  Future<void> loadTargets() async {
    isLoading.value = true;
    errorMessage.value = '';

    final bulan = selectedMonth.value.toString();
    final tahun = selectedYear.value.toString();
    final sales = salesName.value;

    try {
      // Fetch global targets (poin, 2in1, 3in1, OA, EC, NOO)
      final globalResult =
          await _apiProvider.getTargetGlobal(bulan, tahun, sales);
      globalTargets.value = globalResult;

      // Fetch poin targets
      final poinResult =
          await _apiProvider.getTargetPoin(bulan, tahun, sales);
      poinTargets.value = poinResult;

      // Fetch category-level point targets
      final kategoriResult =
          await _apiProvider.getTargetPoinKategori(bulan, tahun, sales);
      poinKategoriTargets.value = kategoriResult;

      // Fetch product-level point targets for selected sub-category
      final produkResult = await _apiProvider.getTargetPoinProduk(
          bulan, tahun, sales, selectedSubCategory.value);
      poinProdukTargets.value = produkResult;
    } catch (e) {
      // Requirement 11.8: Display error message on server failure
      errorMessage.value = 'Gagal mengambil data target. Silakan coba lagi.';
      Get.log('Error loading targets: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PERIOD FILTER
  // ═══════════════════════════════════════════════════════════════

  /// Filters target data by the selected month and year,
  /// reloading all data for the new period.
  ///
  /// Requirement 11.7: Reload all target data for selected period
  /// and update displayed values across all tabs.
  Future<void> filterByPeriod(int month, int year) async {
    selectedMonth.value = month;
    selectedYear.value = year;
    await loadTargets();
  }

  // ═══════════════════════════════════════════════════════════════
  // TAB MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Changes the active tab index.
  /// Tabs: 0 = Global, 1 = Poin Kategori, 2 = Poin Produk, 3 = Customer
  void changeTab(int index) {
    selectedTab.value = index;
  }

  // ═══════════════════════════════════════════════════════════════
  // SUB-CATEGORY FILTER (Product tab)
  // ═══════════════════════════════════════════════════════════════

  /// Filters product-level targets by sub-category (Global, 2in1, 3in1).
  ///
  /// Requirement 11.4: Product-level points filterable by sub-category.
  /// Requirement 11.5: Non-global product points display capaian values.
  Future<void> filterBySubCategory(String sub) async {
    selectedSubCategory.value = sub;

    isLoading.value = true;
    errorMessage.value = '';

    final bulan = selectedMonth.value.toString();
    final tahun = selectedYear.value.toString();
    final sales = salesName.value;

    try {
      final produkResult =
          await _apiProvider.getTargetPoinProduk(bulan, tahun, sales, sub);
      poinProdukTargets.value = produkResult;
    } catch (e) {
      errorMessage.value = 'Gagal mengambil data produk. Silakan coba lagi.';
      Get.log('Error filtering product targets: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Returns the period display string (e.g. "Januari 2024").
  String get periodDisplay {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final monthName = (selectedMonth.value >= 1 && selectedMonth.value <= 12)
        ? months[selectedMonth.value]
        : '';
    return '$monthName ${selectedYear.value}';
  }
}
