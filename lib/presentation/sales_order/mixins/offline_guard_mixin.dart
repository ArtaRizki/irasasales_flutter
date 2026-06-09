import 'dart:async';

import 'package:get/get.dart';

import '../../../data/local/database_helper.dart';
import '../../../services/network_monitor.dart';

/// Mixin providing offline guard logic for SalesOrderEntryController.
///
/// Subscribes to [NetworkMonitor] connectivity state and respects the user's
/// explicit offline mode setting from tb_setting (key: "offline_mode", value "Aktif").
///
/// When offline (either detected or manual), sync-dependent operations are
/// disabled, only Tunai payment is allowed, and order cancellation requiring
/// server confirmation is blocked.
///
/// Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7
mixin OfflineGuardMixin on GetxController {
  // ── Observable state ─────────────────────────────────────────────────────
  final isOfflineMode = false.obs;

  // ── Private state ────────────────────────────────────────────────────────
  bool _manualOfflineMode = false;
  StreamSubscription<dynamic>? _connectivitySubscription;

  /// Payment methods that require server validation and are disabled offline.
  static const List<String> _onlineOnlyPaymentMethods = [
    'EDC',
    'Transfer',
    'QRIS',
  ];

  // ── Initialization ───────────────────────────────────────────────────────

  /// Must be called from the controller's [onInit] to activate offline guards.
  Future<void> initOfflineGuard() async {
    // 1. Read manual offline mode preference from tb_setting
    await _loadManualOfflineSetting();

    // 2. Subscribe to NetworkMonitor connectivity state (Req 11.1)
    final networkMonitor = Get.find<NetworkMonitor>();

    // Set initial state based on current connectivity + manual preference
    _updateOfflineState(networkMonitor.isConnected);

    // Register listener for future connectivity changes
    networkMonitor.registerListener(_onConnectivityChanged);

    // Also observe the reactive connectivityState for immediate updates
    _connectivitySubscription = networkMonitor.connectivityState.listen((_) {
      _updateOfflineState(networkMonitor.isConnected);
    });
  }

  /// Reads the user's explicit offline mode setting from the database.
  Future<void> _loadManualOfflineSetting() async {
    try {
      final dbHelper = DatabaseHelper.instance;
      final offlineSetting = await dbHelper.getSetting('offline_mode');
      _manualOfflineMode = offlineSetting == 'Aktif';
    } catch (e) {
      Get.log('OfflineGuardMixin: Error reading offline_mode setting: $e');
      _manualOfflineMode = false;
    }
  }

  // ── Connectivity change handler ──────────────────────────────────────────

  /// Called when [NetworkMonitor] reports a connectivity state change.
  /// Re-enables features on connectivity restoration (Req 11.6).
  void _onConnectivityChanged(ConnectivityState state) {
    final isConnected = state != ConnectivityState.disconnected;
    _updateOfflineState(isConnected);
  }

  /// Updates [isOfflineMode] based on network state AND manual preference.
  /// Manual offline mode (Req 11.7) is treated identically to detected
  /// disconnection — both result in offline guards being active.
  void _updateOfflineState(bool isNetworkConnected) {
    // Offline if network is disconnected OR manual offline mode is active
    isOfflineMode.value = !isNetworkConnected || _manualOfflineMode;
  }

  // ── Public API ───────────────────────────────────────────────────────────

  /// Returns `false` when offline, indicating sync-dependent operations
  /// (price lock sync, discount status check, promo poin sync) should not
  /// proceed (Req 11.3).
  bool get canPerformOnlineOperation => !isOfflineMode.value;

  /// Returns the list of payment methods that should be disabled when
  /// offline (Req 11.4). Returns empty list when online.
  ///
  /// When offline, EDC, Transfer, and QRIS are disabled — only Tunai
  /// is available.
  List<String> getDisabledPaymentMethods() {
    if (isOfflineMode.value) {
      return _onlineOnlyPaymentMethods;
    }
    return [];
  }

  /// Whether order cancellation requiring server confirmation is allowed.
  /// Returns `false` when offline (Req 11.5).
  bool get canCancelOrderOnline => !isOfflineMode.value;

  /// Refreshes the manual offline mode setting from the database.
  /// Call this when the user changes the offline mode toggle elsewhere.
  Future<void> refreshManualOfflineSetting() async {
    await _loadManualOfflineSetting();
    final networkMonitor = Get.find<NetworkMonitor>();
    _updateOfflineState(networkMonitor.isConnected);
  }

  /// Clean up listeners. Call from the controller's [onClose].
  void disposeOfflineGuard() {
    try {
      final networkMonitor = Get.find<NetworkMonitor>();
      networkMonitor.unregisterListener(_onConnectivityChanged);
    } catch (_) {
      // NetworkMonitor may already be disposed
    }
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }
}
