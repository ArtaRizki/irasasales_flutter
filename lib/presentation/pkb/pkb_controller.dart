import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';
import '../../services/location_service.dart';

/// Controller for the PKB (Permohonan Kartu Berlangganan) customer registration module.
///
/// Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 6.8, 6.9
class PkbController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Session data ──────────────────────────────────────────────
  var salesName = ''.obs;
  var salesKel = ''.obs;
  var salesCabang = ''.obs;
  var salesInitial = ''.obs;
  var noKendaraan = ''.obs;
  var selectedDate = ''.obs;

  // ── Form fields (observables) ─────────────────────────────────
  var namaCustomer = ''.obs;
  var namaToko = ''.obs;
  var ktpNik = ''.obs;
  var npwp = ''.obs;
  var alamatUsaha = ''.obs;
  var alamatRumah = ''.obs;
  var rt = ''.obs;
  var rw = ''.obs;
  var kelurahan = ''.obs;
  var kecamatan = ''.obs;
  var kabKota = ''.obs;
  var telp1 = ''.obs;
  var telp2 = ''.obs;
  var caraBayar = ''.obs;
  var koordinat = ''.obs;

  // ── Daerah list from local DB ─────────────────────────────────
  var daerahList = <DaerahModel>[].obs;
  var selectedDaerah = ''.obs;

  // ── Recap data ────────────────────────────────────────────────
  var pkbRecap = <DataPkb>[].obs;

  // ── Detail view ───────────────────────────────────────────────
  var selectedPkbDetail = Rxn<DataPkb>();

  // ── UI state ──────────────────────────────────────────────────
  var isLoading = false.obs;
  var isRecapView = false.obs;
  var isDetailView = false.obs;

  // ── Cara bayar options ────────────────────────────────────────
  final caraBayarOptions = ['TUNAI', 'KREDIT', 'COD'];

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

      await loadDaerahList();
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

  Future<void> loadDaerahList() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_daerah', orderBy: 'daerah');
    daerahList.value = res.map((m) => DaerahModel.fromMap(m)).toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  /// Validates all mandatory PKB fields.
  /// Returns true if valid, false otherwise (displays error snackbar).
  ///
  /// Mandatory: date, customer name, shop name, at least KTP or phone1,
  /// business address, daerah (from predefined list), cara bayar.
  /// Phone numbers must not contain special symbols.
  bool validatePkb() {
    if (selectedDate.value.isEmpty) {
      Get.snackbar('Validasi Gagal', 'Tanggal harus diisi.');
      return false;
    }

    if (namaCustomer.value.trim().isEmpty) {
      Get.snackbar('Validasi Gagal', 'Nama customer harus diisi.');
      return false;
    }

    if (namaToko.value.trim().isEmpty) {
      Get.snackbar('Validasi Gagal', 'Nama toko harus diisi.');
      return false;
    }

    // At least KTP or phone1 must be filled
    if (ktpNik.value.trim().isEmpty && telp1.value.trim().isEmpty) {
      Get.snackbar('Validasi Gagal', 'KTP/NIK atau Telepon 1 harus diisi.');
      return false;
    }

    if (alamatUsaha.value.trim().isEmpty) {
      Get.snackbar('Validasi Gagal', 'Alamat usaha harus diisi.');
      return false;
    }

    // Daerah must match predefined list
    if (selectedDaerah.value.isEmpty) {
      Get.snackbar('Validasi Gagal', 'Daerah harus dipilih.');
      return false;
    }
    final matchesDaerah = daerahList.any(
      (d) => d.daerah == selectedDaerah.value,
    );
    if (!matchesDaerah) {
      Get.snackbar('Validasi Gagal', 'Daerah tidak valid. Pilih dari daftar.');
      return false;
    }

    if (caraBayar.value.isEmpty) {
      Get.snackbar('Validasi Gagal', 'Cara bayar harus dipilih.');
      return false;
    }

    // Phone symbol validation: reject special characters
    if (!_isValidPhone(telp1.value) && telp1.value.trim().isNotEmpty) {
      Get.snackbar('Validasi Gagal', 'Telepon 1 tidak boleh mengandung simbol.');
      return false;
    }
    if (!_isValidPhone(telp2.value) && telp2.value.trim().isNotEmpty) {
      Get.snackbar('Validasi Gagal', 'Telepon 2 tidak boleh mengandung simbol.');
      return false;
    }

    return true;
  }

  /// Validates that a phone number contains only digits, spaces, and dashes.
  /// Rejects special characters like @, #, $, etc.
  bool _isValidPhone(String phone) {
    if (phone.trim().isEmpty) return true;
    // Allow digits, spaces, dashes, and plus sign only
    final regex = RegExp(r'^[0-9\s\-\+]+$');
    return regex.hasMatch(phone.trim());
  }

  // ═══════════════════════════════════════════════════════════════
  // ID GENERATION
  // ═══════════════════════════════════════════════════════════════

  /// Generate PKB number: "PKB" + YY + MM + 4-digit sequential + kelilingan + kota code
  String generatePkbNumber() {
    final now = DateTime.now();
    final yy = DateFormat('yy').format(now);
    final mm = DateFormat('MM').format(now);
    final kel = salesKel.value.isNotEmpty ? salesKel.value : '01';

    // Get kota code from cabang or default
    final kota = salesCabang.value.isNotEmpty ? salesCabang.value : '01';

    // Sequential will be determined asynchronously; here we build the prefix
    return 'PKB$yy$mm%SEQ%$kel$kota';
  }

  /// Get full PKB number with sequential from database.
  Future<String> _getFullPkbNumber() async {
    final now = DateTime.now();
    final yy = DateFormat('yy').format(now);
    final mm = DateFormat('MM').format(now);
    final kel = salesKel.value.isNotEmpty ? salesKel.value : '01';
    final kota = salesCabang.value.isNotEmpty ? salesCabang.value : '01';

    final prefix = 'PKB$yy$mm';
    final suffix = '$kel$kota';

    final db = await _dbHelper.database;
    // Count existing PKB records for this month to determine sequence
    final res = await db.rawQuery(
      "SELECT COUNT(*) as cnt FROM tb_pkb WHERE nopkb LIKE ?",
      ['$prefix%'],
    );

    final count = (res.first['cnt'] as int?) ?? 0;
    final seq = (count + 1).toString().padLeft(4, '0');

    return '$prefix$seq$suffix';
  }

  /// Generate a unique customer ID.
  /// Format: "C" + timestamp-based unique portion
  String generateCustomerId() {
    final now = DateTime.now();
    final timestamp = DateFormat('yyMMddHHmmss').format(now);
    final kel = salesKel.value.isNotEmpty ? salesKel.value : '01';
    return 'C$kel$timestamp';
  }

  // ═══════════════════════════════════════════════════════════════
  // GPS CAPTURE
  // ═══════════════════════════════════════════════════════════════

  /// Capture GPS coordinates via LocationService. Allows empty if unavailable.
  Future<void> captureGps() async {
    try {
      final locationService = Get.find<LocationService>();
      final location = await locationService.getCurrentLocation(timeoutSeconds: 30);
      final lat = location['latitude'] ?? 0.0;
      final lng = location['longitude'] ?? 0.0;
      koordinat.value = '$lat,$lng';
    } catch (e) {
      // GPS unavailable — store empty as per requirement 6.8
      koordinat.value = '';
      Get.log('GPS capture failed (allowed): $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE PKB
  // ═══════════════════════════════════════════════════════════════

  /// Save the PKB form to tb_pkb with sync status "0".
  Future<void> savePkb() async {
    if (!validatePkb()) return;

    try {
      isLoading.value = true;

      // Capture GPS (allow empty if unavailable)
      await captureGps();

      final db = await _dbHelper.database;
      final nopkb = await _getFullPkbNumber();
      final idcust = generateCustomerId();
      final dateStr = selectedDate.value;

      final pkbData = {
        'nopkb': nopkb,
        'tanggal': dateStr,
        'idcust': idcust,
        'nama': namaCustomer.value.trim(),
        'ktp': ktpNik.value.trim(),
        'npwp': npwp.value.trim(),
        'alamatusaha': alamatUsaha.value.trim(),
        'alamatrumah': alamatRumah.value.trim(),
        'rtrumah': rt.value.trim(),
        'rwrumah': rw.value.trim(),
        'desarumah': kelurahan.value.trim(),
        'camatrumah': kecamatan.value.trim(),
        'kabkodyarumah': kabKota.value.trim(),
        'daerah': selectedDaerah.value,
        'telp1': telp1.value.trim(),
        'telp2': telp2.value.trim(),
        'carabayar': caraBayar.value,
        'statcust': 'NEW',
        'salespkb': salesName.value,
        'tmptelp': '',
        'wkttmptelp': '',
        'salestmptelp': '',
        'statsync': '0',
        'namatoko': namaToko.value.trim(),
        'koordinat': koordinat.value,
      };

      await db.insert('tb_pkb', pkbData);

      // Clear form for next entry
      _clearForm();

      // Reload recap
      await loadRecap();

      Get.snackbar('Sukses', 'PKB $nopkb berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan PKB: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP
  // ═══════════════════════════════════════════════════════════════

  /// Load all PKB forms showing sync status.
  Future<void> loadRecap() async {
    try {
      final db = await _dbHelper.database;
      final res = await db.query(
        'tb_pkb',
        orderBy: 'tanggal DESC, nopkb DESC',
      );

      pkbRecap.value = res.map((m) => DataPkb.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading PKB recap: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // DETAIL VIEW
  // ═══════════════════════════════════════════════════════════════

  /// Show full-screen detail for a specific PKB record.
  void showDetail(DataPkb pkb) {
    selectedPkbDetail.value = pkb;
    isDetailView.value = true;
  }

  void closeDetail() {
    selectedPkbDetail.value = null;
    isDetailView.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════════

  void toggleView() {
    isRecapView.value = !isRecapView.value;
    if (isRecapView.value) {
      isDetailView.value = false;
    }
  }

  void _clearForm() {
    namaCustomer.value = '';
    namaToko.value = '';
    ktpNik.value = '';
    npwp.value = '';
    alamatUsaha.value = '';
    alamatRumah.value = '';
    rt.value = '';
    rw.value = '';
    kelurahan.value = '';
    kecamatan.value = '';
    kabKota.value = '';
    telp1.value = '';
    telp2.value = '';
    caraBayar.value = '';
    koordinat.value = '';
    selectedDaerah.value = '';
  }
}
