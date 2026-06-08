import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Connectivity states reported by the [NetworkMonitor].
enum ConnectivityState {
  connectedWifi,
  connectedMobile,
  disconnected,
}

/// Infrastructure service that monitors device network connectivity.
///
/// Implements debounce logic: if connectivity changes more than 3 times within
/// 10 seconds, notifications are held until the state settles for 5 seconds.
///
/// Supports background-to-foreground queuing: if connectivity is restored while
/// the app is in the background, the restored event is queued and delivered
/// when the app resumes.
///
/// Requirements: 23.1, 23.2, 23.3, 23.4, 23.5, 23.6, 27.1, 27.2, 27.3, 27.4
class NetworkMonitor extends GetxService {
  // ── Observable state ───────────────────────────────────────────────────────
  final connectivityState = ConnectivityState.disconnected.obs;
  final connectivityType = ''.obs;

  // ── Background-to-foreground queuing ───────────────────────────────────────
  bool _pendingRestoredEvent = false;
  bool _isInBackground = false;

  // ── Debounce logic ─────────────────────────────────────────────────────────
  Timer? _debounceTimer;
  final List<DateTime> _changeTimestamps = [];
  bool _isDebouncing = false;
  ConnectivityState? _pendingDebouncedState;
  String _pendingDebouncedType = '';

  // ── Listener registry ──────────────────────────────────────────────────────
  final List<Function(ConnectivityState)> _listeners = [];

  // ── Platform subscription ──────────────────────────────────────────────────
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  // ── Constants ──────────────────────────────────────────────────────────────
  static const int _maxChangesBeforeDebounce = 3;
  static const Duration _changeWindow = Duration(seconds: 10);
  static const Duration _debounceSettleDuration = Duration(seconds: 5);

  /// Initializes the service: subscribes to connectivity changes and
  /// determines the initial state.
  Future<NetworkMonitor> init() async {
    // Detect initial connectivity state
    final initialResults = await Connectivity().checkConnectivity();
    final initialState = _mapResults(initialResults);
    _applyState(initialState.$1, initialState.$2);

    // Subscribe to ongoing changes
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen(_onConnectivityChanged);

    return this;
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Whether the device currently has connectivity (WiFi or mobile).
  bool get isConnected => connectivityState.value != ConnectivityState.disconnected;

  /// Register a listener to be notified of connectivity state changes.
  void registerListener(Function(ConnectivityState) listener) {
    if (!_listeners.contains(listener)) {
      _listeners.add(listener);
    }
  }

  /// Unregister a previously registered listener.
  void unregisterListener(Function(ConnectivityState) listener) {
    _listeners.remove(listener);
  }

  /// Called when the app transitions to the background.
  void onAppPaused() {
    _isInBackground = true;
  }

  /// Called when the app transitions from background to foreground.
  /// Delivers any queued connectivity-restored event.
  void onAppResumed() {
    _isInBackground = false;

    // Re-register connectivity listeners in case OS terminated monitoring (Req 27.4)
    _connectivitySubscription?.cancel();
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen(_onConnectivityChanged);

    // Check current state immediately on resume
    Connectivity().checkConnectivity().then((results) {
      final mapped = _mapResults(results);
      _applyState(mapped.$1, mapped.$2);
    });

    // Deliver queued connectivity-restored event (Req 27.3)
    if (_pendingRestoredEvent && isConnected) {
      _pendingRestoredEvent = false;
      _notifyListeners(connectivityState.value);
    }
  }

  // ── Private implementation ─────────────────────────────────────────────────

  /// Handles raw connectivity change events from the platform.
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final mapped = _mapResults(results);
    final newState = mapped.$1;
    final newType = mapped.$2;

    // Track change timestamps for debounce detection
    final now = DateTime.now();
    _changeTimestamps.add(now);

    // Prune old timestamps outside the 10-second window
    _changeTimestamps.removeWhere(
      (ts) => now.difference(ts) > _changeWindow,
    );

    // Check if we need to debounce (> 3 changes in 10 seconds) - Req 23.6
    if (_changeTimestamps.length > _maxChangesBeforeDebounce) {
      _isDebouncing = true;
      _pendingDebouncedState = newState;
      _pendingDebouncedType = newType;

      // Reset the settle timer — wait 5 seconds of quiet
      _debounceTimer?.cancel();
      _debounceTimer = Timer(_debounceSettleDuration, () {
        _isDebouncing = false;
        _changeTimestamps.clear();
        if (_pendingDebouncedState != null) {
          _deliverStateChange(_pendingDebouncedState!, _pendingDebouncedType);
          _pendingDebouncedState = null;
          _pendingDebouncedType = '';
        }
      });
      return;
    }

    // If currently debouncing, just update the pending state
    if (_isDebouncing) {
      _pendingDebouncedState = newState;
      _pendingDebouncedType = newType;
      _debounceTimer?.cancel();
      _debounceTimer = Timer(_debounceSettleDuration, () {
        _isDebouncing = false;
        _changeTimestamps.clear();
        if (_pendingDebouncedState != null) {
          _deliverStateChange(_pendingDebouncedState!, _pendingDebouncedType);
          _pendingDebouncedState = null;
          _pendingDebouncedType = '';
        }
      });
      return;
    }

    // Normal (non-debounced) path: deliver immediately
    _deliverStateChange(newState, newType);
  }

  /// Applies the state change and notifies listeners appropriately.
  void _deliverStateChange(ConnectivityState newState, String newType) {
    final previousState = connectivityState.value;
    _applyState(newState, newType);

    // Background-to-foreground queuing (Req 27.2)
    if (_isInBackground) {
      if (previousState == ConnectivityState.disconnected &&
          newState != ConnectivityState.disconnected) {
        _pendingRestoredEvent = true;
      }
      return;
    }

    // Notify listeners (Req 23.2, 23.3, 23.4)
    _notifyListeners(newState);
  }

  /// Updates the observable state values.
  void _applyState(ConnectivityState state, String type) {
    connectivityState.value = state;
    connectivityType.value = type;
  }

  /// Notifies all registered listeners of the current connectivity state.
  void _notifyListeners(ConnectivityState state) {
    for (final listener in List<Function(ConnectivityState)>.from(_listeners)) {
      listener(state);
    }
  }

  /// Maps platform connectivity results to our [ConnectivityState] and type string.
  (ConnectivityState, String) _mapResults(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi)) {
      return (ConnectivityState.connectedWifi, 'wifi');
    }
    if (results.contains(ConnectivityResult.mobile)) {
      return (ConnectivityState.connectedMobile, 'mobile');
    }
    if (results.contains(ConnectivityResult.ethernet)) {
      return (ConnectivityState.connectedWifi, 'ethernet');
    }
    return (ConnectivityState.disconnected, '');
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    _debounceTimer?.cancel();
    _listeners.clear();
    super.onClose();
  }
}
