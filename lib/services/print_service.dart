import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';

import '../data/local/database_helper.dart';

/// Supported document types for printing.
enum PrintDocumentType {
  salesOrder,
  nota,
  paymentReceipt,
  sample,
  pkh,
  denomination,
}

/// Infrastructure service for Bluetooth thermal printer communication.
///
/// Uses `flutter_blue_plus` for BLE discovery and connection, and formats
/// documents using ESC/POS commands compatible with standard 58mm/80mm
/// thermal printers.
///
/// Requirements: 21.1, 21.2, 21.3, 21.4, 21.5, 21.6, 21.7
class PrintService extends GetxService {
  // ── Observable state ───────────────────────────────────────────────────────
  var discoveredPrinters = <BluetoothDevice>[].obs;
  var connectedPrinter = Rxn<BluetoothDevice>();
  var isPrinting = false.obs;

  // ── BLE characteristics ────────────────────────────────────────────────────
  BluetoothCharacteristic? _writeCharacteristic;

  // ── Constants ──────────────────────────────────────────────────────────────
  static const int _scanTimeoutSeconds = 10;
  static const int _connectTimeoutSeconds = 5;
  static const int _maxCharsPerLine = 32; // 58mm paper width

  // ── ESC/POS command constants ──────────────────────────────────────────────
  static const List<int> _escInit = [0x1B, 0x40]; // Initialize printer
  static const List<int> _escAlignCenter = [0x1B, 0x61, 0x01];
  static const List<int> _escAlignLeft = [0x1B, 0x61, 0x00];
  // ignore: unused_field
  static const List<int> _escAlignRight = [0x1B, 0x61, 0x02];
  static const List<int> _escBoldOn = [0x1B, 0x45, 0x01];
  static const List<int> _escBoldOff = [0x1B, 0x45, 0x00];
  static const List<int> _escDoubleHeight = [0x1B, 0x21, 0x10];
  static const List<int> _escNormalSize = [0x1B, 0x21, 0x00];
  static const List<int> _escFeedAndCut = [0x1D, 0x56, 0x00]; // Full cut
  static const List<int> _escFeedLines = [0x1B, 0x64, 0x04]; // Feed 4 lines
  static const List<int> _lineFeed = [0x0A];

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Scans for paired Bluetooth thermal printers.
  ///
  /// Discovers BLE devices within [timeoutSeconds] (default 10 seconds).
  /// Results are stored in [discoveredPrinters].
  Future<void> scanPrinters({int timeoutSeconds = _scanTimeoutSeconds}) async {
    discoveredPrinters.clear();

    try {
      // Check if Bluetooth is available and on
      if (await FlutterBluePlus.isSupported == false) {
        throw Exception('Bluetooth tidak didukung pada perangkat ini');
      }

      final adapterState = FlutterBluePlus.adapterStateNow;
      if (adapterState != BluetoothAdapterState.on) {
        throw Exception('Bluetooth belum diaktifkan');
      }

      // Start scanning with timeout
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: timeoutSeconds),
      );

      // Listen to scan results
      final completer = Completer<void>();

      final subscription = FlutterBluePlus.scanResults.listen((results) {
        final devices = <BluetoothDevice>[];
        for (final result in results) {
          // Only add devices with a name (likely printers)
          if (result.device.platformName.isNotEmpty) {
            if (!devices.any((d) => d.remoteId == result.device.remoteId)) {
              devices.add(result.device);
            }
          }
        }
        discoveredPrinters.assignAll(devices);
      });

      // Wait for scan to complete
      await Future.delayed(Duration(seconds: timeoutSeconds));
      await FlutterBluePlus.stopScan();
      await subscription.cancel();

