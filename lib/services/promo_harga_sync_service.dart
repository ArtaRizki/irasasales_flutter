import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

import '../data/local/database_helper.dart';
import '../data/models/promo_harga_track.dart';

/// Service ensuring promo pricing consistency across different route sheets
/// (kelilingan) for the same customer.
///
/// Mirrors the native `sinkronPromoHargaJenisOrderBedaKelilinganSama` logic:
/// - Aggregates promo qty claimed across all kelilingan for a customer-product-date
/// - Determines remaining promo eligibility by comparing against promo limit
/// - Recalculates quota when orders are cancelled
/// - Detects data staleness when cross-route data hasn't been refreshed since session start
///
/// Stores tracking data in tb_promo_harga_track for offline promo limit enforcement.
///
/// Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7
class PromoHargaSyncService extends GetxService {
  late final DatabaseHelper _db;

  /// Observable staleness warning flag for UI display.
  var isStaleWarningVisible = false.obs;

  /// Last sync timestamp for staleness checks.
  DateTime? _lastSyncTime;

  @override
  void onInit() {
    super.onInit();
    _db = Get.find<DatabaseHelper>();
  }

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════

  /// Gets total promo qty already claimed across all kelilingan for a
  /// customer-product-date combination.
  ///
  /// Queries local tb_promo_harga_track records and sums promo_qty across
  /// all kelilingan entries for the specified date.
  ///
  /// Also checks tb_order_detail for matching orders across different
  /// kelilingan on the same day (Req 12.1, 12.4).
  Future<int> getPromoQtyAcrossRoutes(
    String custId,
    String productId,
    String date,
  ) async {
    final db = await _db.database;

    // Sum promo quantities from tracking table across all kelilingan
    final trackResult = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(promo_qty), 0) as total_qty
      FROM tb_promo_harga_track
      WHERE id_cust = ? AND idprod = ? AND tanggal = ?
      ''',
      [custId, productId, date],
    );

    int totalFromTrack = 0;
    if (trackResult.isNotEmpty) {
      totalFromTrack = _parseInt(trackResult.first['total_qty']);
    }

    // Also query tb_order_detail across different kelilingan for same date/customer
    // to catch any orders not yet tracked (Req 12.4)
    final orderResult = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(od.qty), 0) as total_qty
      FROM tb_order_detail od
      INNER JOIN tb_order o ON od.nonota = o.nonota
      WHERE o.id_cust = ? AND od.produk = ? AND o.tgl = ?
        AND od.statPromoPoin != ''
        AND o.nonota NOT IN (
          SELECT nonota FROM tb_promo_harga_track
          WHERE id_cust = ? AND idprod = ? AND tanggal = ?
        )
      ''',
      [custId, productId, date, custId, productId, date],
    );

    int totalFromOrders = 0;
    if (orderResult.isNotEmpty) {
      totalFromOrders = _parseInt(orderResult.first['total_qty']);
    }

    return totalFromTrack + totalFromOrders;
  }

  /// Determines remaining promo eligibility.
  ///
  /// Returns max(0, promoLimit - totalClaimed).
  /// When result is 0, excess quantity should be priced at regular rate (Req 12.3).
  int getRemainingPromoQty(int promoLimit, int totalClaimed) {
    if (promoLimit <= 0) return 0;
    final remaining = promoLimit - totalClaimed;
    return remaining > 0 ? remaining : 0;
  }

  /// Recalculates available promo quota after an order cancellation.
  ///
  /// Removes the cancelled order's tracking entry from tb_promo_harga_track,
  /// effectively restoring that quota for the customer-product on other
  /// kelilingan (Req 12.5).
  Future<void> recalculateOnCancellation(
    String custId,
    String productId,
    String date,
  ) async {
    final db = await _db.database;

    // Find tracking entries for cancelled orders (orders no longer active)
    // Remove entries whose nonota no longer exists in tb_order or is cancelled
    final cancelledEntries = await db.rawQuery(
      '''
      SELECT pht.nonota, pht.kelilingan
      FROM tb_promo_harga_track pht
      WHERE pht.id_cust = ? AND pht.idprod = ? AND pht.tanggal = ?
        AND pht.nonota NOT IN (
          SELECT nonota FROM tb_order
          WHERE id_cust = ? AND tgl = ? AND statAktif != 'batal'
        )
      ''',
      [custId, productId, date, custId, date],
    );

    // Remove cancelled entries from tracking table
    for (final entry in cancelledEntries) {
      final nonota = entry['nonota']?.toString() ?? '';
      if (nonota.isNotEmpty) {
        await db.delete(
          'tb_promo_harga_track',
          where: 'id_cust = ? AND idprod = ? AND tanggal = ? AND nonota = ?',
          whereArgs: [custId, productId, date, nonota],
        );
      }
    }

    // Update last sync time after recalculation
    _lastSyncTime = DateTime.now();
  }

  /// Checks if cross-route promo data is stale.
  ///
  /// Data is considered stale if the last sync occurred before [sessionStart].
  /// When stale, a warning should be displayed recommending manual sync (Req 12.7).
  bool isDataStale(DateTime sessionStart) {
    if (_lastSyncTime == null) {
      // No sync has occurred this session — data is stale
      isStaleWarningVisible.value = true;
      return true;
    }

    final isStale = _lastSyncTime!.isBefore(sessionStart);
    isStaleWarningVisible.value = isStale;
    return isStale;
  }

  // ═══════════════════════════════════════════════════════════════
  // TRACKING DATA MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Records a promo quantity claim for cross-route tracking (Req 12.6).
  ///
  /// Called when a promo-priced item is added to an order.
  Future<void> trackPromoQty({
    required String date,
    required String custId,
    required String productId,
    required String kelilingan,
    required int promoQty,
    required String nonota,
  }) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();

    await db.insert(
      'tb_promo_harga_track',
      {
        'tanggal': date,
        'id_cust': custId,
        'idprod': productId,
        'kelilingan': kelilingan,
        'promo_qty': promoQty,
        'nonota': nonota,
        'last_sync': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    _lastSyncTime = DateTime.now();
  }

  /// Updates an existing tracking entry (e.g., qty change in cart).
  Future<void> updateTrackingQty({
    required String nonota,
    required String productId,
    required int newPromoQty,
  }) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();

    await db.update(
      'tb_promo_harga_track',
      {
        'promo_qty': newPromoQty,
        'last_sync': now,
      },
      where: 'nonota = ? AND idprod = ?',
      whereArgs: [nonota, productId],
    );

    _lastSyncTime = DateTime.now();
  }

  /// Removes tracking entry for a specific order (e.g., on order deletion).
  Future<void> removeTracking({
    required String nonota,
    String? productId,
  }) async {
    final db = await _db.database;

    if (productId != null) {
      await db.delete(
        'tb_promo_harga_track',
        where: 'nonota = ? AND idprod = ?',
        whereArgs: [nonota, productId],
      );
    } else {
      await db.delete(
        'tb_promo_harga_track',
        where: 'nonota = ?',
        whereArgs: [nonota],
      );
    }
  }

  /// Loads all tracking entries for a customer-product-date combination.
  Future<List<PromoHargaTrack>> getTrackingEntries(
    String custId,
    String productId,
    String date,
  ) async {
    final db = await _db.database;
    final rows = await db.query(
      'tb_promo_harga_track',
      where: 'id_cust = ? AND idprod = ? AND tanggal = ?',
      whereArgs: [custId, productId, date],
    );

    return rows.map((r) => PromoHargaTrack.fromMap(r)).toList();
  }

  /// Refreshes tracking data from local order records.
  ///
  /// Rebuilds tb_promo_harga_track entries from tb_order + tb_order_detail
  /// for the specified date/customer. This serves as a manual sync for
  /// resolving staleness (Req 12.7).
  Future<void> refreshFromLocalOrders(String custId, String date) async {
    final db = await _db.database;

    // Get all active promo orders for this customer on this date
    final orders = await db.rawQuery(
      '''
      SELECT o.nonota, o.kelilingan, od.produk, od.qty
      FROM tb_order o
      INNER JOIN tb_order_detail od ON o.nonota = od.nonota
      WHERE o.id_cust = ? AND o.tgl = ?
        AND o.statAktif != 'batal'
        AND od.statPromoPoin != ''
      ''',
      [custId, date],
    );

    // Clear existing tracking entries for this customer-date
    await db.delete(
      'tb_promo_harga_track',
      where: 'id_cust = ? AND tanggal = ?',
      whereArgs: [custId, date],
    );

    final now = DateTime.now().toIso8601String();

    // Re-insert from order data
    for (final order in orders) {
      await db.insert(
        'tb_promo_harga_track',
        {
          'tanggal': date,
          'id_cust': custId,
          'idprod': order['produk']?.toString() ?? '',
          'kelilingan': order['kelilingan']?.toString() ?? '',
          'promo_qty': _parseInt(order['qty']),
          'nonota': order['nonota']?.toString() ?? '',
          'last_sync': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    _lastSyncTime = DateTime.now();
    isStaleWarningVisible.value = false;
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Parses a dynamic value to int, handling null and string cases.
  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
