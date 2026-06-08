import 'package:get/get.dart';

import '../../data/local/database_helper.dart';
import '../../data/providers/api_provider.dart';

/// Controller for the Settings module.
///
/// Loads and persists application configuration (server address, port, device ID)
/// from/to tb_setting via DatabaseHelper. Validates input and updates ApiProvider
/// base URL in real-time on successful save.
///
/// Requirements: 19.1, 19.2, 19.3, 19.4, 19.5, 19.6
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

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD SETTINGS (Requirement 19.1)
  // ═══════════════════════════════════════════════════════════════

  /// Loads current settings from tb_setting table.
  /// Fields: ip_address, port, no_hp
  Future<void> loadSettings() async {
    isLoading.value = true;
    try {
      serverAddress.value = await _dbHelper.getSetting('ip_address');
      serverPort.value = await _dbHelper.getSetting('port');
      deviceId.value = await _dbHelper.getSetting('no_hp');
    } catch (e) {
      Get.log('Error loading settings: $e');
    } finally {
      isLoading.value = false;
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
      // Persist to tb_setting (Requirement 19.2)
      await _dbHelper.setSetting('ip_address', serverAddress.value);
      await _dbHelper.setSetting('port', serverPort.value);
      await _dbHelper.setSetting('no_hp', deviceId.value);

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
}
