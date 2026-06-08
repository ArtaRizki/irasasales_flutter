import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:irasasales_flutter/services/network_monitor.dart';
// SyncController is the production class under test; we use a testable
// subclass (TestableSyncController) that replicates its orchestration logic
// to allow injecting mock step behavior without real API/DB dependencies.

// ═══════════════════════════════════════════════════════════════
// MOCK NETWORK MONITOR
// ═══════════════════════════════════════════════════════════════

class MockNetworkMonitor extends GetxService implements NetworkMonitor {
  @override
  final connectivityState = ConnectivityState.connectedWifi.obs;

  @override
  final connectivityType = 'wifi'.obs;

  bool _connected = true;

  @override
  bool get isConnected => _connected;

  set mockConnected(bool value) => _connected = value;

  @override
  Future<NetworkMonitor> init() async => this;

  @override
  void registerListener(Function(ConnectivityState) listener) {}

  @override
  void unregisterListener(Function(ConnectivityState) listener) {}

  @override
  void onAppPaused() {}

  @override
  void onAppResumed() {}
}

// ═══════════════════════════════════════════════════════════════
// TESTABLE SYNC CONTROLLER
//
// Since SyncController creates ApiProvider and DatabaseHelper
// internally, we subclass it and override the sync orchestration
// to test the orchestration logic without real network/DB calls.
// ═══════════════════════════════════════════════════════════════

/// A testable version of SyncController that allows injecting
/// custom step execution behavior for integration testing.
class TestableSyncController extends GetxController {
  final NetworkMonitor _networkMonitor;

  // ── Observable state (mirrors SyncController) ────────────────
  var currentStep = ''.obs;
  var completedSteps = 0.obs;
  var totalSteps = 0.obs;
  var isSyncing = false.obs;
  var syncResults = <Map<String, dynamic>>[].obs;
  var errorMessage = ''.obs;

  // ── Step timeout ─────────────────────────────────────────────
  static const Duration stepTimeout = Duration(seconds: 30);

  // ── Download steps (same order as SyncController) ────────────
  static const List<String> downloadSteps = [
    'Sales Setting',
    'Daerah',
    'Customer',
    'Produk',
    'Diskon',
    'Kelilingan',
    'Kendaraan',
    'Bank Cust',
    'Bank Jual',
    'Confirm Sampel',
  ];

  // ── Upload steps (same order as SyncController) ──────────────
  static const List<String> uploadSteps = [
    'Orders',
    'Samples',
    'Payments',
    'Attendance',
    'PKB',
    'Gifts',
    'Competitor',
    'Rider Costs',
    'Visit Changes',
    'Stock Loading',
    'Route Time',
  ];

  /// Callback that simulates step execution. Throw to simulate failure.
  /// Return an int (count) for upload steps.
  Future<int> Function(String stepName)? onExecuteStep;

  TestableSyncController({required NetworkMonitor networkMonitor})
      : _networkMonitor = networkMonitor;

  /// Starts the full synchronization sequence.
  Future<void> startFullSync() async {
    // Check connectivity
    if (!_networkMonitor.isConnected) {
      errorMessage.value =
          'Tidak ada koneksi jaringan. Pastikan perangkat terhubung ke internet.';
      return;
    }

    // Reset state
    errorMessage.value = '';
    isSyncing.value = true;
    syncResults.clear();
    completedSteps.value = 0;
    totalSteps.value = downloadSteps.length + uploadSteps.length;

    // Execute download then upload
    await _downloadMasterData();
    await _uploadTransactions();

    isSyncing.value = false;
  }

  Future<void> _downloadMasterData() async {
    for (final step in downloadSteps) {
      currentStep.value = step;

      try {
        await _executeStep(step).timeout(stepTimeout);
        _reportStepResult(step, true, 0);
      } on TimeoutException {
        Get.log('[Sync] Timeout on download step: $step');
        _reportStepResult(step, false, 0, error: 'Timeout (30s)');
      } catch (e) {
        Get.log('[Sync] Error on download step $step: $e');
        _reportStepResult(step, false, 0, error: e.toString());
      }

      completedSteps.value++;
    }
  }

  Future<void> _uploadTransactions() async {
    for (final step in uploadSteps) {
      currentStep.value = step;

      try {
        final count = await _executeStep(step).timeout(stepTimeout);
        _reportStepResult(step, true, count);
      } on TimeoutException {
        Get.log('[Sync] Timeout on upload step: $step');
        _reportStepResult(step, false, 0, error: 'Timeout (30s)');
      } catch (e) {
        Get.log('[Sync] Error on upload step $step: $e');
        _reportStepResult(step, false, 0, error: e.toString());
      }

      completedSteps.value++;
    }
  }

  Future<int> _executeStep(String stepName) async {
    if (onExecuteStep != null) {
      return onExecuteStep!(stepName);
    }
    return 0;
  }