      if (!completer.isCompleted) {
        completer.complete();
      }
    } catch (e) {
      // If no printers found or error, surface the issue
      if (discoveredPrinters.isEmpty) {
        throw Exception(
          'Printer tidak ditemukan. Pastikan printer dalam keadaan hidup dan terpasang.',
        );
      }
    }
  }

  /// Connects to the specified Bluetooth printer.
  ///
  /// Establishes connection within [_connectTimeoutSeconds] (5 seconds).
  /// Discovers the writable characteristic for data transmission.
  Future<void> connectToPrinter(BluetoothDevice device) async {
    try {
      // Disconnect existing printer if any
      if (connectedPrinter.value != null) {
        await connectedPrinter.value!.disconnect();
        connectedPrinter.value = null;
        _writeCharacteristic = null;
      }

      // Connect with timeout
      await device.connect(
        timeout: const Duration(seconds: _connectTimeoutSeconds),
      );

      // Discover services to find writable characteristic
      final services = await device.discoverServices();
      for (final service in services) {
        for (final characteristic in service.characteristics) {
          if (characteristic.properties.write ||
              characteristic.properties.writeWithoutResponse) {
            _writeCharacteristic = characteristic;
            break;
          }
        }
        if (_writeCharacteristic != null) break;
      }

      if (_writeCharacteristic == null) {
        await device.disconnect();
        throw Exception(
          'Printer tidak mendukung mode tulis. Coba printer lain.',
        );
      }

      connectedPrinter.value = device;
    } on TimeoutException {
      throw Exception(
        'Koneksi ke printer gagal (timeout). Pastikan printer dalam keadaan hidup dan dalam jangkauan.',
      );
    } catch (e) {
      throw Exception(
        'Gagal terhubung ke printer: ${e.toString()}',
      );
    }
  }

  /// Prints a document of the given [type] with the provided [data].
  ///
  /// Returns `true` on success, `false` on failure.
  /// On success, increments the print count (`jmlCetak`) for the associated
  /// transaction record.
  Future<bool> printDocument(
    PrintDocumentType type,
    Map<String, dynamic> data,
  ) async {
    if (connectedPrinter.value == null || _writeCharacteristic == null) {
      throw Exception(
        'Printer belum terhubung. Silakan hubungkan printer terlebih dahulu.',
      );
    }

    if (isPrinting.value) {
      throw Exception('Sedang mencetak dokumen lain. Tunggu hingga selesai.');
    }

    isPrinting.value = true;

    try {
      // Format the document content using ESC/POS
      final bytes = _formatEscPos(type, data);

      // Send data to printer in chunks to avoid BLE packet size limitations
      final chunkSize = 20; // BLE typical MTU
      for (var i = 0; i < bytes.length; i += chunkSize) {
        final end = (i + chunkSize > bytes.length) ? bytes.length : i + chunkSize;
        final chunk = bytes.sublist(i, end);

        await _writeCharacteristic!.write(
          Uint8List.fromList(chunk),
          withoutResponse:
              _writeCharacteristic!.properties.writeWithoutResponse,
        );

        // Small delay between chunks for printer buffer
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // Increment print count on success (Req 21.5)
      await _incrementPrintCount(
        _getTableNameForType(type),
        data['nonota']?.toString() ?? '',
      );

      isPrinting.value = false;
      return true;
    } catch (e) {
      isPrinting.value = false;
      throw Exception(
        'Gagal mencetak dokumen. Pastikan printer masih terhubung dan siap.',
      );
    }
  }

  // ── Private: ESC/POS formatting ────────────────────────────────────────────

  /// Routes formatting to the appropriate template based on document type.
  List<int> _formatEscPos(PrintDocumentType type, Map<String, dynamic> data) {
    switch (type) {
      case PrintDocumentType.salesOrder:
        return _formatSalesOrder(data);
      case PrintDocumentType.nota:
        return _formatNota(data);
      case PrintDocumentType.paymentReceipt:
        return _formatPaymentReceipt(data);
      case PrintDocumentType.sample:
        return _formatSample(data);
      case PrintDocumentType.pkh:
        return _formatPkh(data);
      case PrintDocumentType.denomination:
        return _formatDenomination(data);
    }
  }

  /// Formats a sales order document for thermal printing.
  List<int> _formatSalesOrder(Map<String, dynamic> data) {
    final bytes = <int>[];
    bytes.addAll(_escInit);

    // Header
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_escDoubleHeight);
    bytes.addAll(_textToBytes('SALES ORDER'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escNormalSize);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_lineFeed);

    // Document info
    bytes.addAll(_escAlignLeft);
    bytes.addAll(_textToBytes('No   : ${data['nonota'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Tgl  : ${data['tanggal'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Cust : ${data['customer'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Sales: ${data['sales'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Items
    final items = data['items'] as List<dynamic>? ?? [];
    for (final item in items) {
      final produk = item['produk']?.toString() ?? '';
      final qty = item['qty']?.toString() ?? '0';
      final pcs = item['pcs']?.toString() ?? '0';
      final jumlah = item['jumlah']?.toString() ?? '0';

      bytes.addAll(_textToBytes(produk));
      bytes.addAll(_lineFeed);
      bytes.addAll(_textToBytes(
        _padRight('  ${qty}D ${pcs}P', 16) + _padLeft(jumlah, 16),
      ));
      bytes.addAll(_lineFeed);
    }

    // Totals
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes(
      _padRight('Bruto', 16) + _padLeft('${data['bruto'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes(
      _padRight('Diskon', 16) + _padLeft('${data['diskon'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_textToBytes(
      _padRight('Netto', 16) + _padLeft('${data['netto'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_textToBytes(
      _padRight('Poin', 16) + _padLeft('${data['totalpoin'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);

    // Footer
    bytes.addAll(_lineFeed);
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_textToBytes('Tgl Kirim: ${data['tglKirim'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escFeedLines);
    bytes.addAll(_escFeedAndCut);

    return bytes;
  }

  /// Formats a nota (invoice) document for thermal printing.
  List<int> _formatNota(Map<String, dynamic> data) {
    final bytes = <int>[];
    bytes.addAll(_escInit);

    // Header
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_escDoubleHeight);
    bytes.addAll(_textToBytes('NOTA'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escNormalSize);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_lineFeed);

    // Document info
    bytes.addAll(_escAlignLeft);
    bytes.addAll(_textToBytes('No   : ${data['nonota'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Tgl  : ${data['tanggal'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Cust : ${data['customer'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Sales: ${data['sales'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Kirim: ${data['delnote'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Items
    final items = data['items'] as List<dynamic>? ?? [];
    for (final item in items) {
      final produk = item['produk']?.toString() ?? '';
      final qty = item['qty']?.toString() ?? '0';
      final pcs = item['pcs']?.toString() ?? '0';
      final jumlah = item['jumlah']?.toString() ?? '0';

      bytes.addAll(_textToBytes(produk));
      bytes.addAll(_lineFeed);
      bytes.addAll(_textToBytes(
        _padRight('  ${qty}D ${pcs}P', 16) + _padLeft(jumlah, 16),
      ));
      bytes.addAll(_lineFeed);
    }

    // Totals
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes(
      _padRight('Bruto', 16) + _padLeft('${data['bruto'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes(
      _padRight('Diskon', 16) + _padLeft('${data['diskon'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_textToBytes(
      _padRight('Netto', 16) + _padLeft('${data['netto'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_textToBytes(
      _padRight('Poin', 16) + _padLeft('${data['totalpoin'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);

    // Payment info
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes(
      _padRight('Bayar', 16) + _padLeft('${data['totalBayar'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Cara : ${data['caraBayar'] ?? ''}'));
    bytes.addAll(_lineFeed);

    // Footer
    bytes.addAll(_lineFeed);
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_textToBytes('Terima Kasih'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escFeedLines);
    bytes.addAll(_escFeedAndCut);

    return bytes;
  }

  /// Formats a payment receipt document for thermal printing.
  List<int> _formatPaymentReceipt(Map<String, dynamic> data) {
    final bytes = <int>[];
    bytes.addAll(_escInit);

    // Header
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_escDoubleHeight);
    bytes.addAll(_textToBytes('BUKTI PEMBAYARAN'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escNormalSize);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_lineFeed);

    // Document info
    bytes.addAll(_escAlignLeft);
    bytes.addAll(_textToBytes('Tgl    : ${data['tglbayar'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('No Nota: ${data['nonota'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Cust   : ${data['customer'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Payment details
    bytes.addAll(_textToBytes(
      _padRight('Tagihan', 16) + _padLeft('${data['jmlTagihan'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_textToBytes(
      _padRight('Bayar', 16) + _padLeft('${data['jmlbayar'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_textToBytes(
      _padRight('Sisa', 16) + _padLeft('${data['sisa'] ?? 0}', 16),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Method info
    bytes.addAll(_textToBytes('Metode : ${data['caraBayar'] ?? ''}'));
    bytes.addAll(_lineFeed);
    if ((data['custbank'] ?? '').toString().isNotEmpty) {
      bytes.addAll(_textToBytes('Bank   : ${data['custbank']}'));
      bytes.addAll(_lineFeed);
    }
    if ((data['nobuktibayar'] ?? '').toString().isNotEmpty) {
      bytes.addAll(_textToBytes('Bukti  : ${data['nobuktibayar']}'));
      bytes.addAll(_lineFeed);
    }

    // Footer
    bytes.addAll(_lineFeed);
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_textToBytes('Terima Kasih'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escFeedLines);
    bytes.addAll(_escFeedAndCut);

    return bytes;
  }

  /// Formats a sample distribution document for thermal printing.
  List<int> _formatSample(Map<String, dynamic> data) {
    final bytes = <int>[];
    bytes.addAll(_escInit);

    // Header
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_escDoubleHeight);
    bytes.addAll(_textToBytes('SAMPEL'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escNormalSize);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_lineFeed);

    // Document info
    bytes.addAll(_escAlignLeft);
    bytes.addAll(_textToBytes('No   : ${data['nonota'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Tgl  : ${data['tanggal'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Cust : ${data['customer'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Sales: ${data['sales'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Items
    final items = data['items'] as List<dynamic>? ?? [];
    for (final item in items) {
      final produk = item['produk']?.toString() ?? '';
      final qty = item['qty']?.toString() ?? '0';
      final pcs = item['pcs']?.toString() ?? '0';

      bytes.addAll(_textToBytes(produk));
      bytes.addAll(_lineFeed);
      bytes.addAll(_textToBytes('  Qty: ${qty}D ${pcs}P'));
      bytes.addAll(_lineFeed);

      // Include exp date and production code if available
      if ((item['exp_date'] ?? '').toString().isNotEmpty) {
        bytes.addAll(_textToBytes('  Exp: ${item['exp_date']}'));
        bytes.addAll(_lineFeed);
      }
      if ((item['kode_produksi'] ?? '').toString().isNotEmpty) {
        bytes.addAll(_textToBytes('  Kd : ${item['kode_produksi']}'));
        bytes.addAll(_lineFeed);
      }
    }

    // Footer
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_textToBytes('Terima Kasih'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escFeedLines);
    bytes.addAll(_escFeedAndCut);

    return bytes;
  }

  /// Formats a PKH (visit change / ubah kunjung) document for thermal printing.
  List<int> _formatPkh(Map<String, dynamic> data) {
    final bytes = <int>[];
    bytes.addAll(_escInit);

    // Header
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_escDoubleHeight);
    bytes.addAll(_textToBytes('UBAH KUNJUNG'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escNormalSize);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_lineFeed);

    // Document info
    bytes.addAll(_escAlignLeft);
    bytes.addAll(_textToBytes('Tgl  : ${data['tanggal'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('NoPKH: ${data['nopkh'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Kend : ${data['nokend'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Sales: ${data['sales'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Ket  : ${data['keterangan'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Detail items
    final details = data['details'] as List<dynamic>? ?? [];
    for (final detail in details) {
      final idcust = detail['idcust']?.toString() ?? '';
      final idprod = detail['idprod']?.toString() ?? '';
      final isipeti = detail['isipeti']?.toString() ?? '0';
      final isisatu = detail['isisatu']?.toString() ?? '0';
      final turunpeti = detail['turunpeti']?.toString() ?? '0';
      final turunsatu = detail['turunsatu']?.toString() ?? '0';

      bytes.addAll(_textToBytes('$idcust - $idprod'));
      bytes.addAll(_lineFeed);
      bytes.addAll(_textToBytes('  Isi  : ${isipeti}P ${isisatu}S'));
      bytes.addAll(_lineFeed);
      bytes.addAll(_textToBytes('  Turun: ${turunpeti}P ${turunsatu}S'));
      bytes.addAll(_lineFeed);
    }

    // Footer with timestamp
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_textToBytes('Cetak: ${data['cetakjam'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escFeedLines);
    bytes.addAll(_escFeedAndCut);

    return bytes;
  }

  /// Formats a denomination summary document for thermal printing.
  List<int> _formatDenomination(Map<String, dynamic> data) {
    final bytes = <int>[];
    bytes.addAll(_escInit);

    // Header
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_escDoubleHeight);
    bytes.addAll(_textToBytes('DENOMINASI'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escNormalSize);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_lineFeed);

    // Document info
    bytes.addAll(_escAlignLeft);
    bytes.addAll(_textToBytes('Tgl  : ${data['tanggal'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Kend : ${data['nokend'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Sales: ${data['sales'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_textToBytes('Nota : ${data['nota'] ?? 0}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Column header
    bytes.addAll(_escBoldOn);
    bytes.addAll(_textToBytes(
      _padRight('Jenis', 10) +
          _padLeft('Nom', 8) +
          _padLeft('Jml', 6) +
          _padLeft('Total', 8),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOff);
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);

    // Denomination items
    final items = data['items'] as List<dynamic>? ?? [];
    int grandTotal = 0;
    for (final item in items) {
      final jenis = item['jenis']?.toString() ?? '';
      final nominal = item['nominal']?.toString() ?? '0';
      final jumlah = item['jumlah']?.toString() ?? '0';
      final total = item['total'] ?? 0;
      grandTotal += (total is int) ? total : int.tryParse(total.toString()) ?? 0;

      bytes.addAll(_textToBytes(
        _padRight(jenis, 10) +
            _padLeft(nominal, 8) +
            _padLeft(jumlah, 6) +
            _padLeft(total.toString(), 8),
      ));
      bytes.addAll(_lineFeed);
    }

    // Grand total
    bytes.addAll(_separator());
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOn);
    bytes.addAll(_textToBytes(
      _padRight('TOTAL', 24) + _padLeft(grandTotal.toString(), 8),
    ));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escBoldOff);

    // Footer
    bytes.addAll(_lineFeed);
    bytes.addAll(_escAlignCenter);
    bytes.addAll(_textToBytes('Cetak: ${data['printed_at'] ?? ''}'));
    bytes.addAll(_lineFeed);
    bytes.addAll(_escFeedLines);
    bytes.addAll(_escFeedAndCut);

    return bytes;
  }

  // ── Private: Print count increment ─────────────────────────────────────────

  /// Increments the `jmlCetak` field by 1 for the given transaction record.
  Future<void> _incrementPrintCount(String tableName, String nonota) async {
    if (tableName.isEmpty || nonota.isEmpty) return;

    try {
      final db = await DatabaseHelper.instance.database;
      await db.rawUpdate(
        'UPDATE $tableName SET jmlCetak = jmlCetak + 1 WHERE nonota = ?',
        [nonota],
      );
    } catch (_) {
      // Non-critical: silently ignore if table doesn't have jmlCetak column
    }
  }

  /// Maps a [PrintDocumentType] to the corresponding database table name.
  String _getTableNameForType(PrintDocumentType type) {
    switch (type) {
      case PrintDocumentType.salesOrder:
        return 'tb_order';
      case PrintDocumentType.nota:
        return 'tb_header';
      case PrintDocumentType.paymentReceipt:
        return 'tb_bayar_tagihan';
      case PrintDocumentType.sample:
        return 'tb_sampel';
      case PrintDocumentType.pkh:
        return 'tb_ubahkunjung';
      case PrintDocumentType.denomination:
        return 'tb_denominasi';
    }
  }

  // ── Private: Utility helpers ───────────────────────────────────────────────

  /// Converts a String to bytes using Latin-1 encoding (standard for ESC/POS).
  List<int> _textToBytes(String text) {
    // Truncate to max line width if needed
    final truncated =
        text.length > _maxCharsPerLine ? text.substring(0, _maxCharsPerLine) : text;
    return truncated.codeUnits;
  }

  /// Creates a separator line of dashes.
  List<int> _separator() {
    return _textToBytes('-' * _maxCharsPerLine);
  }

  /// Right-pads a string to the given width.
  String _padRight(String text, int width) {
    if (text.length >= width) return text.substring(0, width);
    return text + ' ' * (width - text.length);
  }

  /// Left-pads a string to the given width.
  String _padLeft(String text, int width) {
    if (text.length >= width) return text.substring(0, width);
    return ' ' * (width - text.length) + text;
  }

  /// Disconnects the current printer and cleans up resources.
  Future<void> disconnect() async {
    if (connectedPrinter.value != null) {
      try {
        await connectedPrinter.value!.disconnect();
      } catch (_) {
        // Ignore disconnect errors
      }
      connectedPrinter.value = null;
      _writeCharacteristic = null;
    }
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
}
