import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

import '../data/local/database_helper.dart';
import '../data/models/kunci_harga_entry.dart';
import '../data/providers/api_provider.dart';
import 'crash_reporter.dart';

/// Service managing server-synced price locks per customer-product combination.
///
/// On [fetchKunciHarga], retrieves price lock entries from the API and persists
/// them to tb_kunci_harga. Falls back to local cache on API failure.
/// Skips entries whose product ID is not present in local tb_produk table,
/// logging a warning via CrashReporter.
///
/// Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7
class KunciHargaService extends GetxService {
  late final ApiProvider _api;
  late final DatabaseHelper _db;
  late final CrashReporter _crashReporter;

  /// In-memory map of price locks for the current customer.
  /// Key: productId, Value: locked price.
  final Map<String, int> _priceLocks = {};

  /// The customer ID currently loaded in memory.
  String _currentCustomerId = '';

  @override
  void onInit() {
    super.onInit();
    _api = Get.find<ApiProvider>();
    _db = Get.find<DatabaseHelper>();
    _crashReporter = Get.find<CrashReporter>();
  }

  /// Fetches price locks from API for [customerId], persists to DB,
  /// and loads into in-memory map. Falls back to local cache on failure.
  ///
  /// Requirement: 1.1, 1.5, 1.6, 1.7
  Future<void> fetchKunciHarga(String customerId) async {
    _currentCustomerId = customerId;
    _priceLocks.clear();

    try {
      final apiResult = await _api.getKunciHargaCust(customerId);

      if (apiResult != null) {
        // API call succeeded — persist to local DB and load into memory.
        // An empty list means no locks exist for this customer.
        await _persistAndLoad(customerId, apiResult);
        return;
      }
    } catch (_) {
      // Unexpected error — fall through to local cache
    }

    // Fallback: load from local cache (Req 1.6)
    await _loadFromCache(customerId);
  }

  /// Checks if a specific product-customer pair has an active price lock.
  ///
  /// Requirement: 1.2
  bool isLocked(String productId, String customerId) {
    if (customerId != _currentCustomerId) return false;
    return _priceLocks.containsKey(productId);
  }

  /// Returns the locked price for a product-customer pair, or null if not locked.
  ///
  /// Requirement: 1.2, 1.3
  int? getLockedPrice(String productId, String customerId) {
    if (customerId != _currentCustomerId) return null;
    return _priceLocks[productId];
  }

  /// Posts a price lock change to the server.
  ///
  /// Requirement: 1.4
  Future<bool> postKunciHarga(
      String customerId, String productId, int price) async {
    try {
      final success = await _api.postKunciHargaCust(customerId, productId, price);
      if (success) {
        // Update local state and DB on success
        _priceLocks[productId] = price;
        await _upsertLocalEntry(
          KunciHargaEntry(
            customerId: customerId,
            productId: productId,
            lockedPrice: price,
            lastSync: DateTime.now().toIso8601String(),
          ),
        );
      }
      return success;
    } catch (e) {
      _crashReporter.recordError(e, StackTrace.current);
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Persists API results to DB and loads valid entries into memory.
  /// Skips entries for products not present in local tb_produk (Req 1.7).
  Future<void> _persistAndLoad(
      String customerId, List<Map<String, dynamic>> apiData) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();

    // Clear existing entries for this customer before inserting fresh data
    await db.delete(
      'tb_kunci_harga',
      where: 'id_cust = ?',
      whereArgs: [customerId],
    );

    for (final item in apiData) {
      final productId = item['idprod']?.toString() ?? '';
      final lockedPrice = KunciHargaEntry.fromMap(item).lockedPrice;

      if (productId.isEmpty) continue;

      // Check if product exists in local tb_produk (Req 1.7)
      final productExists = await _productExistsLocally(db, productId);
      if (!productExists) {
        _crashReporter.recordError(
          Exception(
              'KunciHarga: product $productId not found in local tb_produk, skipping'),
          StackTrace.current,
        );
        continue;
      }

      // Persist to DB (Req 1.5)
      await db.insert('tb_kunci_harga', {
        'id_cust': customerId,
        'idprod': productId,
        'harga_kunci': lockedPrice,
        'last_sync': now,
      });

      // Load into memory
      _priceLocks[productId] = lockedPrice;
    }
  }

  /// Loads price lock entries from local tb_kunci_harga cache.
  Future<void> _loadFromCache(String customerId) async {
    final db = await _db.database;
    final rows = await db.query(
      'tb_kunci_harga',
      where: 'id_cust = ?',
      whereArgs: [customerId],
    );

    for (final row in rows) {
      final entry = KunciHargaEntry.fromMap(row);
      if (entry.productId.isNotEmpty) {
        _priceLocks[entry.productId] = entry.lockedPrice;
      }
    }
  }

  /// Upserts a single entry into tb_kunci_harga.
  Future<void> _upsertLocalEntry(KunciHargaEntry entry) async {
    final db = await _db.database;
    await db.insert(
      'tb_kunci_harga',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Checks if a product exists in local tb_produk table.
  Future<bool> _productExistsLocally(Database db, String productId) async {
    final result = await db.query(
      'tb_produk',
      columns: ['idprod'],
      where: 'idprod = ?',
      whereArgs: [productId],
      limit: 1,
    );
    return result.isNotEmpty;
  }
}