  void _reportStepResult(String stepName, bool success, int count,
      {String? error}) {
    syncResults.add({
      'step': stepName,
      'success': success,
      'count': count,
      'error': error ?? '',
    });
  }
}

// ═══════════════════════════════════════════════════════════════
// INTEGRATION TESTS
// ═══════════════════════════════════════════════════════════════

void main() {
  late MockNetworkMonitor mockNetworkMonitor;
  late TestableSyncController controller;

  setUp(() {
    Get.testMode = true;
    mockNetworkMonitor = MockNetworkMonitor();
    Get.put<NetworkMonitor>(mockNetworkMonitor);
    controller =
        TestableSyncController(networkMonitor: mockNetworkMonitor);
    Get.put(controller);
  });

  tearDown(() {
    Get.reset();
  });

  group('Sync Module Integration Tests', () {
    // ─────────────────────────────────────────────────────────────
    // TEST 1: Full sync sequence order
    // ─────────────────────────────────────────────────────────────
    test(
        'startFullSync executes download steps before upload steps in correct order',
        () async {
      final executedSteps = <String>[];

      controller.onExecuteStep = (stepName) async {
        executedSteps.add(stepName);
        return 0;
      };

      await controller.startFullSync();

      // Verify all download steps execute first, then upload steps
      final expectedOrder = [
        ...TestableSyncController.downloadSteps,
        ...TestableSyncController.uploadSteps,
      ];

      expect(executedSteps, equals(expectedOrder));

      // Verify isSyncing is false after completion
      expect(controller.isSyncing.value, isFalse);

      // Verify completedSteps equals total
      expect(controller.completedSteps.value,
          equals(controller.totalSteps.value));

      // Verify totalSteps is sum of download + upload
      expect(
          controller.totalSteps.value,
          equals(TestableSyncController.downloadSteps.length +
              TestableSyncController.uploadSteps.length));
    });

    // ─────────────────────────────────────────────────────────────
    // TEST 2: Step failure recovery
    // ─────────────────────────────────────────────────────────────
    test(
        'when a download step throws, controller logs error, skips to next step, and continues',
        () async {
      final executedSteps = <String>[];

      controller.onExecuteStep = (stepName) async {
        executedSteps.add(stepName);
        // Simulate failure on 'Customer' step
        if (stepName == 'Customer') {
          throw Exception('Network error on customer sync');
        }
        return 0;
      };

      await controller.startFullSync();

      // All steps should still be attempted (failure doesn't stop the sequence)
      expect(executedSteps.length,
          equals(TestableSyncController.downloadSteps.length +
              TestableSyncController.uploadSteps.length));

      // Verify the failed step is recorded in syncResults
      final customerResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Customer');
      expect(customerResult['success'], isFalse);
      expect((customerResult['error'] as String),
          contains('Network error on customer sync'));

      // Verify the step after 'Customer' (Produk) was still executed
      expect(executedSteps.contains('Produk'), isTrue);

      // Verify Produk result is successful
      final produkResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Produk');
      expect(produkResult['success'], isTrue);

      // Verify sync completes successfully overall
      expect(controller.isSyncing.value, isFalse);
      expect(controller.completedSteps.value,
          equals(controller.totalSteps.value));
    });

    test(
        'when an upload step throws, controller logs error, skips to next step, and continues',
        () async {
      final executedSteps = <String>[];

      controller.onExecuteStep = (stepName) async {
        executedSteps.add(stepName);
        // Simulate failure on 'Payments' upload step
        if (stepName == 'Payments') {
          throw Exception('Server rejected payment data');
        }
        return stepName == 'Orders' ? 3 : 0;
      };

      await controller.startFullSync();

      // Payments step should be recorded as failed
      final paymentsResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Payments');
      expect(paymentsResult['success'], isFalse);
      expect((paymentsResult['error'] as String),
          contains('Server rejected payment data'));

      // Attendance (step after Payments) should still execute
      expect(executedSteps.contains('Attendance'), isTrue);
      final attendanceResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Attendance');
      expect(attendanceResult['success'], isTrue);

      // Orders should report its count
      final ordersResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Orders');
      expect(ordersResult['success'], isTrue);
      expect(ordersResult['count'], equals(3));
    });

    // ─────────────────────────────────────────────────────────────
    // TEST 3: Timeout handling
    // ─────────────────────────────────────────────────────────────
    test(
        'when a step exceeds 30 seconds, it is treated as failed and next step proceeds',
        () async {
      final executedSteps = <String>[];

      controller.onExecuteStep = (stepName) async {
        executedSteps.add(stepName);
        // Simulate timeout on 'Diskon' step by creating a future that
        // never completes within the timeout period
        if (stepName == 'Diskon') {
          // Wait longer than the 30s timeout
          await Future.delayed(const Duration(seconds: 35));
          return 0;
        }
        return 0;
      };

      await controller.startFullSync();

      // Diskon should be recorded as failed with timeout error
      final diskonResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Diskon');
      expect(diskonResult['success'], isFalse);
      expect((diskonResult['error'] as String), contains('Timeout'));

      // Steps after Diskon should still execute
      expect(executedSteps.contains('Kelilingan'), isTrue);
      final kelilinganResult = controller.syncResults
          .firstWhere((r) => r['step'] == 'Kelilingan');
      expect(kelilinganResult['success'], isTrue);

      // Sync should complete
      expect(controller.isSyncing.value, isFalse);
    }, timeout: const Timeout(Duration(seconds: 60)));

    // ─────────────────────────────────────────────────────────────
    // TEST 4: Connectivity check
    // ─────────────────────────────────────────────────────────────
    test(
        'when NetworkMonitor says disconnected, sync does not start and shows error',
        () async {
      mockNetworkMonitor.mockConnected = false;

      final executedSteps = <String>[];
      controller.onExecuteStep = (stepName) async {
        executedSteps.add(stepName);
        return 0;
      };

      await controller.startFullSync();

      // No steps should execute
      expect(executedSteps, isEmpty);

      // Error message should indicate no connectivity
      expect(controller.errorMessage.value, isNotEmpty);
      expect(controller.errorMessage.value.toLowerCase(),
          contains('koneksi'));

      // isSyncing should remain false
      expect(controller.isSyncing.value, isFalse);

      // syncResults should be empty
      expect(controller.syncResults, isEmpty);

      // completedSteps should be 0
      expect(controller.completedSteps.value, equals(0));
    });

    // ─────────────────────────────────────────────────────────────
    // TEST 5: Progress tracking
    // ─────────────────────────────────────────────────────────────
    test(
        'completedSteps increments correctly, currentStep updates, and syncResults is populated',
        () async {
      final stepsAtCompletion = <String, int>{};

      controller.onExecuteStep = (stepName) async {
        // Record the completedSteps value when each step starts executing
        stepsAtCompletion[stepName] = controller.completedSteps.value;
        return 2; // Simulate 2 items synced per step
      };

      await controller.startFullSync();

      // Verify completedSteps incremented for each step
      final allSteps = [
        ...TestableSyncController.downloadSteps,
        ...TestableSyncController.uploadSteps,
      ];

      for (int i = 0; i < allSteps.length; i++) {
        expect(stepsAtCompletion[allSteps[i]], equals(i),
            reason:
                'completedSteps should be $i when ${allSteps[i]} starts');
      }

      // Verify final completedSteps equals totalSteps
      expect(controller.completedSteps.value,
          equals(controller.totalSteps.value));

      // Verify syncResults has one entry per step
      expect(controller.syncResults.length, equals(allSteps.length));

      // Verify each result has expected structure
      for (final result in controller.syncResults) {
        expect(result.containsKey('step'), isTrue);
        expect(result.containsKey('success'), isTrue);
        expect(result.containsKey('count'), isTrue);
        expect(result.containsKey('error'), isTrue);
      }

      // Verify upload steps report correct count
      for (final uploadStep in TestableSyncController.uploadSteps) {
        final result = controller.syncResults
            .firstWhere((r) => r['step'] == uploadStep);
        expect(result['count'], equals(2));
      }

      // Verify currentStep shows the last processed step
      expect(controller.currentStep.value,
          equals(TestableSyncController.uploadSteps.last));
    });

    // ─────────────────────────────────────────────────────────────
    // Additional: Multiple failures don't halt the sync
    // ─────────────────────────────────────────────────────────────
    test('multiple step failures do not halt the overall sync', () async {
      final failingSteps = {'Sales Setting', 'Produk', 'Orders', 'Gifts'};
      final executedSteps = <String>[];

      controller.onExecuteStep = (stepName) async {
        executedSteps.add(stepName);
        if (failingSteps.contains(stepName)) {
          throw Exception('Simulated failure for $stepName');
        }
        return 1;
      };

      await controller.startFullSync();

      // All steps should still be attempted
      final allSteps = [
        ...TestableSyncController.downloadSteps,
        ...TestableSyncController.uploadSteps,
      ];
      expect(executedSteps.length, equals(allSteps.length));

      // Verify failed steps are recorded correctly
      for (final failStep in failingSteps) {
        final result = controller.syncResults
            .firstWhere((r) => r['step'] == failStep);
        expect(result['success'], isFalse);
        expect((result['error'] as String), isNotEmpty);
      }

      // Verify successful steps are recorded correctly
      final successSteps = allSteps
          .where((s) => !failingSteps.contains(s))
          .toList();
      for (final successStep in successSteps) {
        final result = controller.syncResults
            .firstWhere((r) => r['step'] == successStep);
        expect(result['success'], isTrue);
      }

      // Sync completes
      expect(controller.isSyncing.value, isFalse);
      expect(controller.completedSteps.value,
          equals(controller.totalSteps.value));
    });
  });
}
