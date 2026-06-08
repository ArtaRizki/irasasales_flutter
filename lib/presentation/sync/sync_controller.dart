import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';
import '../../data/providers/api_provider.dart';
import '../../services/network_monitor.dart';

/// Controller for the Sync module.
///
/// Orchestrates full bidirectional data synchronization: downloads master data
/// from the server, then uploads pending transaction records. Displays
/// progress (current step + completed/total), handles per-step errors with
/// 30-second timeout, and shows a summary at the end.
///
/// Requirements: 18.1, 18.2, 18.3, 18.4, 18.5, 18.6, 18.7, 18.8, 18.9
class SyncController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ApiProvider _apiProvider = ApiProvider();
  final NetworkMonitor _networkMonitor = Get.find<NetworkMonitor>();

  // ── Observable state ─────────────────────────────────────────────
  var currentStep = ''.obs;
  var completedSteps = 0.obs;
  var totalSteps = 0.obs;
  var isSyncing = false.obs;
  var syncResults = <Map<String, dynamic>>[].obs;
  var errorMessage = ''.obs;

  /// The currently running individual sync step label (for button loading state).
  var runningSyncStep = ''.obs;

  /// Whether to show promo sync buttons in "Perubahan Versi" section.
  var showPromoSync = false.obs;

  // ── Session data ─────────────────────────────────────────────────
  String _salesName = '';
  String _salesKel = '';
  String _tanggal = '';
  String _noHp = '';
  String _nopol = '';

  /// Expose current date for the view.
  String get tanggal => _tanggal;

  /// Expose current vehicle plate number for the view.
  String get nopol => _nopol;

  // ── Step timeout ─────────────────────────────────────────────────
  static const Duration _stepTimeout = Duration(seconds: 30);

  // ── Download steps (fixed order per Requirement 18.6) ────────────
  static const List<String> _downloadSteps = [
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

  // ── Upload steps (fixed order per Requirement 18.6) ──────────────
  static const List<String> _uploadSteps = [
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

  @override
  void onInit() {
    super.onInit();
    _loadSessionData();
  }

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    _salesName = prefs.getString('sales_name') ?? '';
    _salesKel = prefs.getString('sales_kel') ?? '';
    _tanggal = prefs.getString('tanggal') ?? '';
    _noHp = prefs.getString('no_hp') ?? '';
    _nopol = prefs.getString('nopol') ?? '';

    // Check if promo sync should be shown
    showPromoSync.value = prefs.getBool('show_promo_sync') ?? false;

    // Configure ApiProvider base URL from stored settings
    final domain = prefs.getString('server_address') ?? '';
    final port = prefs.getString('server_port') ?? '';
    if (domain.isNotEmpty && port.isNotEmpty) {
      _apiProvider.setBaseUrl(domain, port);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // FULL SYNC ORCHESTRATION
  // ═══════════════════════════════════════════════════════════════

  /// Starts the full synchronization sequence.
  ///
  /// Requirement 18.8: Check connectivity before starting.
  /// Requirement 18.6: Download steps before upload steps.
  /// Requirement 18.7: Disable navigation during sync.
  Future<void> startFullSync() async {
    // Check connectivity (Req 18.8)
    if (!_networkMonitor.isConnected) {
      errorMessage.value = 'Tidak ada koneksi jaringan. Pastikan perangkat terhubung ke internet.';
      return;
    }

    // Reset state
    errorMessage.value = '';
    isSyncing.value = true;
    syncResults.clear();
    completedSteps.value = 0;
    totalSteps.value = _downloadSteps.length + _uploadSteps.length;

    // Execute download then upload (Req 18.6)
    await _downloadMasterData();
    await _uploadTransactions();

    isSyncing.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // DOWNLOAD MASTER DATA (Requirement 18.1)
  // ═══════════════════════════════════════════════════════════════

  Future<void> _downloadMasterData() async {
    for (final step in _downloadSteps) {
      currentStep.value = step;

      try {
        await _executeDownloadStep(step).timeout(_stepTimeout);
        _reportStepResult(step, true, 0);
      } on TimeoutException {
        // Req 18.9: Treat timeout as failed, proceed to next
        Get.log('[Sync] Timeout on download step: $step');
        _reportStepResult(step, false, 0, error: 'Timeout (30s)');
      } catch (e) {
        // Req 18.4: Log error, skip step, continue
        Get.log('[Sync] Error on download step $step: $e');
        _reportStepResult(step, false, 0, error: e.toString());
      }

      completedSteps.value++;
    }
  }

  Future<void> _executeDownloadStep(String step) async {
    final db = await _dbHelper.database;

    switch (step) {
      case 'Sales Setting':
        final result = await _apiProvider.syncSalesSetting(_noHp);
        if (result != null) {
          // Update SharedPreferences with sales setting data
          final prefs = await SharedPreferences.getInstance();
          if (result.namaSales.isNotEmpty) await prefs.setString('sales_name', result.namaSales);
          if (result.kel.isNotEmpty) await prefs.setString('sales_kel', result.kel);
          if (result.cabang.isNotEmpty) await prefs.setString('sales_cabang', result.cabang);
          // Refresh local session
          _salesName = prefs.getString('sales_name') ?? _salesName;
          _salesKel = prefs.getString('sales_kel') ?? _salesKel;
        }
        break;

      case 'Daerah':
        final data = await _apiProvider.syncDaerah();
        if (data.isNotEmpty) {
          await db.delete('tb_daerah');
          for (final item in data) {
            await db.insert('tb_daerah', item.toMap());
          }
        }
        break;

      case 'Customer':
        final data = await _apiProvider.syncCustomer(_salesKel);
        if (data.isNotEmpty) {
          await db.delete('tb_customer');
          for (final item in data) {
            await db.insert('tb_customer', item.toMap());
          }
        }
        break;

      case 'Produk':
        final data = await _apiProvider.syncProduk(_tanggal);
        if (data.isNotEmpty) {
          await db.delete('tb_produk');
          for (final item in data) {
            await db.insert('tb_produk', item.toMap());
          }
        }
        break;

      case 'Diskon':
        final data = await _apiProvider.syncDiskon(_tanggal);
        if (data.isNotEmpty) {
          await db.delete('tb_diskon');
          for (final item in data) {
            await db.insert('tb_diskon', item.toMap());
          }
        }
        break;

      case 'Kelilingan':
        final data = await _apiProvider.syncKelilingan();
        if (data.isNotEmpty) {
          await db.delete('tb_kelilingan');
          for (final item in data) {
            await db.insert('tb_kelilingan', item.toMap());
          }
        }
        break;

      case 'Kendaraan':
        final data = await _apiProvider.getNoKendaraan(_tanggal, _salesName);
        if (data.isNotEmpty) {
          await db.delete('tb_kendaraan');
          for (final item in data) {
            await db.insert('tb_kendaraan', {
              'nokend': item.nokend,
              'driver': item.driver,
              'cabang': item.cabang,
            });
          }
        }
        break;

      case 'Bank Cust':
        final data = await _apiProvider.syncBankCust();
        if (data.isNotEmpty) {
          await db.delete('tb_bank_cust');
          for (final item in data) {
            await db.insert('tb_bank_cust', {'nama_bank': item});
          }
        }
        break;

      case 'Bank Jual':
        final data = await _apiProvider.syncBankJual();
        if (data.isNotEmpty) {
          await db.delete('tb_bank_jual');
          for (final item in data) {
            await db.insert('tb_bank_jual', item);
          }
        }
        break;

      case 'Confirm Sampel':
        final data = await _apiProvider.getConfirmSampel(_tanggal, _salesName);
        if (data.isNotEmpty) {
          await db.delete('tb_confirm_sampel');
          for (final item in data) {
            await db.insert('tb_confirm_sampel', item);
          }
        }
        break;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // UPLOAD TRANSACTIONS (Requirement 18.2)
  // ═══════════════════════════════════════════════════════════════

  Future<void> _uploadTransactions() async {
    for (final step in _uploadSteps) {
      currentStep.value = step;

      try {
        final count = await _executeUploadStep(step).timeout(_stepTimeout);
        _reportStepResult(step, true, count);
      } on TimeoutException {
        // Req 18.9: Treat timeout as failed, proceed to next
        Get.log('[Sync] Timeout on upload step: $step');
        _reportStepResult(step, false, 0, error: 'Timeout (30s)');
      } catch (e) {
        // Req 18.4: Log error, skip step, continue
        Get.log('[Sync] Error on upload step $step: $e');
        _reportStepResult(step, false, 0, error: e.toString());
      }

      completedSteps.value++;
    }
  }

  Future<int> _executeUploadStep(String step) async {
    final db = await _dbHelper.database;
    int count = 0;

    switch (step) {
      case 'Orders':
        final rows = await db.query('tb_order', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncOrder(row);
          if (result != null) {
            await db.update('tb_order', {'statusSync': '1'},
                where: "nonota = ?", whereArgs: [row['nonota']]);
            count++;
          }
        }
        break;

      case 'Samples':
        final rows = await db.query('tb_sampel', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncSampel(row);
          if (result != null) {
            await db.update('tb_sampel', {'statusSync': '1'},
                where: "nonota = ?", whereArgs: [row['nonota']]);
            count++;
          }
        }
        break;

      case 'Payments':
        final rows = await db.query('tb_bayar_tagihan', where: "statSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncBayarTagihan(row);
          if (result != null) {
            await db.update('tb_bayar_tagihan', {'statSync': '1'},
                where: "nonota = ? AND tanggal = ?",
                whereArgs: [row['nonota'], row['tanggal']]);
            count++;
          }
        }
        break;

      case 'Attendance':
        final rows = await db.query('tb_absen', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncAbsen(row);
          if (result != null) {
            await db.update('tb_absen', {'statusSync': '1'},
                where: "tanggal = ? AND waktu = ?",
                whereArgs: [row['tanggal'], row['waktu']]);
            count++;
          }
        }
        break;

      case 'PKB':
        final rows = await db.query('tb_pkb', where: "statsync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncPkb(row);
          if (result != null) {
            await db.update('tb_pkb', {'statsync': '1'},
                where: "nopkb = ?", whereArgs: [row['nopkb']]);
            count++;
          }
        }
        break;

      case 'Gifts':
        final rows = await db.query('tb_hadiah', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncHadiah(row);
          if (result != null) {
            await db.update('tb_hadiah', {'statusSync': '1'},
                where: "tanggal = ? AND idcust = ? AND item = ?",
                whereArgs: [row['tanggal'], row['idcust'], row['item']]);
            count++;
          }
        }
        break;

      case 'Competitor':
        final rows = await db.query('tb_selisih', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncKompetitor(row);
          if (result != null) {
            await db.update('tb_selisih', {'statusSync': '1'},
                where: "tanggal = ? AND idcust = ? AND produk = ?",
                whereArgs: [row['tanggal'], row['idcust'], row['produk']]);
            count++;
          }
        }
        break;

      case 'Rider Costs':
        final rows = await db.query('tb_biaya_rider', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncBiayaRider(row);
          if (result != null) {
            await db.update('tb_biaya_rider', {'statusSync': '1'},
                where: "idbiaya = ?", whereArgs: [row['idbiaya']]);
            count++;
          }
        }
        break;

      case 'Visit Changes':
        final rows = await db.query('tb_ubahkunjung', where: "statsync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncUbahKunjung(row);
          if (result != null) {
            await db.update('tb_ubahkunjung', {'statsync': '1'},
                where: "tanggal = ? AND nopkh = ?",
                whereArgs: [row['tanggal'], row['nopkh']]);
            // Also update related detail records
            await db.update('tb_ubahkunjung_detail', {'statsync': '1'},
                where: "tanggal = ? AND nopkh = ?",
                whereArgs: [row['tanggal'], row['nopkh']]);
            count++;
          }
        }
        break;

      case 'Stock Loading':
        final rows = await db.query('tb_order', where: "statusSync = '0' AND nonota LIKE 'LPMB%'");
        for (final row in rows) {
          final result = await _apiProvider.syncMintaMuat(row);
          if (result != null) {
            await db.update('tb_order', {'statusSync': '1'},
                where: "nonota = ?", whereArgs: [row['nonota']]);
            count++;
          }
        }
        break;

      case 'Route Time':
        final rows = await db.query('tb_sales_rekap', where: "statusSync = '0'");
        for (final row in rows) {
          final result = await _apiProvider.syncSalesRekap(row);
          if (result != null) {
            await db.update('tb_sales_rekap', {'statusSync': '1'},
                where: "tanggal = ? AND sales = ?",
                whereArgs: [row['tanggal'], row['sales']]);
            count++;
          }
        }
        break;
    }

    return count;
  }

  // ═══════════════════════════════════════════════════════════════
  // STEP RESULT REPORTING (Requirement 18.5)
  // ═══════════════════════════════════════════════════════════════

  void _reportStepResult(String stepName, bool success, int count, {String? error}) {
    syncResults.add({
      'step': stepName,
      'success': success,
      'count': count,
      'error': error ?? '',
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // INDIVIDUAL SYNC ACTIONS (for native Transfer Data UI)
  // ═══════════════════════════════════════════════════════════════

  /// Runs a single sync step with loading state and snackbar feedback.
  Future<void> _runSingleStep(String label, Future<void> Function() action) async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    runningSyncStep.value = label;
    try {
      await action().timeout(_stepTimeout);
      Get.snackbar('Berhasil', '$label selesai',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade800,
          duration: const Duration(seconds: 2));
    } on TimeoutException {
      Get.snackbar('Timeout', '$label melebihi batas waktu (30s)',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade50,
          colorText: Colors.orange.shade800,
          duration: const Duration(seconds: 3));
    } catch (e) {
      Get.snackbar('Gagal', '$label: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade800,
          duration: const Duration(seconds: 3));
    } finally {
      isSyncing.value = false;
      runningSyncStep.value = '';
    }
  }

  /// Upload pending Sales Order data.
  void syncSalesOrder() => _runSingleStep('Sync Sales Order', () async {
        await _executeUploadStep('Orders');
      });

  /// Download customer target data.
  void syncCustomerTarget() => _runSingleStep('Sync Customer Target', () async {
        await _executeDownloadStep('Customer');
      });

  /// Download customer non-target (daerah) data.
  void syncCustomerNonTarget() =>
      _runSingleStep('Sync Customer Non Target', () async {
        await _executeDownloadStep('Daerah');
      });

  /// Download kendaraan data.
  void syncKendaraan() => _runSingleStep('Sync Kendaraan', () async {
        await _executeDownloadStep('Kendaraan');
      });

  /// Download produk data.
  void syncProduk() => _runSingleStep('Sync Produk', () async {
        await _executeDownloadStep('Produk');
      });

  /// Download bank data (cust + jual).
  void syncBank() => _runSingleStep('Sync Bank', () async {
        await _executeDownloadStep('Bank Cust');
        await _executeDownloadStep('Bank Jual');
      });

  /// Download kode kota / kelilingan data.
  void syncKodeKota() => _runSingleStep('Sync Kode Kota', () async {
        await _executeDownloadStep('Kelilingan');
      });

  /// Download/sync user login (sales setting) data.
  void syncUserLogin() => _runSingleStep('Sync User Login', () async {
        await _executeDownloadStep('Sales Setting');
      });

  /// Update application version check.
  void updateAplikasi() => _runSingleStep('Update Aplikasi', () async {
        // Placeholder: version update logic would go here
        await Future.delayed(const Duration(milliseconds: 500));
      });

  /// Execute pending server commands.
  void eksekusiPerintah() => _runSingleStep('Eksekusi Perintah', () async {
        // Placeholder: command execution logic would go here
        await Future.delayed(const Duration(milliseconds: 500));
      });

  /// Sync promo data.
  void syncPromo() => _runSingleStep('Sync Promo', () async {
        // Placeholder: promo sync logic would go here
        await Future.delayed(const Duration(milliseconds: 500));
      });

  /// Sync promo detail data.
  void syncPromoDetail() => _runSingleStep('Sync Promo Detail', () async {
        // Placeholder: promo detail sync logic would go here
        await Future.delayed(const Duration(milliseconds: 500));
      });
}
