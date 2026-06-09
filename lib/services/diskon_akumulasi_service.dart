import 'dart:async';

import 'package:get/get.dart';

import '../data/models/diskon_akumulasi_result.dart';
import '../data/providers/api_provider.dart';

/// Service responsible for fetching and applying accumulated discount breakdowns.
///
/// Implements cooldown enforcement (5-10s) matching native Java behavior:
/// - SalesOrderActivity uses 5000ms cooldown
/// - MainActivity uses 10000ms cooldown
/// The default cooldown is configurable via [cooldownDuration].
///
/// Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.7
class DiskonAkumulasiService extends GetxService {
  // ── Observable state ───────────────────────────────────────────────────────
  var isOnCooldown = false.obs;
  var cooldownRemaining = 0.obs;
  var lastResult = Rxn<DiskonAkumulasiResult>();

  // ── Cooldown configuration ─────────────────────────────────────────────────
  /// Cooldown duration in milliseconds. Default 5000ms (matching SalesOrderActivity).
  /// Can be set to 10000ms for contexts matching MainActivity behavior.
  int cooldownDuration = 5000;

  // ── Internal state ─────────────────────────────────────────────────────────
  int _lastCallTime = 0;
  Timer? _cooldownTimer;

  // ── Dependencies ───────────────────────────────────────────────────────────
  ApiProvider get _apiProvider => Get.find<ApiProvider>();

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Calls hitDiskonAkumulasi API with cooldown enforcement.
  ///
  /// Returns the parsed [DiskonAkumulasiResult] on success, or null if:
  /// - The service is currently on cooldown (call rejected)
  /// - The API call fails (error shown, previous result retained)
  ///
  /// On API failure: shows error via Get.snackbar, retains [lastResult].
  Future<DiskonAkumulasiResult?> fetchDiskonAkumulasi(String customerId) async {
    // Cooldown enforcement: reject calls within cooldown window (Req 4.4)
    if (_isCooldown()) {
      return null;
    }

    // Record call time and start cooldown
    _lastCallTime = DateTime.now().millisecondsSinceEpoch;
    _startCooldownTimer();

    try {
      final response = await _apiProvider.hitDiskonAkumulasi(customerId);

      if (response != null) {
        // Parse breakdown fields (Req 4.2)
        final data = response['data'] ?? response;
        final result = DiskonAkumulasiResult.fromMap(
          data is Map<String, dynamic> ? data : {},
        );
        lastResult.value = result;
        return result;
      } else {
        // API returned null - treat as failure (Req 4.7)
        _showError('Gagal mengambil data diskon akumulasi.');
        return null;
      }
    } catch (e) {
      // API failure: show error, retain previous total (Req 4.7)
      _showError('Error diskon akumulasi: $e');
      return null;
    }
  }

  /// Applies accumulated discount to transaction total (Req 4.3).
  ///
  /// Pure calculation: returns [currentTotal] - [nominalPakai].
  /// Callers must ensure 0 ≤ nominalPakai ≤ currentTotal.
  int applyDiscount(int currentTotal, int nominalPakai) {
    return currentTotal - nominalPakai;
  }

  // ── Private implementation ─────────────────────────────────────────────────

  /// Checks if the service is currently in cooldown state.
  /// Mirrors native: `(System.currentTimeMillis() - lastCallTime) < cooldownMs`
  bool _isCooldown() {
    if (_lastCallTime == 0) return false;
    final elapsed = DateTime.now().millisecondsSinceEpoch - _lastCallTime;
    return elapsed < cooldownDuration;
  }

  /// Starts the cooldown countdown timer, updating [cooldownRemaining] each second.
  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    isOnCooldown.value = true;
    cooldownRemaining.value = (cooldownDuration / 1000).ceil();

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - _lastCallTime;
      final remaining =
          ((cooldownDuration - elapsed) / 1000).ceil().clamp(0, cooldownDuration ~/ 1000);

      cooldownRemaining.value = remaining;

      if (remaining <= 0) {
        isOnCooldown.value = false;
        cooldownRemaining.value = 0;
        timer.cancel();
      }
    });
  }

  /// Shows an error message via GetX snackbar.
  void _showError(String message) {
    Get.snackbar(
      'Diskon Akumulasi',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    super.onClose();
  }
}
