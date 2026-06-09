import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/local/database_helper.dart';
import '../../../services/print_service.dart';

/// Print document type identifier used by the mixin to determine
/// which shared_preferences key to check before printing.
enum PrintSettingType {
  salesOrder,
  nota,
  tagihan,
}

/// Data class representing a queued print request.
class _PrintRequest {
  final PrintDocumentType documentType;
  final Map<String, dynamic> data;

  _PrintRequest({required this.documentType, required this.data});
}

/// Mixin that adds print invocation logic to the SalesOrderEntryController.
///
/// Provides:
/// - Concurrency guard (`_isPrinting` + `_printQueue`)
/// - Setting-aware print gating (`_shouldPrint`)
/// - Automatic print after save (`printAfterSave`)
/// - Reprint last order (`reprintLastOrder`)
/// - Print counter increment (`_incrementPrintCounter`)
///
/// Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7
mixin PrintMixin on GetxController {
  // ── Concurrency guard ──────────────────────────────────────────────────────
  bool _isPrinting = false;
  final List<_PrintRequest> _printQueue = [];

  // ── Last printed order (for reprint) ───────────────────────────────────────
  PrintDocumentType? _lastPrintType;
  Map<String, dynamic>? _lastPrintData;

  // ── Shared preferences keys (matching native SettingTable) ─────────────────
  static const String _keyBluePrint = 'blue_print';
  static const String _keyPrintSo = 'print_so';
  static const String _keyPrintNota = 'print_nota';
  static const String _keyPrintTagihan = 'print_tagihan';

  // ═══════════════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════════════

  /// Prints the given document after a successful save, respecting user
  /// settings and concurrency constraints.
  ///
  /// [type] determines which setting key is checked.
  /// [data] is the document payload forwarded to [PrintService.printDocument].
  ///
  /// If a print operation is already in progress, the request is queued and
  /// processed sequentially (Req 5.4).
  Future<void> printAfterSave(PrintSettingType type, Map<String, dynamic> data) async {
    // Check if this document type should be printed (Req 5.3)
    final shouldPrint = await _shouldPrint(type);
    if (!shouldPrint) return;

    final docType = _mapSettingToDocumentType(type);

    // Store for reprint capability (Req 5.5)
    _lastPrintType = docType;
    _lastPrintData = Map<String, dynamic>.from(data);

    // Enqueue or execute immediately (Req 5.4)
    if (_isPrinting) {
      _printQueue.add(_PrintRequest(documentType: docType, data: data));
      return;
    }

    await _executePrint(docType, data);
  }

  /// Reprints the last saved order's document (Req 5.5).
  ///
  /// If no previous print data exists, shows a warning snackbar.
  Future<void> reprintLastOrder() async {
    if (_lastPrintType == null || _lastPrintData == null) {
      Get.snackbar('Cetak Ulang', 'Tidak ada data order terakhir untuk dicetak.');
      return;
    }

    if (_isPrinting) {
      _printQueue.add(
        _PrintRequest(documentType: _lastPrintType!, data: _lastPrintData!),
      );
      return;
    }

    await _executePrint(_lastPrintType!, _lastPrintData!);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Reads shared_preferences to determine if printing is enabled for [type].
  ///
  /// The master toggle `blue_print` must be enabled AND the specific document
  /// toggle must be enabled for printing to proceed (Req 5.3).
  Future<bool> _shouldPrint(PrintSettingType type) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Master BLE print toggle
      final bluePrintEnabled = prefs.getBool(_keyBluePrint) ?? false;
      if (!bluePrintEnabled) return false;

      // Document-specific toggle
      switch (type) {
        case PrintSettingType.salesOrder:
          return prefs.getBool(_keyPrintSo) ?? false;
        case PrintSettingType.nota:
          return prefs.getBool(_keyPrintNota) ?? false;
        case PrintSettingType.tagihan:
          return prefs.getBool(_keyPrintTagihan) ?? false;
      }
    } catch (_) {
      return false;
    }
  }

  /// Core print execution with retry/skip dialog on failure (Req 5.7).
  Future<void> _executePrint(
    PrintDocumentType docType,
    Map<String, dynamic> data,
  ) async {
    _isPrinting = true;

    try {
      final printService = Get.find<PrintService>();
      final success = await printService.printDocument(docType, data);

      if (success) {
        // Increment print counter in local DB (Req 5.6)
        await _incrementPrintCounter(
          data['nonota']?.toString() ?? '',
          data['tanggal']?.toString() ?? '',
          data['id_cust']?.toString() ?? '',
          data['sales']?.toString() ?? '',
        );
      }
    } catch (e) {
      // Handle PrintService connection failure with retry/skip (Req 5.7)
      await _showPrintFailureDialog(docType, data, e.toString());
    } finally {
      _isPrinting = false;
      // Process next queued request if any
      await _processQueue();
    }
  }

  /// Processes the next item in the print queue after current print completes.
  Future<void> _processQueue() async {
    if (_printQueue.isEmpty) return;

    final next = _printQueue.removeAt(0);
    await _executePrint(next.documentType, next.data);
  }

  /// Increments the `jmlCetak` counter for the printed document in local DB (Req 5.6).
  ///
  /// Parameters mirror native isProsesCetakSedangBerjalan completion logic:
  /// - [nonota]: The nota/SO number used as primary key
  /// - [sTanggal]: Transaction date (for potential lookup fallback)
  /// - [sIdCust]: Customer ID (for potential lookup fallback)
  /// - [sLogin]: Sales login/name (for potential lookup fallback)
  Future<void> _incrementPrintCounter(
    String nonota,
    String sTanggal,
    String sIdCust,
    String sLogin,
  ) async {
    if (nonota.isEmpty) return;

    try {
      final db = await DatabaseHelper.instance.database;

      // Try tb_order first (Sales Order)
      int rowsAffected = await db.rawUpdate(
        'UPDATE tb_order SET jmlCetak = jmlCetak + 1 WHERE nonota = ?',
        [nonota],
      );

      // If not found in tb_order, try tb_header (Nota)
      if (rowsAffected == 0) {
        await db.rawUpdate(
          'UPDATE tb_header SET jmlCetak = jmlCetak + 1 WHERE nonota = ?',
          [nonota],
        );
      }
    } catch (_) {
      // Non-critical: silently ignore counter increment failures
    }
  }

  /// Shows a retry/skip dialog when PrintService encounters a connection failure.
  Future<void> _showPrintFailureDialog(
    PrintDocumentType docType,
    Map<String, dynamic> data,
    String errorMessage,
  ) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Gagal Mencetak'),
        content: Text(
          'Koneksi ke printer gagal.\n$errorMessage\n\nCoba lagi atau lewati?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Lewati'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (result == true) {
      // Retry the print operation
      await _executePrint(docType, data);
    }
    // If skipped (result == false or null), do nothing — move on
  }

  /// Maps [PrintSettingType] to the corresponding [PrintDocumentType].
  PrintDocumentType _mapSettingToDocumentType(PrintSettingType type) {
    switch (type) {
      case PrintSettingType.salesOrder:
        return PrintDocumentType.salesOrder;
      case PrintSettingType.nota:
        return PrintDocumentType.nota;
      case PrintSettingType.tagihan:
        return PrintDocumentType.paymentReceipt;
    }
  }
}
