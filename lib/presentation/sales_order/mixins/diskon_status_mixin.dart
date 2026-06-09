import 'package:get/get.dart';

import '../../../data/providers/api_provider.dart';

/// Mixin providing discount status check logic for SalesOrderEntryController.
///
/// Calls the checkDiskonStatus API endpoint on controller init (with current
/// date), enforces a 10-minute throttle between consecutive API calls for the
/// same date, caches the result locally with same-day expiry, and exposes
/// [isDiskonAkumulasiActive] to drive UI visibility.
///
/// Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7
mixin DiskonStatusMixin on GetxController {
  // ── Observable state ─────────────────────────────────────────────────────

  /// Whether accumulated discount feature is currently active (Req 8.5, 8.6).
  final isDiskonAkumulasiActive = false.obs;

  // ── Private state ────────────────────────────────────────────────────────

  /// Timestamp of the last successful API call for discount status.
  DateTime? _lastDiskonStatusCheck;

  /// Cached API response with same-day expiry (Req 8.3).
  Map<String, dynamic>? _cachedDiskonStatus;

  /// The date string for which the cache was stored.
  String? _cachedDiskonStatusDate;

  /// Throttle duration: 10 minutes between consecutive API calls (Req 8.2).
  static const Duration _throttleDuration = Duration(minutes: 10);

  // ── Initialization ───────────────────────────────────────────────────────

  /// Must be called from the controller's [onInit] to check discount status.
  /// Requires [selectedDate] to be a string in 'yyyy-MM-dd' format accessible
  /// from the host controller.
  Future<void> initDiskonStatus(String currentDate) async {
    await checkDiskonStatus(currentDate);
  }

  // ── Public API ───────────────────────────────────────────────────────────

  /// Checks whether accumulated discount is active for the given [date].
  ///
  /// Implements a 10-minute throttle (Req 8.2): if a valid cached result
  /// exists for the same date and the throttle period has not elapsed, the
  /// cached result is returned without making a new API call (Req 8.4).
  ///
  /// On API failure with no cache, defaults to false (Req 8.7).
  Future<void> checkDiskonStatus(String date) async {
    // Check if we can use cached result (Req 8.4)
    if (_isDiskonStatusCacheValid(date)) {
      _applyDiskonStatusFromCache();
      return;
    }

    // Make API call
    try {
      final apiProvider = Get.find<ApiProvider>();
      final res = await apiProvider.getDiskonStatus(date);

      if (res != null) {
        // Cache the result (Req 8.3)
        _cachedDiskonStatus = res;
        _cachedDiskonStatusDate = date;
        _lastDiskonStatusCheck = DateTime.now();

        // Parse response and set flag (Req 8.5, 8.6)
        _applyDiskonStatusFromResponse(res);
      } else {
        // API returned null — treat as failure
        _handleDiskonStatusFailure();
      }
    } catch (e) {
      Get.log('DiskonStatusMixin: Error checkDiskonStatus: $e');
      _handleDiskonStatusFailure();
    }
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  /// Checks whether the cached discount status is still valid.
  ///
  /// Valid when:
  /// 1. A cache entry exists
  /// 2. The cached date matches the requested date (same-day expiry)
  /// 3. The throttle period (10 minutes) has not elapsed since last check
  bool _isDiskonStatusCacheValid(String date) {
    if (_cachedDiskonStatus == null ||
        _lastDiskonStatusCheck == null ||
        _cachedDiskonStatusDate == null) {
      return false;
    }

    // Same-day check (Req 8.3): cache is only valid for the same date
    if (_cachedDiskonStatusDate != date) {
      return false;
    }

    // Throttle check (Req 8.2): must be within 10-minute window
    final elapsed = DateTime.now().difference(_lastDiskonStatusCheck!);
    if (elapsed >= _throttleDuration) {
      return false;
    }

    return true;
  }

  /// Applies the cached status to the observable flag.
  void _applyDiskonStatusFromCache() {
    if (_cachedDiskonStatus != null) {
      _applyDiskonStatusFromResponse(_cachedDiskonStatus!);
    }
  }

  /// Parses the API response and sets [isDiskonAkumulasiActive].
  ///
  /// Expected response structure: `{ "data": { "is_doublepoin_active": bool } }`
  void _applyDiskonStatusFromResponse(Map<String, dynamic> response) {
    try {
      final data = response['data'];
      if (data != null && data is Map<String, dynamic>) {
        final active = data['is_doublepoin_active'] ?? false;
        isDiskonAkumulasiActive.value = active == true;
      } else {
        // Response structure unexpected — default to false
        isDiskonAkumulasiActive.value = false;
      }
    } catch (e) {
      Get.log('DiskonStatusMixin: Error parsing diskon status response: $e');
      isDiskonAkumulasiActive.value = false;
    }
  }

  /// Handles API failure: defaults to false when no cache exists (Req 8.7).
  void _handleDiskonStatusFailure() {
    if (_cachedDiskonStatus != null && _cachedDiskonStatusDate != null) {
      // Use stale cache as fallback
      _applyDiskonStatusFromCache();
    } else {
      // No cache available — default to false (Req 8.7)
      isDiskonAkumulasiActive.value = false;
    }
  }

  /// Invalidates the cached discount status. Useful when the date changes.
  void invalidateDiskonStatusCache() {
    _cachedDiskonStatus = null;
    _cachedDiskonStatusDate = null;
    _lastDiskonStatusCheck = null;
  }
}
