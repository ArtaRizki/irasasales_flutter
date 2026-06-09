import 'package:get/get.dart';

import '../data/local/database_helper.dart';
import '../data/models/lembar_kelilingan_entry.dart';
import '../data/providers/api_provider.dart';

/// Service responsible for fetching and processing route delivery sheets.
///
/// Categorizes entries into Terjual (sold), BS_Naik (returns picked up),
/// and BS_Turun (returns dropped). Matches entries against nota records
/// to identify unmatched items. Persists data locally for offline fallback.
///
/// Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7
class LembarKelilinganService extends GetxService {
  // ── Dependencies ─────────────────────────────────────────────────────────
  final ApiProvider _api = Get.find<ApiProvider>();
  final DatabaseHelper _db = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────────────────
  final entries = <LembarKelilinganEntry>[].obs;
  var isLoading = false.obs;
  var lastError = ''.obs;

  // ── Valid categories ─────────────────────────────────────────────────────
  static const String kategoriTerjual = 'terjual';
  static const String kategoriBsNaik = 'bs_naik';
  static const String kategoriBsTurun = 'bs_turun';

  static const List<String> validKategori = [
    kategoriTerjual,
    kategoriBsNaik,
    kategoriBsTurun,
  ];

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════

  /// Fetches route sheet entries from API for date + vehicle.
  /// On success, persists to local DB. On failure, loads cached data.
  ///
  /// Requirement: 2.1, 2.3, 2.6
  Future<void> fetchLembarKelilingan(String tanggal, String noKendaraan) async {
    isLoading.value = true;
    lastError.value = '';

    try {
      final result = await _api.getListLembarKelilingan(tanggal, noKendaraan);

      if (result.isNotEmpty) {
        // Parse API response into model entries
        final parsed = result.map((map) => LembarKelilinganEntry.fromMap(map)).toList();

        // Match entries against nota records (Req 2.4)
        final matched = await _matchEntriesToNota(parsed);

        // Persist to local DB (Req 2.3)
        await _persistEntries(matched, tanggal, noKendaraan);

        entries.value = matched;
      } else {
        // Empty API response — try loading from cache
        entries.value = await _loadFromCache(tanggal, noKendaraan);
      }
    } catch (e) {
      // API failure — load from cache (Req 2.6)
      lastError.value = e.toString();
      entries.value = await _loadFromCache(tanggal, noKendaraan);
    } finally {
      isLoading.value = false;
    }
  }

  /// Returns categorized entries grouped by: terjual, bs_naik, bs_turun.
  ///
  /// Every entry is classified into exactly one category.
  /// Entries with unknown/invalid kategori are normalized to 'terjual'.
  ///
  /// Requirement: 2.2, 2.7
  Map<String, List<Map<String, dynamic>>> getCategorizedEntries() {
    final Map<String, List<Map<String, dynamic>>> result = {
      kategoriTerjual: [],
      kategoriBsNaik: [],
      kategoriBsTurun: [],
    };

    for (final entry in entries) {
      final kategori = _normalizeKategori(entry.kategori);
      result[kategori]!.add(entry.toMap());
    }

    return result;
  }

  /// Running totals per category (total qty values).
  ///
  /// Requirement: 2.7
  Map<String, int> getSummaryTotals() {
    final Map<String, int> totals = {
      kategoriTerjual: 0,
      kategoriBsNaik: 0,
      kategoriBsTurun: 0,
    };

    for (final entry in entries) {
      final kategori = _normalizeKategori(entry.kategori);
      totals[kategori] = totals[kategori]! + entry.qty;
    }

    return totals;
  }

  /// Returns entries that couldn't be matched to any nota records.
  ///
  /// Requirement: 2.5
  List<Map<String, dynamic>> getUnmatchedEntries() {
    return entries
        .where((e) => !e.matched)
        .map((e) => e.toMap())
        .toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Normalizes a kategori value to one of the three valid categories.
  /// Unknown/empty values default to 'terjual'.
  String _normalizeKategori(String kategori) {
    final lower = kategori.toLowerCase().trim();
    if (validKategori.contains(lower)) return lower;
    return kategoriTerjual;
  }

  /// Matches entries to nota records by product ID and customer ID.
  ///
  /// Queries tb_header + tb_detail (nota) and tb_order + tb_order_detail (SO)
  /// for matching product and customer combinations.
  ///
  /// Requirement: 2.4
  Future<List<LembarKelilinganEntry>> _matchEntriesToNota(
      List<LembarKelilinganEntry> parsed) async {
    final db = await _db.database;

    // Get all detail records for matching (from nota and order tables)
    final notaDetails = await db.rawQuery('''
      SELECT d.produk, h.id_cust
      FROM tb_detail d
      INNER JOIN tb_header h ON d.nonota = h.nonota
    ''');

    final orderDetails = await db.rawQuery('''
      SELECT d.produk, d.id_cust
      FROM tb_order_detail d
      WHERE d.id_cust IS NOT NULL AND d.id_cust != ''
    ''');

    // Build a set of (productId, customerId) pairs for fast lookup
    final matchSet = <String>{};
    for (final row in notaDetails) {
      final produk = row['produk']?.toString() ?? '';
      final idCust = row['id_cust']?.toString() ?? '';
      if (produk.isNotEmpty && idCust.isNotEmpty) {
        matchSet.add('$produk|$idCust');
      }
    }
    for (final row in orderDetails) {
      final produk = row['produk']?.toString() ?? '';
      final idCust = row['id_cust']?.toString() ?? '';
      if (produk.isNotEmpty && idCust.isNotEmpty) {
        matchSet.add('$produk|$idCust');
      }
    }

    // Mark entries as matched or unmatched
    return parsed.map((entry) {
      final key = '${entry.productId}|${entry.customerId}';
      final isMatched = matchSet.contains(key);
      return LembarKelilinganEntry(
        tanggal: entry.tanggal,
        noKendaraan: entry.noKendaraan,
        productId: entry.productId,
        customerId: entry.customerId,
        kategori: entry.kategori,
        qty: entry.qty,
        pcs: entry.pcs,
        nonota: entry.nonota,
        matched: isMatched,
      );
    }).toList();
  }

  /// Persists entries to tb_lembar_kelilingan, replacing existing data
  /// for the same date and vehicle.
  ///
  /// Requirement: 2.3
  Future<void> _persistEntries(
      List<LembarKelilinganEntry> entries, String tanggal, String noKendaraan) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();

    // Clear existing entries for this date/vehicle combination
    await db.delete(
      'tb_lembar_kelilingan',
      where: 'tanggal = ? AND nokend = ?',
      whereArgs: [tanggal, noKendaraan],
    );

    // Insert new entries
    final batch = db.batch();
    for (final entry in entries) {
      final map = entry.toMap();
      map['last_sync'] = now;
      batch.insert('tb_lembar_kelilingan', map);
    }
    await batch.commit(noResult: true);
  }

  /// Loads cached entries from local database.
  ///
  /// Requirement: 2.6
  Future<List<LembarKelilinganEntry>> _loadFromCache(
      String tanggal, String noKendaraan) async {
    final db = await _db.database;
    final rows = await db.query(
      'tb_lembar_kelilingan',
      where: 'tanggal = ? AND nokend = ?',
      whereArgs: [tanggal, noKendaraan],
    );
    return rows.map((row) => LembarKelilinganEntry.fromMap(row)).toList();
  }
}
