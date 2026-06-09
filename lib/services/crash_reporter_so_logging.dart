import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'crash_reporter.dart';

/// Extension on [CrashReporter] that adds per-item crash context logging
/// for Sales Order creation.
///
/// Logs per-product custom keys (barang_0, barang_1, ...) and summary keys
/// to provide full order context in crash reports.
///
/// Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7
extension CrashReporterSOLogging on CrashReporter {
  /// Maximum number of per-item keys to log before truncating.
  static const int _maxItems = 50;

  /// Delimiter used to separate fields in per-item key values.
  static const String delimiter = '|';

  /// Logs per-item custom keys and transaction summary to Crashlytics.
  ///
  /// Each cart item is logged as `barang_N` with value format:
  /// `productId|harga|qty|poin` (pipe-delimited).
  ///
  /// Summary keys logged: `total_barang`, `sub_total`, `total`, `metode_bayar`.
  ///
  /// If [cartItems] has more than 50 items, only the first 50 are logged
  /// and a `barang_truncated = true` key is set (Req 10.6).
  ///
  /// Any exceptions during logging are caught and swallowed silently
  /// to ensure the save operation is never interrupted (Req 10.7).
  void logOrderContext({
    required List<Map<String, dynamic>> cartItems,
    required int totalBarang,
    required int subTotal,
    required int total,
    required String metodeBayar,
  }) {
    try {
      final crashlytics = FirebaseCrashlytics.instance;

      // Determine how many items to log (Req 10.6)
      final int itemCount = cartItems.length;
      final int logCount = itemCount > _maxItems ? _maxItems : itemCount;

      // Log per-product keys: barang_0, barang_1, ... (Req 10.1, 10.2, 10.5)
      for (int i = 0; i < logCount; i++) {
        final item = cartItems[i];
        final productId = item['idprod'] ?? '';
        final harga = item['harga'] ?? 0;
        final qty = item['qty'] ?? 0;
        final poin = item['poin'] ?? 0;

        // Format: productId|harga|qty|poin
        final value = '$productId$delimiter$harga$delimiter$qty$delimiter$poin';
        crashlytics.setCustomKey('barang_$i', value);
      }

      // Set truncation indicator if items exceed limit (Req 10.6)
      if (itemCount > _maxItems) {
        crashlytics.setCustomKey('barang_truncated', true);
      }

      // Log summary keys (Req 10.3)
      crashlytics.setCustomKey('total_barang', totalBarang);
      crashlytics.setCustomKey('sub_total', subTotal);
      crashlytics.setCustomKey('total', total);
      crashlytics.setCustomKey('metode_bayar', metodeBayar);
    } catch (_) {
      // Swallow any logging exceptions silently (Req 10.7)
    }
  }

  /// Parses a per-item key value string back into its component parts.
  ///
  /// Returns a map with keys: `idprod`, `harga`, `qty`, `poin`.
  /// Returns null if the format is invalid.
  static Map<String, dynamic>? parseItemKey(String value) {
    final parts = value.split(delimiter);
    if (parts.length != 4) return null;

    return {
      'idprod': parts[0],
      'harga': int.tryParse(parts[1]) ?? 0,
      'qty': int.tryParse(parts[2]) ?? 0,
      'poin': int.tryParse(parts[3]) ?? 0,
    };
  }
}
