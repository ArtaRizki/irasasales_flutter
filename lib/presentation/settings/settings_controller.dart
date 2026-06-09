import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/routes.dart';
import '../../data/local/database_helper.dart';
import '../../data/providers/api_provider.dart';

/// Controller for the Settings module.
///
/// Loads and persists application configuration (server address, port, device ID)
/// from/to tb_setting via DatabaseHelper. Validates input and updates ApiProvider
/// base URL in real-time on successful save.
///
/// Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 14.1, 14.2, 19.1, 19.2, 19.3, 19.4, 19.5, 19.6
class SettingsController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────────
  var serverAddress = ''.obs;
  var serverPort = ''.obs;
  var deviceId = ''.obs;
  var isLoading = false.obs;
  var isSaving = false.obs;
  var errorMessage = ''.obs;
  var addressError = ''.obs;
  var portError = ''.obs;

  // ── Toggle switch state (Konfigurasi Umum) ──────────────────────
  var swTanggalTest = false.obs;
  var swCetakSo = false.obs;
  var swLokasiListener = false.obs;
  var swCetakNota = false.obs;
  var swTampilTagihan = false.obs;
  var swCetakSetoran = false.obs;
  var swTampilNota = false.obs;
  var swCetakNotaHarusBayar = false.obs;
  var swTampilSo = false.obs;
  var swCetakPkb = false.obs;
  var swApiDev = false.obs;
  var swTesBarangTurun = false.obs;
  var swLockBarang = false.obs;
  var swHistoriPoin = false.obs;
  var swTampilMintaMuat = false.obs;
  var swCetakTagihan = false.obs;
  var swMainServer = false.obs;
  var swCetakKompetitor = false.obs;
  var swSampelMkt = false.obs;
  var swCetakDenominasi = false.obs;
  var swPkbNt = false.obs;

  // ── Konfigurasi No HP ───────────────────────────────────────────
  var noHp = ''.obs;

  // ── Konfigurasi Buka Simpan Permanen Biaya ──────────────────────
  var tanggalBiaya = ''.obs;

  // ── Konfigurasi Kelilingan ──────────────────────────────────────
  var kelilingan = ''.obs;
  var cabang = ''.obs;

  // ── Konfigurasi Koneksi DB ──────────────────────────────────────
  var dbIp = ''.obs;
  var dbName = ''.obs;
  var dbUser = ''.obs;
  var dbPass = ''.obs;
  var cbDefault = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD SETTINGS (Requirement 19.1)
  // ═══════════════════════════════════════════════════════════════

  /// Loads current settings from tb_setting table.
  /// Native app uses keys: ip (combined address:port), no_hp, and toggle values "Aktif"/"Mati".
  Future<void> loadSettings() async {
    isLoading.value = true;
    try {
      // Native stores IP:port as combined string in "ip" key
      final ipValue = await _dbHelper.getSetting('ip');
      if (ipValue.contains(':')) {
        final parts = ipValue.split(':');
        serverAddress.value = parts[0];
        serverPort.value = parts.length > 1 ? parts[1] : '';
      } else {
        serverAddress.value = ipValue;
        serverPort.value = '';
      }
      deviceId.value = await _dbHelper.getSetting('no_hp');

      // Load toggle switches — native uses "Aktif"/"Mati" values
      swTanggalTest.value = (await _dbHelper.getSetting('test_mode')) == 'Aktif';
      swCetakSo.value = (await _dbHelper.getSetting('print_so')) == 'Aktif';
      swLokasiListener.value = (await _dbHelper.getSetting('lokasi_log')) == 'Aktif';
      swCetakNota.value = (await _dbHelper.getSetting('print_nota')) == 'Aktif';
      swTampilTagihan.value = (await _dbHelper.getSetting('tampil_tagihan')) == 'Aktif';
      swCetakSetoran.value = (await _dbHelper.getSetting('print_setor')) == 'Aktif';
      swTampilNota.value = (await _dbHelper.getSetting('tampil_nota')) == 'Aktif';
      swCetakNotaHarusBayar.value = (await _dbHelper.getSetting('print_tagihan')) == 'Aktif';
      swTampilSo.value = (await _dbHelper.getSetting('tampil_so')) == 'Aktif';
      swCetakPkb.value = (await _dbHelper.getSetting('print_pkb')) == 'Aktif';
      swApiDev.value = (await _dbHelper.getSetting('api_dev')) == 'Aktif';
      swTesBarangTurun.value = (await _dbHelper.getSetting('test_barangturun')) == 'Aktif';
      swLockBarang.value = (await _dbHelper.getSetting('test_lockbarang')) == 'Aktif';
      swHistoriPoin.value = (await _dbHelper.getSetting('historipoin')) == 'Aktif';
      swTampilMintaMuat.value = (await _dbHelper.getSetting('tampil_mintamuat')) == 'Aktif';
      swCetakTagihan.value = (await _dbHelper.getSetting('print_tagih_selisih')) == 'Aktif';
      swMainServer.value = (await _dbHelper.getSetting('tampil_setting')) == 'Aktif';
      swCetakKompetitor.value = (await _dbHelper.getSetting('print_kompetitor')) == 'Aktif';
      swSampelMkt.value = (await _dbHelper.getSetting('sampel_mkt')) == 'Aktif';
      swCetakDenominasi.value = (await _dbHelper.getSetting('print_denominasi')) == 'Aktif';
      swPkbNt.value = (await _dbHelper.getSetting('pkb_nt')) == 'Aktif';

      // Load other settings
      noHp.value = await _dbHelper.getSetting('no_hp');
      tanggalBiaya.value = await _dbHelper.getSetting('tanggal_akses');
      kelilingan.value = await _dbHelper.getSetting('kode_kelilingan');
      cabang.value = await _dbHelper.getSetting('cabang');
      dbIp.value = await _dbHelper.getSetting('ip');
      dbName.value = await _dbHelper.getSetting('db');
      dbUser.value = await _dbHelper.getSetting('DBUserName');
      dbPass.value = await _dbHelper.getSetting('DBPassword');
    } catch (e) {
      Get.log('Error loading settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggle a switch setting and persist to database.
  /// Native app uses "Aktif"/"Mati" values.
  Future<void> toggleSwitch(String key, RxBool observable) async {
    observable.value = !observable.value;
    try {
      await _dbHelper.setSetting(key, observable.value ? 'Aktif' : 'Mati');
    } catch (e) {
      Get.log('Error saving switch $key: $e');
      observable.value = !observable.value; // revert on failure
    }
  }

  /// Save the phone number.
  Future<void> saveNoHp() async {
    try {
      await _dbHelper.setSetting('no_hp', noHp.value);
      Get.snackbar('Berhasil', 'No HP berhasil disimpan',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.log('Error saving no HP: $e');
      Get.snackbar('Gagal', 'Gagal menyimpan No HP',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Save the biaya date and unlock.
  Future<void> bukaKunciBiaya() async {
    try {
      await _dbHelper.setSetting('tanggal_biaya', tanggalBiaya.value);
      Get.snackbar('Berhasil', 'Kunci biaya berhasil dibuka',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.log('Error saving tanggal biaya: $e');
      Get.snackbar('Gagal', 'Gagal membuka kunci biaya',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Save the kelilingan settings.
  Future<void> saveKelilingan() async {
    try {
      await _dbHelper.setSetting('kode_kelilingan', kelilingan.value);
      await _dbHelper.setSetting('cabang', cabang.value);
    } catch (e) {
      Get.log('Error saving kelilingan: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION (Requirements 19.3, 19.4)
  // ═══════════════════════════════════════════════════════════════

  /// Validates a server address string.
  ///
  /// Accepts either:
  /// - Valid IPv4: four dot-separated octets each 0–255
  /// - Valid hostname: alphanumeric segments separated by dots,
  ///   each segment 1–63 characters, total length at most 253 characters
  bool validateAddress(String address) {
    if (address.isEmpty) return false;

    // Check IPv4 first
    if (_isValidIPv4(address)) return true;

    // Check hostname
    if (_isValidHostname(address)) return true;

    return false;
  }

  bool _isValidIPv4(String address) {
    final parts = address.split('.');
    if (parts.length != 4) return false;

    for (final part in parts) {
      if (part.isEmpty) return false;
      final value = int.tryParse(part);
      if (value == null || value < 0 || value > 255) return false;
      // Reject leading zeros (e.g., "01" is invalid)
      if (part.length > 1 && part.startsWith('0')) return false;
    }
    return true;
  }

  bool _isValidHostname(String hostname) {
    if (hostname.length > 253) return false;

    final segments = hostname.split('.');
    if (segments.isEmpty) return false;

    final segmentRegex = RegExp(r'^[a-zA-Z0-9]([a-zA-Z0-9\-]*[a-zA-Z0-9])?$');

    for (final segment in segments) {
      if (segment.isEmpty || segment.length > 63) return false;
      if (!segmentRegex.hasMatch(segment)) return false;
    }
    return true;
  }

  /// Validates a port string.
  /// Must be a numeric integer in the range 1–65535.
  bool validatePort(String port) {
    if (port.isEmpty) return false;
    final value = int.tryParse(port);
    if (value == null) return false;
    return value >= 1 && value <= 65535;
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE SETTINGS (Requirements 19.2, 19.5, 19.6)
  // ═══════════════════════════════════════════════════════════════

  /// Saves the current settings to tb_setting and updates ApiProvider base URL.
  ///
  /// Returns true on success, false on failure.
  Future<bool> saveSettings() async {
    // Clear previous errors
    errorMessage.value = '';
    addressError.value = '';
    portError.value = '';

    // Validate address
    if (!validateAddress(serverAddress.value)) {
      addressError.value =
          'Format alamat tidak valid. Gunakan IPv4 (contoh: 192.168.1.1) atau hostname (contoh: server.domain.com)';
      return false;
    }

    // Validate port
    if (!validatePort(serverPort.value)) {
      portError.value = 'Port harus berupa angka antara 1–65535';
      return false;
    }

    isSaving.value = true;

    try {
      // Persist to tb_setting — native uses combined "ip" key as address:port
      final combinedIp = '${serverAddress.value}:${serverPort.value}';
      await _dbHelper.setSetting('ip', combinedIp);
      await _dbHelper.setSetting('no_hp', deviceId.value);

      // Also persist to SharedPreferences so splash can detect configured server
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('server_address', serverAddress.value);
      await prefs.setString('server_port', serverPort.value);

      // Update ApiProvider base URL in real-time (Requirement 19.5)
      final apiProvider = Get.find<ApiProvider>();
      apiProvider.setBaseUrl(serverAddress.value, serverPort.value);

      return true;
    } catch (e) {
      // Handle save failure (Requirement 19.6)
      Get.log('Error saving settings: $e');
      errorMessage.value = 'Gagal menyimpan pengaturan. Silakan coba lagi.';

      // Reload previous values
      await loadSettings();
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  /// Saves server connection settings and navigates to the login screen.
  /// Used when settings is accessed from splash (first-time setup flow).
  /// Requirement 14.2: When server configuration is saved, navigate to login.
  Future<void> saveAndNavigateToLogin() async {
    final success = await saveSettings();
    if (success) {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
