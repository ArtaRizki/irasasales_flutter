import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

import '../data/local/database_helper.dart';
import '../data/providers/api_provider.dart';

/// Service managing server-synced promo point data with local caching.
///
/// Provides methods to:
/// - Sync promo poin records from the server to local [tb_promo_poin]
/// - Query poin value, date validity, satuan (unit), and remaining quota per product
/// - Handle sync failures gracefully with staleness tracking
///
/// The local table schema (tb_promo_poin) stores:
///   produk, tgl_mulai, tgl_akhir, poin, satuan, sisapromopoin, idcust, tanggal
///
/// Date validity uses tgl_mulai and tgl_akhir columns.
/// Quota tracking uses sisapromopoin — zero means promo exhausted.
///
/// Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7
class PromoPoinService extends GetxService {
  late final ApiProvider _api;
  late final DatabaseHelper _db;

  /// Timestamp of the last successful sync, for staleness display (Req 9.7).
  DateTime? _lastSyncTime;

  /// In-memory cache of promo poin records keyed by product ID.
  /// Each value holds the full row data for fast lookups.
  final Map<String, Map<String, dynamic>> _cache = {};

  @override
  void onInit() {
    super.onInit();
    _api = Get.find<ApiProvider>();
    _db = Get.find<DatabaseHelper>();
  }

  /// Returns the timestamp of the last successful sync, or null if never synced.
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Whether the local data is considered stale (never synced or sync failed).
  bool get isStale => _lastSyncTime == null;

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════

  /// Syncs promo poin data from the server to local PromoPoinTable (Req 9.1, 9.2).
  ///
  /// Compares server records against local entries:
  /// - New records are inserted
  /// - Changed records are updated
  /// - Existing records not present on server are left intact (offline safety)
  ///
  /// On failure: uses local cache with staleness timestamp (Req 9.7).
  Future<void> syncFromServer() async {
    try {
      final serverRecords = await _api.getPromoPoin();

      if (serverRecords != null) {
        final db = await _db.database;

        for (final record in serverRecords) {
          if (record is! Map<String, dynamic>) continue;

          final produk = record['produk']?.toString() ?? '';
          if (produk.isEmpty) continue;

          final localEntry = await _findLocalEntry(db, produk);

          final newEntry = {
            'produk': produk,
            'tanggal': record['tanggal']?.toString() ?? '',
            'idcust': record['idcust']?.toString() ?? '',
            'tgl_mulai': record['tgl_mulai']?.toString() ?? '',
            'tgl_akhir': record['tgl_akhir']?.toString() ?? '',
            'poin': _parseInt(record['poin']),
            'satuan': _parseInt(record['satuan']),
            'sisapromopoin': _parseInt(record['sisapromopoin']),
          };

          if (localEntry == null) {
            // New record — insert
            await db.insert('tb_promo_poin', newEntry);
          } else {
            // Existing — update if changed
            if (_hasChanged(localEntry, newEntry)) {
              await db.update(
                'tb_promo_poin',
                newEntry,
                where: 'produk = ?',
                whereArgs: [produk],
              );
            }
          }
        }

        _lastSyncTime = DateTime.now();

        // Refresh in-memory cache
        await _loadCache();
      }
    } catch (_) {
      // Sync failure: retain local cache, staleness is indicated
      // by _lastSyncTime remaining unchanged (Req 9.7).
      await _loadCache();
    }
  }

  /// Returns the promo poin value for [productId], or null if not found (Req 9.3).
  ///
  /// When remaining quota (sisapromopoin) is zero, returns null to indicate
  /// the promo is unavailable for that product (Req 9.6).
  int? getPoinProduk(String productId) {
    final entry = _cache[productId];
    if (entry == null) return null;

    // Zero quota disables promo poin selection (Req 9.6)
    final sisaPromo = _parseInt(entry['sisapromopoin']);
    if (sisaPromo <= 0) return null;

    return _parseInt(entry['poin']);
  }

  /// Validates that [transactionDate] falls within the promo start and end dates
  /// for [productId] (Req 9.4).
  ///
  /// Returns true if start_date <= transactionDate <= end_date.
  /// Returns false if the product has no promo entry or dates are invalid.
  bool isPoinTanggalValid(String productId, String transactionDate) {
    final entry = _cache[productId];
    if (entry == null) return false;

    final startStr = entry['tgl_mulai']?.toString() ?? '';
    final endStr = entry['tgl_akhir']?.toString() ?? '';

    if (startStr.isEmpty || endStr.isEmpty) return false;

    final start = DateTime.tryParse(startStr);
    final end = DateTime.tryParse(endStr);
    final txDate = DateTime.tryParse(transactionDate);

    if (start == null || end == null || txDate == null) return false;

    // Compare date only (ignore time component)
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);
    final transDate = DateTime(txDate.year, txDate.month, txDate.day);

    return !transDate.isBefore(startDate) && !transDate.isAfter(endDate);
  }

  /// Returns the unit type for promo poin calculation for [productId] (Req 9.5).
  ///
  /// Returns 'per peti' (satuan == 0) or 'per pcs' (satuan == 1), or null
  /// if the product has no promo entry.
  String? getPoinSatuan(String productId) {
    final entry = _cache[productId];
    if (entry == null) return null;

    final satuan = _parseInt(entry['satuan']);
    return satuan == 0 ? 'per peti' : 'per pcs';
  }

  /// Returns the remaining promo quota for [productId] (Req 9.6).
  ///
  /// Returns 0 if the product has no promo entry or quota is exhausted.
  /// When remaining quota is zero, promo poin selection is disabled for that product.
  int getRemainingQuota(String productId) {
    final entry = _cache[productId];
    if (entry == null) return 0;
    return _parseInt(entry['sisapromopoin']);
  }

  /// Loads all promo poin records from local DB into the in-memory cache.
  /// Called on init and after each sync. Useful for offline operation.
  Future<void> loadLocalData() async {
    await _loadCache();
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Loads all entries from tb_promo_poin into the in-memory cache.
  Future<void> _loadCache() async {
    _cache.clear();
    try {
      final db = await _db.database;
      final rows = await db.query('tb_promo_poin');
      for (final row in rows) {
        final produk = row['produk']?.toString() ?? '';
        if (produk.isNotEmpty) {
          _cache[produk] = Map<String, dynamic>.from(row);
        }
      }
    } catch (_) {
      // DB read failure — cache remains empty
    }
  }

  /// Finds a local promo poin entry by product ID.
  Future<Map<String, dynamic>?> _findLocalEntry(
      Database db, String productId) async {
    final rows = await db.query(
      'tb_promo_poin',
      where: 'produk = ?',
      whereArgs: [productId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// Checks if a server record differs from the local entry.
  bool _hasChanged(
      Map<String, dynamic> local, Map<String, dynamic> server) {
    return local['poin'] != server['poin'] ||
        local['satuan'] != server['satuan'] ||
        local['sisapromopoin'] != server['sisapromopoin'] ||
        local['tgl_mulai'] != server['tgl_mulai'] ||
        local['tgl_akhir'] != server['tgl_akhir'];
  }

  /// Safely parse an int from dynamic value.
  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
