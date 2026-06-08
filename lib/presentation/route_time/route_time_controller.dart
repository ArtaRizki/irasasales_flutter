import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';
import '../../data/models/sales_setting_model.dart';

/// Controller for the Route Time module (Waktu Keliling).
///
/// Manages route start/end timestamps, vehicle selection, fuel data,
/// and persistence to tb_sales_rekap.
///
/// Requirements: 17.1, 17.2, 17.3, 17.4, 17.5
class RouteTimeController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Fuel type options ──────────────────────────────────────────────────────
  static const List<String> fuelTypes = ['Solar', 'Pertalite', 'Pertamax'];

  // ── Payment method options ─────────────────────────────────────────────────
  static const List<String> paymentMethods = ['Tunai', 'Flash'];

  // ── Observable state ───────────────────────────────────────────────────────
  var startTime = ''.obs;
  var endTime = ''.obs;
  var selectedVehicle = ''.obs;
  var vehicleList = <KendaraanInitModel>[].obs;
  var fuelType = ''.obs;
  var fuelCost = 0.obs;
  var fuelPaymentMethod = ''.obs;

  // ── Session data ───────────────────────────────────────────────────────────
  var salesName = ''.obs;
  var cabang = ''.obs;

  // ── Loading / error state ──────────────────────────────────────────────────
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSessionData();
    _loadExistingRouteForToday();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    salesName.value = prefs.getString('sales_name') ?? '';
    cabang.value = prefs.getString('sales_cabang') ?? '';
    selectedVehicle.value = prefs.getString('kendaraan') ?? '';

    // Load vehicle list from SharedPreferences (stored as JSON during login)
    await _loadVehicleList();
  }

  Future<void> _loadVehicleList() async {
    try {
      final db = await _dbHelper.database;
      // Try loading vehicles from the local database (tb_kendaraan or init data)
      final results = await db.query('tb_kendaraan');
      if (results.isNotEmpty) {
        vehicleList.value = results
            .map((row) => KendaraanInitModel(
                  nokend: row['nokend']?.toString() ?? '',
                  driver: row['driver']?.toString() ?? '',
                  cabang: row['cabang']?.toString() ?? '',
                ))
            .toList();
      }
    } catch (_) {
      // If table doesn't exist or is empty, use current vehicle from session
      if (selectedVehicle.value.isNotEmpty) {
        vehicleList.value = [
          KendaraanInitModel(
            nokend: selectedVehicle.value,
            driver: '',
            cabang: cabang.value,
          ),
        ];
      }
    }
  }

  /// Loads any existing route time record for today to restore state.
  Future<void> _loadExistingRouteForToday() async {
    try {
      final db = await _dbHelper.database;
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      final results = await db.query(
        'tb_sales_rekap',
        where: 'tanggal = ? AND sales = ?',
        whereArgs: [today, salesName.value],
        limit: 1,
      );

      if (results.isNotEmpty) {
        final row = results.first;
        final waktu = row['waktu']?.toString() ?? '';
        if (waktu.isNotEmpty) {
          final parts = waktu.split('-');
          if (parts.isNotEmpty && parts[0].trim().isNotEmpty) {
            startTime.value = parts[0].trim();
          }
          if (parts.length > 1 && parts[1].trim().isNotEmpty) {
            endTime.value = parts[1].trim();
          }
        }
        selectedVehicle.value = row['nokend1']?.toString() ?? selectedVehicle.value;
      }
    } catch (_) {
      // No existing record found, which is fine
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Returns true if there is an active route (started but not ended).
  bool hasActiveRoute() {
    return startTime.value.isNotEmpty && endTime.value.isEmpty;
  }

  /// Records the start timestamp for the current route.
  ///
  /// Rejects if there is already an active route (started but not ended).
  /// Requires a vehicle to be selected.
  Future<void> startRoute() async {
    errorMessage.value = '';

    // Prevent starting if there is an active route not yet ended
    if (hasActiveRoute()) {
      errorMessage.value =
          'Rute saat ini belum diakhiri. Akhiri rute terlebih dahulu.';
      Get.snackbar('Ditolak', errorMessage.value);
      return;
    }

    // Validate vehicle selection
    if (selectedVehicle.value.isEmpty) {
      errorMessage.value = 'Pilih kendaraan terlebih dahulu.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    final now = DateTime.now();
    startTime.value = DateFormat('HH:mm').format(now);

    Get.snackbar('Sukses', 'Rute dimulai pada ${startTime.value}');
  }

  /// Records the end timestamp for the current route.
  ///
  /// Rejects if no start has been recorded for the current date.
  Future<void> endRoute() async {
    errorMessage.value = '';

    // Reject if no start recorded
    if (startTime.value.isEmpty) {
      errorMessage.value =
          'Tidak dapat mengakhiri rute. Mulai rute terlebih dahulu.';
      Get.snackbar('Ditolak', errorMessage.value);
      return;
    }

    // Reject if already ended
    if (endTime.value.isNotEmpty) {
      errorMessage.value = 'Rute sudah diakhiri.';
      Get.snackbar('Ditolak', errorMessage.value);
      return;
    }

    final now = DateTime.now();
    endTime.value = DateFormat('HH:mm').format(now);

    Get.snackbar('Sukses', 'Rute diakhiri pada ${endTime.value}');
  }

  /// Saves route time data to tb_sales_rekap including vehicle, fuel type,
  /// fuel cost, payment method, branch, and start/end timestamps.
  Future<void> saveRouteTime() async {
    errorMessage.value = '';

    // Validate start time exists
    if (startTime.value.isEmpty) {
      errorMessage.value = 'Mulai rute terlebih dahulu.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    // Validate vehicle selection
    if (selectedVehicle.value.isEmpty) {
      errorMessage.value = 'Pilih kendaraan terlebih dahulu.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    // Validate fuel type
    if (fuelType.value.isEmpty) {
      errorMessage.value = 'Pilih jenis BBM.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    // Validate fuel payment method
    if (fuelPaymentMethod.value.isEmpty) {
      errorMessage.value = 'Pilih cara bayar BBM.';
      Get.snackbar('Validasi Gagal', errorMessage.value);
      return;
    }

    isLoading.value = true;

    try {
      final db = await _dbHelper.database;
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // Construct waktu field: "HH:mm-HH:mm"
      final waktu = endTime.value.isNotEmpty
          ? '${startTime.value}-${endTime.value}'
          : startTime.value;

      final data = <String, dynamic>{
        'tanggal': today,
        'nokend1': selectedVehicle.value,
        'nokend2': '',
        'sales': salesName.value,
        'cabang': cabang.value,
        'liter1': 0.0,
        'liter2': 0.0,
        'cara_bayar1': fuelPaymentMethod.value,
        'cara_bayar2': '',
        'harga_bbm1': fuelCost.value,
        'harga_bbm2': 0,
        'waktu': waktu,
      };

      // Check if a record for today already exists
      final existing = await db.query(
        'tb_sales_rekap',
        where: 'tanggal = ? AND sales = ?',
        whereArgs: [today, salesName.value],
      );

      if (existing.isNotEmpty) {
        await db.update(
          'tb_sales_rekap',
          data,
          where: 'tanggal = ? AND sales = ?',
          whereArgs: [today, salesName.value],
        );
      } else {
        await db.insert('tb_sales_rekap', data);
      }

      isLoading.value = false;
      Get.snackbar('Sukses', 'Waktu keliling berhasil disimpan.');
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Gagal menyimpan waktu keliling: $e';
      Get.snackbar('Error', errorMessage.value);
    }
  }

  /// Sets the selected vehicle from the vehicle list.
  void selectVehicle(String nokend) {
    selectedVehicle.value = nokend;
  }

  /// Sets the fuel type.
  void selectFuelType(String type) {
    fuelType.value = type;
  }

  /// Sets the fuel cost.
  void setFuelCost(int cost) {
    fuelCost.value = cost;
  }

  /// Sets the fuel payment method.
  void selectPaymentMethod(String method) {
    fuelPaymentMethod.value = method;
  }
}
